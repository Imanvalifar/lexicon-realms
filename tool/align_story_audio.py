#!/usr/bin/env python3
"""Build-time forced alignment pipeline for StoryReader narration.

Aligns actual narration MP3s to the exact story transcript using Whisper
(`faster-whisper`, CTranslate2 backend — no PyTorch required) with word-level
timestamps, matches recognized words back to exact transcript word tokens, and
validates timing quality before emitting any timestamp.

Strict guarantees:
- Never estimates timestamps by dividing total audio duration among words.
- Only emits timings for word tokens that were matched to recognized speech.
- A section only receives timings if coverage and sequence-match validation pass.
- Timing data is stored separately from story text (`assets/stories/story_timings.json`).
- Manual corrections in `tool/story_alignment_overrides.json` take precedence.

Install deps once:
  pip install "faster-whisper>=1.2" "av<16"

Usage:
  python tool/align_story_audio.py --model base.en
  python tool/align_story_audio.py --only lida:0023
"""

from __future__ import annotations

import argparse
import difflib
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BUNDLED_JSON = ROOT / "tool" / ".story_cache" / "story_manifest.json"
TIMINGS_JSON = ROOT / "tool" / ".story_cache" / "story_timings.json"
OVERRIDES_JSON = ROOT / "tool" / "story_alignment_overrides.json"
REPORT_JSON = ROOT / "tool" / ".story_cache" / "alignment_report.json"

# Must match StoryTokenizer._wordPattern in lib/features/story_reader/domain/services/story_tokenizer.dart
WORD_PATTERN = re.compile(r"[A-Za-zÀ-ÖØ-öø-ÿ0-9]+(?:[’'\-][A-Za-zÀ-ÖØ-öø-ÿ0-9]+)*")
NORM_STRIP = re.compile(r"[^a-z0-9]+")


def word_tokens_with_ids(text: str, section_id: str) -> list[tuple[str, str]]:
    """Returns [(token_id, surface)] for word tokens with Dart-identical token indices."""
    matches = list(WORD_PATTERN.finditer(text))
    out = []
    cursor = 0
    idx = 0
    for m in matches:
        if m.start() > cursor:
            idx += 1  # non-word gap token
        tid = f"{section_id}:t{idx}"
        out.append((tid, m.group(0)))
        cursor = m.end()
        idx += 1
    return out


def norm_word(w: str) -> str:
    return NORM_STRIP.sub("", w.lower())


def align_section_words(
    expected: list[tuple[str, str]],
    heard: list[tuple[str, float, float]],
) -> tuple[list[dict], float, float]:
    """Pairs expected word tokens to recognized words via SequenceMatcher anchors.

    Returns (timings, coverage, seq_ratio). Only matched anchors get timestamps.
    """
    if not expected or not heard:
        return [], 0.0, 0.0

    exp_norms = [norm_word(s) for _, s in expected]
    heard_norms = [norm_word(h) for h, _, _ in heard]
    matcher = difflib.SequenceMatcher(a=exp_norms, b=heard_norms, autojunk=False)
    ratio = matcher.ratio()

    pairs: list[tuple[int, tuple[str, float, float]]] = []
    for tag, i1, i2, j1, j2 in matcher.get_opcodes():
        if tag == "equal":
            for offset in range(i2 - i1):
                pairs.append((i1 + offset, heard[j1 + offset]))
        elif tag == "replace" and (i2 - i1) == (j2 - j1):
            # Conservative 1:1 substitution alignment when surface forms are close
            # (e.g. possessive punctuation differences Whisper normalizes).
            for off in range(i2 - i1):
                a, b = exp_norms[i1 + off], heard_norms[j1 + off]
                if a and b and difflib.SequenceMatcher(a=a, b=b).ratio() >= 0.6:
                    pairs.append((i1 + off, heard[j1 + off]))

    pairs.sort(key=lambda p: p[0])
    timings: list[dict] = []
    prev_end = 0
    for exp_idx, (_, start_s, end_s) in pairs:
        if exp_idx >= len(expected):
            continue
        start_ms = max(0, int(round(start_s * 1000)))
        end_ms = int(round(end_s * 1000))
        if end_ms <= start_ms:
            end_ms = start_ms + 40
        # Prevent overlapping highlights from Whisper word-boundary jitter.
        if start_ms < prev_end:
            if end_ms - prev_end < 30:
                start_ms = max(0, prev_end - 10)
            else:
                continue
        timings.append(
            {"tokenId": expected[exp_idx][0], "startMs": start_ms, "endMs": end_ms}
        )
        prev_end = end_ms

    coverage = len(timings) / len(expected)
    return timings, coverage, ratio


def run_alignment(
    model_name: str = "base.en",
    only_uids: set[str] | None = None,
    min_coverage: float = 0.70,
    min_ratio: float = 0.75,
) -> dict:
    try:
        from faster_whisper import WhisperModel
    except ImportError as exc:
        print(
            "ERROR: faster-whisper is not installed. Run:\n"
            '  pip install "faster-whisper>=1.2" "av<16"',
            file=sys.stderr,
        )
        raise

    if not BUNDLED_JSON.exists():
        raise FileNotFoundError(f"Missing manifest {BUNDLED_JSON} — run tool/build_stories.py first (writes to tool/.story_cache/export).")

    bundled = json.loads(BUNDLED_JSON.read_text(encoding="utf-8"))
    timings_doc: dict[str, dict[str, list[dict]]] = {}
    if TIMINGS_JSON.exists():
        try:
            timings_doc = json.loads(TIMINGS_JSON.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            timings_doc = {}

    print(f"[align] Loading Whisper model '{model_name}' (CPU int8)...")
    model = WhisperModel(model_name, device="cpu", compute_type="int8")

    report: dict = {"model": model_name, "stories": {}}
    cache_root = ROOT / "tool" / ".story_cache" / "audio_copy"
    cache_root.mkdir(parents=True, exist_ok=True)

    for story in bundled["stories"]:
        uid = story["summary"]["uid"]
        if only_uids and uid not in only_uids:
            continue
        story_report = {}
        story_timings = timings_doc.get(uid, {})
        audio_assets_dir = ROOT / "tool" / ".story_cache" / "export"
        for sec in story["sections"]:
            asset = sec.get("bundledAudioAsset")
            if not asset:
                continue
            mp3_path = Path(asset) if Path(asset).is_absolute() else (ROOT / asset) if (ROOT / asset).exists() else (audio_assets_dir / asset)
            if not mp3_path.exists():
                continue
            text = sec["text"]
            expected = word_tokens_with_ids(text, sec["id"])
            heard: list[tuple[str, float, float]] = []
            segments, _info = model.transcribe(
                str(mp3_path),
                language="en",
                beam_size=5,
                word_timestamps=True,
                initial_prompt=text,
                condition_on_previous_text=False,
                vad_filter=False,
            )
            for seg in segments:
                for w in seg.words or []:
                    wtxt = w.word.strip()
                    if wtxt and w.start is not None and w.end is not None:
                        heard.append((wtxt, float(w.start), float(w.end)))

            t_list, cov, ratio = align_section_words(expected, heard)
            accepted = bool(t_list) and cov >= min_coverage and ratio >= min_ratio
            if accepted:
                story_timings[sec["id"]] = t_list
            else:
                story_timings.pop(sec["id"], None)  # never ship unverified timings

            story_report[sec["id"]] = {
                "expected_words": len(expected),
                "aligned_words": len(t_list),
                "emitted_sections_count": len(t_list) if accepted else 0,
                "coverage": round(cov, 3),
                "sequence_ratio": round(ratio, 3),
                "accepted": accepted,
            }
        timings_doc[uid] = story_timings
        report["stories"][uid] = story_report

    # Apply manual corrections last (explicit, reviewed overrides).
    if OVERRIDES_JSON.exists():
        overrides = json.loads(OVERRIDES_JSON.read_text(encoding="utf-8"))
        for uid, sec_map in overrides.items():
            target = timings_doc.setdefault(uid, {})
            for sid, entries in sec_map.items():
                target[sid] = entries
                report["stories"].setdefault(uid, {})[sid] = {
                    "manual_override": True,
                    "accepted": True,
                }

    TIMINGS_JSON.parent.mkdir(parents=True, exist_ok=True)
    TIMINGS_JSON.write_text(
        json.dumps(timings_doc, ensure_ascii=False, indent=2, sort_keys=True),
        encoding="utf-8",
    )
    REPORT_JSON.parent.mkdir(parents=True, exist_ok=True)
    REPORT_JSON.write_text(json.dumps(report, indent=2), encoding="utf-8")
    return report


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", default="base.en", help="Whisper model name (default: base.en)")
    parser.add_argument("--only", action="append", default=[], help="Limit to specific story UIDs")
    parser.add_argument("--min-coverage", type=float, default=0.70)
    parser.add_argument("--min-ratio", type=float, default=0.75)
    args = parser.parse_args()

    only = set(args.only) if args.only else None
    report = run_alignment(args.model, only, args.min_coverage, args.min_ratio)
    accepted = 0
    total = 0
    words_ok = 0
    words_total = 0
    for uid, secs in report["stories"].items():
        for sid, r in secs.items():
            total += 1
            if r.get("accepted"):
                accepted += 1
            if "coverage" in r:
                words_ok += r["aligned_words"]
                words_total += r["expected_words"]
    print(
        f"[align] Sections with verified word timings: {accepted}/{total}; "
        f"words timed: {words_ok}/{words_total}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
