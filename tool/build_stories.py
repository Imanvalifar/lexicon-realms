#!/usr/bin/env python3
"""Build offline story bundle + online catalog index for StoryReader.

Sources (official structured Markdown repos — never PDFs or screenshots):
- LIDA Stories: https://github.com/global-asp/lida-source (master/en)
- Global Storybooks / Storybooks Canada: https://github.com/global-asp/sbc-source (master/en)

Licensing policy:
- Bundled stories inside the APK are strictly CC BY only (non-commercial or
  share-alike stories are NEVER redistributed inside the app binary).
- Every catalog entry and bundled story carries its verified per-story license
  URL, authors, illustrator, narrator and source URL for in-app attribution.

Outputs:
- assets/stories/bundled_stories.json  (offline starter stories, CC BY)
- assets/stories/catalog_index.json    (all 70 English stories catalog)
- assets/stories/audio/*.mp3           (bundled narration MP3s for CC BY stories)
- assets/stories/story_timings.json    (separate verified word timings via faster-whisper)

Usage (use a Python env with faster-whisper + av<16 installed for alignment):
  python tool/build_stories.py --model base.en
  python tool/build_stories.py --skip-align   # build text/audio/index only
"""

from __future__ import annotations

import argparse
import glob
import html
import json
import os
import re
import subprocess
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CACHE = ROOT / "tool" / ".story_cache"
REPO_DIR = CACHE / "repos"
PAGE_DIR = CACHE / "pages"
GSN_TREE_CACHE = CACHE / "gsn_trees"
AUDIO_OUT = CACHE / "export" / "audio"
BUNDLED_OUT = CACHE / "story_manifest.json"
CATALOG_OUT = CACHE / "export" / "catalog_index.json"
NODE_DOWNLOADER = ROOT / "tool" / "fetch_lida_assets.mjs"
ALIGN_SCRIPT = ROOT / "tool" / "align_story_audio.py"

GSN_PROJECT_ID = 6909116


def norm_ws(s: str) -> str:
    t = re.sub(r"\s+", " ", s).strip()
    for a, b in (("’", "'"), ("‘", "'"), ("“", '"'), ("”", '"'), ("–", "-"), ("—", "-")):
        t = t.replace(a, b)
    return t


def run_cmd(cmd: list[str], check: bool = True) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, cwd=str(ROOT), check=check, capture_output=True, text=True)


def curl_bytes(url: str, timeout: int = 60) -> bytes:
    p = subprocess.run(
        ["curl", "-sL", "--fail", "-m", str(timeout), url],
        capture_output=True,
    )
    if p.returncode != 0:
        raise RuntimeError(f"curl failed ({p.returncode}) for {url}: {p.stderr[:200]}")
    return p.stdout


def ensure_repos() -> None:
    REPO_DIR.mkdir(parents=True, exist_ok=True)
    for name in ("lida-source", "sbc-source"):
        target = REPO_DIR / name
        if not target.exists():
            print(f"[stories] Cloning global-asp/{name} ...")
            run_cmd(
                ["git", "clone", "--depth", "1", f"https://github.com/global-asp/{name}.git", str(target)]
            )


def license_info(provider: str, raw_license: str, license_url: str | None = None) -> dict:
    cleaned = raw_license.replace("[", "").replace("]", "").strip().upper().replace(" ", "-")
    is_lida = provider == "lida"
    if license_url:
        if "by-nc-sa" in license_url:
            ver = "4.0" if "4.0" in license_url else "3.0"
            return {"code": f"CC BY-NC-SA {ver}", "url": license_url, "nc": True, "sa": True}
        if "by-nc" in license_url:
            ver = "4.0" if "4.0" in license_url else "3.0"
            return {"code": f"CC BY-NC {ver}", "url": license_url, "nc": True, "sa": False}
        if "/by/" in license_url:
            ver = "4.0" if "4.0" in license_url else "3.0"
            return {"code": f"CC BY {ver}", "url": license_url, "nc": False, "sa": False}
    if "BY-NC-SA" in cleaned:
        return {
            "code": "CC BY-NC-SA 4.0" if is_lida else "CC BY-NC-SA 3.0",
            "url": "https://creativecommons.org/licenses/by-nc-sa/4.0/" if is_lida else "https://creativecommons.org/licenses/by-nc-sa/3.0/",
            "nc": True,
            "sa": True,
        }
    if "BY-NC" in cleaned:
        return {
            "code": "CC BY-NC 4.0" if is_lida else "CC BY-NC 3.0",
            "url": "https://creativecommons.org/licenses/by-nc/4.0/" if is_lida else "https://creativecommons.org/licenses/by-nc/3.0/",
            "nc": True,
            "sa": False,
        }
    return {
        "code": "CC BY 4.0" if is_lida else "CC BY 3.0",
        "url": "https://creativecommons.org/licenses/by/4.0/" if is_lida else "https://creativecommons.org/licenses/by/3.0/",
        "nc": False,
        "sa": False,
    }


def parse_markdown(md: str) -> tuple[str, list[str], dict[str, str]]:
    lines = md.replace("\r\n", "\n").split("\n")
    title = ""
    buffers: list[list[str]] = []
    cur: list[str] = []
    meta: dict[str, str] = {}
    in_meta = False

    def flush():
        nonlocal cur
        joined = norm_ws("\n".join(cur))
        if joined:
            buffers.append(cur)
        cur = []

    for raw in lines:
        t = raw.strip()
        if t.startswith("* ") and ":" in t:
            in_meta = True
        if in_meta:
            if t.startswith("* "):
                body = t[2:]
                k, v = body.split(":", 1)
                meta[k.strip().lower()] = v.strip()
            continue
        if t.startswith("# ") and not title:
            title = t[2:].strip()
            continue
        if t == "##" or t.startswith("## "):
            flush()
            inline = t[2:].strip()
            if inline:
                cur.append(inline)
            continue
        cur.append(raw)
    flush()
    sections = []
    for buf in buffers:
        text = re.sub(r"\n{3,}", "\n\n", "\n".join(buf)).strip()
        sections.append(text)
    return title, sections, meta


def is_cc_by(lic: dict) -> bool:
    return not lic["nc"] and not lic["sa"]


def fetch_html_pages(items: list[tuple[str, str, str]]) -> None:
    """items: list of (cache_key, url, target_html_path_str). Uses Node session downloader."""
    jobs = []
    for key, url, out in items:
        p = Path(out)
        if p.exists() and p.stat().st_size > 6000:
            head = p.read_text(encoding="utf-8", errors="ignore")
            if "One moment" not in head and "wsidchk" not in head:
                continue
        jobs.append({"url": url, "out": out, "binary": False})
    if not jobs:
        return
    CACHE.mkdir(parents=True, exist_ok=True)
    jf = CACHE / "html_jobs.json"
    rf = CACHE / "html_results.json"
    jf.write_text(json.dumps(jobs), encoding="utf-8")
    run_cmd(["node", str(NODE_DOWNLOADER), str(jf), str(rf)])
    results = json.loads(rf.read_text(encoding="utf-8"))
    failed = [r for r in results if not r.get("ok")]
    if failed:
        print(f"[stories] WARNING: {len(failed)} HTML pages failed; retrying once...")
        jf.write_text(json.dumps([{"url": r["url"], "out": r["out"], "binary": False} for r in failed]), encoding="utf-8")
        run_cmd(["node", str(NODE_DOWNLOADER), str(jf), str(rf)])
    print(f"[stories] Fetched HTML pages ({len(jobs)} requested).")


def parse_html_details(page_html: str) -> tuple[dict[str, str], str | None, str, str | None]:
    """Returns (audio_map_by_norm_text, narrator, level, license_url)."""
    s = page_html
    lic_urls = re.findall(r'rel="license"\s+href="([^"]+)"', s)
    if not lic_urls:
        lic_urls = re.findall(r'href="([^"]+)"\s+rel="license"', s)
    lic_url = lic_urls[0] if lic_urls else None

    m_read = re.search(r'alt="Read by"></span>\s*([^<]+)', s)
    narrator = html.unescape(m_read.group(1)).strip() if m_read else None

    m_lvl = re.search(r'alt="Level"></span>\s*<a[^>]*>([^<]+)</a>', s)
    level = html.unescape(m_lvl.group(1)).strip() if m_lvl else ""

    audio_map: dict[str, str] = {}
    positions = list(re.finditer(r'id="text(\d+)"', s))
    for idx, m in enumerate(positions):
        end = positions[idx + 1].start() if idx + 1 < len(positions) else min(len(s), m.start() + 20000)
        chunk = s[m.start():end]
        h3 = re.search(r'class="[^"]*level\d+-txt def[^"]*"[^>]*><h3>(.*?)</h3>', chunk, re.S)
        aud = re.search(r'<audio[^>]*src="([^"]+\.mp3)"', chunk)
        if h3 and aud:
            txt = norm_ws(html.unescape(re.sub(r"<[^>]+>", "", h3.group(1))))
            audio_map[txt] = html.unescape(aud.group(1))
    return audio_map, narrator, level, lic_url


def gsn_mp3_files(source_id: str) -> set[str]:
    GSN_TREE_CACHE.mkdir(parents=True, exist_ok=True)
    cache_file = GSN_TREE_CACHE / f"{source_id}.json"
    if cache_file.exists():
        return set(json.loads(cache_file.read_text(encoding="utf-8")))
    api = f"https://gitlab.com/api/v4/projects/{GSN_PROJECT_ID}/repository/tree?path=en/{source_id}/mp3&per_page=100"
    try:
        data = json.loads(curl_bytes(api, timeout=30).decode("utf-8"))
        names = [x["name"] for x in data if isinstance(x, dict) and x.get("name", "").endswith(".mp3")]
    except Exception:
        names = []
    cache_file.write_text(json.dumps(names), encoding="utf-8")
    return set(names)


def looks_like_mp3(path: Path) -> bool:
    if not path.exists() or path.stat().st_size < 1000:
        return False
    b = path.read_bytes()[:4]
    if b[:1] == b"<":
        return False
    return b.startswith(b"ID3") or (b[0] == 0xFF and (b[1] & 0xE0) == 0xE0)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", default="base.en")
    parser.add_argument("--skip-align", action="store_true")
    args = parser.parse_args()

    AUDIO_OUT.mkdir(parents=True, exist_ok=True)
    BUNDLED_OUT.parent.mkdir(parents=True, exist_ok=True)
    PAGE_DIR.mkdir(parents=True, exist_ok=True)

    ensure_repos()

    raw_catalog: list[dict] = []
    page_jobs: list[tuple[str, str, str]] = []

    for provider, repo_name, wire_name, prefix in (
        ("lida", "lida-source", "lida", "lida"),
        ("sbc", "sbc-source", "global_storybooks", "gsn"),
    ):
        en_dir = REPO_DIR / repo_name / "en"
        for md_path in sorted(en_dir.glob("*.md")):
            sid = md_path.name.split("_")[0]
            title, sections, meta = parse_markdown(md_path.read_text(encoding="utf-8"))
            raw_license = meta.get("license", "CC BY")
            uid = f"{wire_name}:{sid}"
            source_url = (
                f"https://lidastories.net/uk/stories/en/{sid}/"
                if provider == "lida"
                else f"https://storybookscanada.ca/stories/en/{sid}/"
            )
            markdown_url = f"https://raw.githubusercontent.com/global-asp/{repo_name}/master/en/{md_path.name}"
            page_cache = PAGE_DIR / f"{prefix}_{sid}.html"
            page_jobs.append((f"{prefix}_{sid}", source_url, str(page_cache)))
            raw_catalog.append(
                {
                    "provider": provider,
                    "wireName": wire_name,
                    "sourceId": sid,
                    "title": title,
                    "author": meta.get("text", ""),
                    "illustrator": meta.get("illustration", ""),
                    "rawLicense": raw_license,
                    "uid": uid,
                    "sourceUrl": source_url,
                    "markdownUrl": markdown_url,
                    "sections": sections,
                    "pageCache": str(page_cache),
                    "prefix": prefix,
                }
            )

    print(f"[stories] Total source stories: {len(raw_catalog)} (expected 70)")
    fetch_html_pages(page_jobs)

    full_entries = []
    for item in raw_catalog:
        html_text = Path(item["pageCache"]).read_text(encoding="utf-8", errors="ignore") if Path(item["pageCache"]).exists() else ""
        audio_map, narrator, level, lic_url = parse_html_details(html_text)
        lic = license_info(item["provider"], item["rawLicense"], lic_url)
        sections = item["sections"]
        section_urls: list[str | None] = []
        missing_matches = 0
        for i, s_text in enumerate(sections):
            key = norm_ws(s_text)
            src = audio_map.get(key)
            if src is None:
                missing_matches += 1
                # Positional fallback text{i+2} (cover is text01)
                num = f"{i + 2:02d}.mp3"
                src = (
                    f"/media/audio/en/{item['sourceId']}/mp3/{num}"
                    if item["provider"] == "lida"
                    else f"/audio/en/{item['sourceId']}/mp3/{num}"
                )
            if item["provider"] == "lida":
                remote = "https://lidastories.net" + src if src.startswith("/") else src
            else:
                basename = src.split("/")[-1]
                available = gsn_mp3_files(item["sourceId"])
                remote = "https://storybookscanada.ca" + src if src.startswith("/") else src
            section_urls.append(remote)

        source_id = item["sourceId"]
        summary = {
            "uid": item["uid"],
            "provider": item["wireName"],
            "sourceId": source_id,
            "title": item["title"],
            "level": level or ("Level 1" if item["provider"] == "lida" else "Level 2"),
            "author": item["author"],
            "illustrator": item["illustrator"],
            "license": lic,
            "sourceUrl": item["sourceUrl"],
            "markdownUrl": item["markdownUrl"],
            "bundled": False,
            "sectionCount": len(sections),
            "sectionAudioBundled": False,
            "audioDownloaded": False,
        }
        if narrator:
            summary["narrator"] = narrator
        full_entries.append(
            {
                "provider": item["provider"],
                "prefix": item["prefix"],
                "sourceId": source_id,
                "summary": summary,
                "sections": sections,
                "sectionAudioUrls": section_urls,
                "words": sum(len(s.split()) for s in sections),
                "ccBy": is_cc_by(lic),
                "missingTextMatches": missing_matches,
            }
        )

    total_missing = sum(e["missingTextMatches"] for e in full_entries)
    print(f"[stories] HTML text->audio mismatches across all sections: {total_missing}")

    # Choose CC BY-only starter stories to bundle inside APK.
    lida_cc = [e for e in full_entries if e["provider"] == "lida" and e["ccBy"]]
    sbc_cc = [e for e in full_entries if e["provider"] == "sbc" and e["ccBy"]]

    def pick_subset(candidates: list[dict], required_id: str, count: int) -> list[dict]:
        chosen = [e for e in candidates if e["sourceId"] == required_id]
        rest = sorted(
            (e for e in candidates if e["sourceId"] != required_id),
            key=lambda e: e["words"],
        )
        for e in rest:
            if len(chosen) >= count:
                break
            chosen.append(e)
        chosen.sort(key=lambda e: e["words"])
        return chosen

    bundled_choices = pick_subset(lida_cc, "0023", 4) + pick_subset(sbc_cc, "0001", 4)
    print(f"[stories] Bundling {len(bundled_choices)} CC BY stories (LIDA + SBC):")
    for b in bundled_choices:
        print(f"  - {b['summary']['uid']} '{b['summary']['title']}' ({b['summary']['license']['code']}, {b['words']} words)")

    # Download narration MP3s for bundled stories via session-aware Node
    # downloader (avoids GitLab 429 rate limits on raw file bursts).
    node_jobs_final = []
    for b in bundled_choices:
        sid = b["sourceId"]
        for i in range(len(b["sections"])):
            fname = f"{b['prefix']}_{sid}_{i + 1:02d}.mp3"
            out_path = AUDIO_OUT / fname
            if not looks_like_mp3(out_path):
                remote = b["sectionAudioUrls"][i]
                if remote:
                    node_jobs_final.append({"url": remote, "out": str(out_path), "binary": True})

    if node_jobs_final:
        print(f"[stories] Downloading {len(node_jobs_final)} narration MP3s via session downloader...")
        jf = CACHE / "mp3_jobs.json"
        rf = CACHE / "mp3_results.json"
        jf.write_text(json.dumps(node_jobs_final), encoding="utf-8")
        run_cmd(["node", str(NODE_DOWNLOADER), str(jf), str(rf)])
        results = json.loads(rf.read_text(encoding="utf-8"))
        bad = [r for r in results if not r["ok"]]
        print(f"[stories] MP3 download results: {len(results) - len(bad)}/{len(results)} OK")
        for r in bad[:10]:
            print("  failed:", r["url"], r.get("error"))
        if bad:
            import time as _time
            _time.sleep(4)
            print(f"[stories] Retrying {len(bad)} failed MP3s politely...")
            retry_jobs = [
                {"url": r["url"], "out": r["out"], "binary": True}
                for r in bad
            ]
            jf.write_text(json.dumps(retry_jobs), encoding="utf-8")
            run_cmd(["node", str(NODE_DOWNLOADER), str(jf), str(rf)])

    bundled_docs = []
    for b in bundled_choices:
        sid = b["sourceId"]
        secs_out = []
        count_present = 0
        for i, text in enumerate(b["sections"]):
            fname = f"{b['prefix']}_{sid}_{i + 1:02d}.mp3"
            out_path = AUDIO_OUT / fname
            asset_rel = str(out_path.resolve()) if looks_like_mp3(out_path) else None
            if asset_rel:
                count_present += 1
            sec = {
                "id": f"s{i}",
                "index": i,
                "text": text,
                "remoteAudioUrl": b["sectionAudioUrls"][i],
            }
            if asset_rel:
                sec["bundledAudioAsset"] = asset_rel
            secs_out.append(sec)
        summary = dict(b["summary"])
        summary["bundled"] = True
        summary["sectionCount"] = len(secs_out)
        summary["sectionAudioBundled"] = count_present == len(secs_out) and count_present > 0
        summary["audioDownloaded"] = False
        bundled_docs.append({"summary": summary, "sections": secs_out})

    # Update catalog summaries to reflect bundled status & bundled section count.
    bundled_map = {d["summary"]["uid"]: d["summary"] for d in bundled_docs}
    catalog_docs = []
    for e in full_entries:
        uid = e["summary"]["uid"]
        s = dict(e["summary"])
        if uid in bundled_map:
            s["bundled"] = True
            s["sectionAudioBundled"] = bundled_map[uid]["sectionAudioBundled"]
            s["sectionCount"] = bundled_map[uid]["sectionCount"]
        catalog_docs.append({"summary": s, "sectionAudioUrls": e["sectionAudioUrls"]})

    BUNDLED_OUT.write_text(
        json.dumps({"version": "1", "stories": bundled_docs}, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    CATALOG_OUT.write_text(
        json.dumps({"stories": catalog_docs}, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(f"[stories] Wrote {BUNDLED_OUT.name} ({len(bundled_docs)} stories) and {CATALOG_OUT.name} ({len(catalog_docs)} entries).")

    if not args.skip_align:
        sys.path.insert(0, str(ROOT / "tool"))
        import align_story_audio  # noqa: E402

        align_story_audio.run_alignment(model_name=args.model)

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
