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
    realms = [
        {
            "id": "verdant_woods",
            "name": "Verdant Woods",
            "subtitle": "Catch the falling words of nature",
            "mode": "wordCatcher",
            "unlockStars": 0,
            "primaryColor": 0xFF10B981,
            "secondaryColor": 0xFF0D9488,
            "iconCodePoint": 0xE9A1,
            "emoji": "🌲",
        },
        {
            "id": "crystal_caverns",
            "name": "Crystal Caverns",
            "subtitle": "Forge letters into powerful words",
            "mode": "spellForge",
            "unlockStars": 3,
            "primaryColor": 0xFF8B5CF6,
            "secondaryColor": 0xFFEC4899,
            "iconCodePoint": 0xEA3C,
            "emoji": "💎",
        },
        {
            "id": "sky_citadel",
            "name": "Sky Citadel",
            "subtitle": "Build bridges of perfect grammar",
            "mode": "runeBridge",
            "unlockStars": 8,
            "primaryColor": 0xFF0EA5E9,
            "secondaryColor": 0xFF6366F1,
            "iconCodePoint": 0xF05E,
            "emoji": "🌉",
        },
        {
            "id": "babel_citadel",
            "name": "Citadel of Babel",
            "subtitle": "Defeat the word bosses in battle",
            "mode": "bossBattle",
            "unlockStars": 15,
            "primaryColor": 0xFFF59E0B,
            "secondaryColor": 0xFFEF4444,
            "iconCodePoint": 0xE9E8,
            "emoji": "👑",
        },
    ]

    stages = []

    def add_stage(realm_id, idx, title, mode, levels, cats, goal, hearts, coins, xp, boss_name=None, boss_sub=None):
        stages.append({
            "id": f"{realm_id}_{idx}",
            "realmId": realm_id,
            "index": idx,
            "title": title,
            "mode": mode,
            "cefrLevels": levels,
            "categories": cats,
            "goalCount": goal,
            "maxHearts": hearts,
            "rewardCoins": coins,
            "rewardXp": xp,
            "bossName": boss_name,
            "bossTitle": boss_sub,
        })

    # Realm 1: Word Catcher
    add_stage("verdant_woods", 1, "First Light", "wordCatcher", ["A1"], ["Animals", "Nature", "Colors & Adjectives"], 7, 4, 50, 120)
    add_stage("verdant_woods", 2, "Picnic Glade", "wordCatcher", ["A1"], ["Food & Drink", "Daily Actions"], 8, 4, 60, 140)
    add_stage("verdant_woods", 3, "Forest Family", "wordCatcher", ["A1"], ["People & Family", "Body & Clothes", "Home & Objects"], 8, 4, 70, 160)
    add_stage("verdant_woods", 4, "Village Roads", "wordCatcher", ["A1", "A2"], ["Places & Travel", "Travel", "Work & Jobs"], 9, 3, 80, 180)
    add_stage("verdant_woods", 5, "Canyon Winds", "wordCatcher", ["A2"], [], 10, 3, 90, 200)
    add_stage("verdant_woods", 6, "Grove Guardian", "wordCatcher", ["A1", "A2"], [], 12, 4, 150, 300, "Bramble Beast", "Keeper of the Whispering Woods")

    # Realm 2: Spell Forge
    add_stage("crystal_caverns", 1, "Spark Stones", "spellForge", ["A1"], ["Animals", "Food & Drink"], 6, 4, 60, 150)
    add_stage("crystal_caverns", 2, "Ruby Runes", "spellForge", ["A1"], ["People & Family", "Home & Objects", "Daily Actions"], 7, 4, 70, 170)
    add_stage("crystal_caverns", 3, "Amethyst Hall", "spellForge", ["A1", "A2"], [], 7, 3, 80, 190)
    add_stage("crystal_caverns", 4, "Obsidian Depths", "spellForge", ["A2"], [], 8, 3, 95, 220)
    add_stage("crystal_caverns", 5, "Prism Labyrinth", "spellForge", ["A2", "B1"], [], 8, 3, 110, 250)
    add_stage("crystal_caverns", 6, "The Crystal Titan", "spellForge", ["A2", "B1"], [], 10, 4, 180, 360, "Prism Golem", "Guardian of the Molten Anvil")

    # Realm 3: Rune Bridge
    add_stage("sky_citadel", 1, "Meadow Steps", "runeBridge", ["A1"], [], 5, 4, 70, 180)
    add_stage("sky_citadel", 2, "River Crossing", "runeBridge", ["A1", "A2"], [], 6, 4, 80, 200)
    add_stage("sky_citadel", 3, "Cloud Walk", "runeBridge", ["A2"], [], 6, 3, 90, 230)
    add_stage("sky_citadel", 4, "Echo Canyon", "runeBridge", ["A2", "B1"], [], 7, 3, 105, 260)
    add_stage("sky_citadel", 5, "Starlit Arch", "runeBridge", ["B1"], [], 7, 3, 120, 300)
    add_stage("sky_citadel", 6, "Archon of Order", "runeBridge", ["B1", "B2"], [], 8, 4, 200, 420, "Lord Syntax", "Architect of the Sky Bridges")

    # Realm 4: Boss Battles
    add_stage("babel_citadel", 1, "Lexical Scout", "bossBattle", ["A2"], [], 6, 4, 100, 250, "Captain Vocab", "Scout of the Lexicon Guard")
    add_stage("babel_citadel", 2, "Collocation Keep", "bossBattle", ["A2", "B1"], [], 7, 4, 120, 290, "Colonel Collocate", "Master of Fixed Phrases")
    add_stage("babel_citadel", 3, "Tense Tower", "bossBattle", ["A2", "B1"], [], 8, 3, 140, 330, "Chrono Wraith", "Twister of Verb Tenses")
    add_stage("babel_citadel", 4, "Idiom Sanctum", "bossBattle", ["B1"], [], 8, 3, 160, 380, "Madame Metaphor", "Weaver of Phrasal Magic")
    add_stage("babel_citadel", 5, "Subjunctive Spire", "bossBattle", ["B1", "B2"], [], 9, 3, 180, 430, "Duke Doubt", "Sovereign of Conditionals")
    add_stage("babel_citadel", 6, "Emperor of Babel", "bossBattle", ["A2", "B1", "B2"], [], 10, 4, 300, 650, "Emperor Babel", "Final Sovereign of the English Tongue")

    return {"realms": realms, "stages": stages}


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
    print(f"Realms: {len(campaign['realms'])}; Stages: {len(campaign['stages'])}")
