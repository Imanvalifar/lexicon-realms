"""Compiles, validates, and writes all curriculum JSON assets for Lexicon Realms.

Run from project root: python tool/build_curriculum.py
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from vocab_a1_a2 import A1_WORDS, A2_WORDS
from vocab_b1_b2 import B1_WORDS, B2_WORDS
from grammar_data import SENTENCES, CLOZE

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA_DIR = os.path.join(ROOT, "assets", "data")
os.makedirs(DATA_DIR, exist_ok=True)


def csv_list(s: str) -> list[str]:
    if not s:
        return []
    return [x.strip() for x in s.split(",") if x.strip()]


def slugify(w: str) -> str:
    return w.lower().replace(" ", "_").replace("-", "_")


def build_vocab() -> list[dict]:
    levels = [
        ("A1", A1_WORDS),
        ("A2", A2_WORDS),
        ("B1", B1_WORDS),
        ("B2", B2_WORDS),
    ]
    by_word: dict[str, dict] = {}
    for level_code, rows in levels:
        for row in rows:
            (word, phon, pos, cat, emoji, def_en, tr_fa, ex_en, ex_fa, syn, ant, col) = row
            key = word.lower()
            if not word.isalpha():
                continue
            assert 3 <= len(word) <= 13, f"Word length out of range: {word}"
            assert def_en and tr_fa and ex_en and ex_fa, f"Missing content for {word}"
            syn_list = csv_list(syn)
            ant_list = [a for a in csv_list(ant) if a.lower() not in [s.lower() for s in syn_list]]
            col_list = [c.strip() for c in col.split("|") if c.strip()]
            entry = {
                "id": f"{level_code.lower()}_{slugify(word)}",
                "word": word.lower(),
                "phonetic": phon,
                "pos": pos,
                "level": level_code,
                "category": cat,
                "emoji": emoji,
                "definitionEn": def_en,
                "translationFa": tr_fa,
                "exampleEn": ex_en,
                "exampleFa": ex_fa,
                "synonyms": syn_list,
                "antonyms": ant_list,
                "collocations": col_list,
            }
            # Keep the richer entry when a lemma appears in two level lists
            if key not in by_word:
                by_word[key] = entry
            else:
                existing = by_word[key]
                score = len(entry["synonyms"]) + len(entry["antonyms"]) + len(entry["collocations"])
                old_score = len(existing["synonyms"]) + len(existing["antonyms"]) + len(existing["collocations"])
                if score > old_score:
                    by_word[key] = entry
    words = sorted(by_word.values(), key=lambda w: (w["level"], w["word"]))
    ids = [w["id"] for w in words]
    assert len(ids) == len(set(ids)), "Duplicate IDs found!"
    return words


def build_sentences() -> list[dict]:
    out = []
    seen = set()
    for i, (s, level, topic, tr, tip_en, tip_fa) in enumerate(SENTENCES):
        s_clean = s.strip().rstrip(".")
        if s_clean.lower() in seen:
            continue
        seen.add(s_clean.lower())
        tokens = s_clean.split(" ")
        assert 3 <= len(tokens) <= 12, f"Sentence token count out of range: {s_clean}"
        out.append({
            "id": f"sent_{len(out) + 1}",
            "sentence": s_clean,
            "level": level,
            "topic": topic,
            "translationFa": tr,
            "tipEn": tip_en,
            "tipFa": tip_fa,
        })
    return out


def build_cloze() -> list[dict]:
    out = []
    seen = set()
    for (prompt, tr, ans, w1, w2, w3, level, topic, tip_en, tip_fa) in CLOZE:
        if prompt.lower() in seen:
            continue
        seen.add(prompt.lower())
        opts = [ans, w1, w2, w3]
        assert len(set(o.lower() for o in opts)) == 4, f"Distractors collide: {opts}"
        assert "_____" in prompt, f"Missing blank in cloze: {prompt}"
        out.append({
            "id": f"cloze_{len(out) + 1}",
            "promptEn": prompt,
            "translationFa": tr,
            "answer": ans,
            "distractors": [w1, w2, w3],
            "level": level,
            "topic": topic,
            "tipEn": tip_en,
            "tipFa": tip_fa,
        })
    return out


def build_campaign() -> dict:
    """Builds the category treasure-map campaign (see tool/campaign_data.py)."""
    from campaign_data import build_campaign as _build_category_campaign

    return _build_category_campaign()


if __name__ == "__main__":
    vocab = build_vocab()
    sentences = build_sentences()
    cloze = build_cloze()
    campaign = build_campaign()

    with open(os.path.join(DATA_DIR, "vocabulary.json"), "w", encoding="utf-8") as f:
        json.dump(vocab, f, ensure_ascii=False, indent=2)
    with open(os.path.join(DATA_DIR, "grammar.json"), "w", encoding="utf-8") as f:
        json.dump({"sentences": sentences, "cloze": cloze}, f, ensure_ascii=False, indent=2)
    with open(os.path.join(DATA_DIR, "campaign.json"), "w", encoding="utf-8") as f:
        json.dump(campaign, f, ensure_ascii=False, indent=2)

    lvls = {}
    for w in vocab:
        lvls[w["level"]] = lvls.get(w["level"], 0) + 1
    syn_count = sum(1 for w in vocab if w["synonyms"])
    ant_count = sum(1 for w in vocab if w["antonyms"])
    print(f"Vocabulary: {len(vocab)} unique words by level {lvls}; with synonyms={syn_count}, with antonyms={ant_count}")
    print(f"Grammar sentences: {len(sentences)}; Cloze items: {len(cloze)}")
    print(f"Maps: {len(campaign['maps'])}; Stages: {len(campaign['stages'])}")
