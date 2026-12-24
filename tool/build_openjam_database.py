#!/usr/bin/env python3
"""Build the offline-first vocabulary seed database for Lexicon Realms.

Source of truth: Openjam (https://github.com/amirj4m/openjam, MIT licensed).
The script is fully reproducible:

  1. GET /v1/meta                       -> authoritative dataset_version + counts
  2. GET /v1/bulk/manifest              -> authoritative download URLs
     (if the manifest endpoint is temporarily unavailable, the same release
      files are resolved from the public GitHub repo at the tag matching
      dataset_version, falling back to main; the URLs used are recorded)
  3. Download the bulk JSON exports into tool/.openjam_cache/<version>/
  4. Validate structure + counts against /v1/meta
  5. Merge the app's curated vocabulary (assets/data/vocabulary.json),
     preserving curated IDs, translations and custom metadata with provenance
  6. Build an indexed SQLite database (dictionary tables + curated tables +
     empty user-data tables)
  7. Run integrity checks, write dataset metadata, gzip the asset

Usage:
  python tool/build_openjam_database.py            # full build
  python tool/build_openjam_database.py --offline  # reuse cache only
  python tool/build_openjam_database.py --skip-download
"""

from __future__ import annotations

import argparse
import gzip
import hashlib
import json
import re
import shutil
import sqlite3
import sys
import time
import urllib.error
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CACHE_ROOT = ROOT / "tool" / ".openjam_cache"
CURATED_PATH = ROOT / "assets" / "data" / "vocabulary.json"
OUT_DIR = ROOT / "assets" / "database"
OUT_DB = OUT_DIR / "vocabulary_seed.sqlite"
OUT_GZ = OUT_DIR / "vocabulary_seed.sqlite.gz"
OUT_META = OUT_DIR / "vocabulary_seed.meta.json"

API_BASE = "https://openjam.amirj4m.com"
GH_API = "https://api.github.com/repos/amirj4m/openjam"
GH_RAW = "https://raw.githubusercontent.com/amirj4m/openjam"

SCHEMA_VERSION = "1.0.0"
SEED_FORMAT_VERSION = "1"

# Bulk JSON files required by the app. The manifest names words, categories,
# word_categories, translations.fa and expressions; phonetics + word_forms are
# resolved as siblings in the same data directory.
REQUIRED_FILES = [
    "words_en.json",
    "categories.json",
    "word_categories.json",
    "translations_fa.json",
    "expressions.json",
    "phonetics.json",
    "word_forms.json",
]
MANIFEST_KEYS = {
    "words": "words_en.json",
    "categories": "categories.json",
    "word_categories": "word_categories.json",
    "expressions": "expressions.json",
}

# Openjam topical category slug -> the app's 29 curated category labels.
# Used both at build time (words.primary_category) and at runtime for words
# fetched from the live API (mirrored in OpenjamCategoryMapper on the Dart side).
CATEGORY_LABEL_MAP = {
    "food": "Food & Drink",
    "drink": "Food & Drink",
    "body": "Body & Clothes",
    "clothing": "Body & Clothes",
    "home": "Home & Objects",
    "tool": "Home & Objects",
    "animal": "Animals",
    "plant": "Nature",
    "nature": "Nature",
    "vehicle": "Travel",
    "family": "People & Family",
    "person": "People & Family",
    "relationship": "People & Family",
    "profession": "Work & Jobs",
    "emotion": "Emotions & Mind",
    "society": "Society",
    "place": "Places & Travel",
    "country": "Places & Travel",
    "city": "Places & Travel",
    "travel": "Travel",
    "work": "Work & Business",
    "school": "Education",
    "sport": "Sports & Hobbies",
    "arts": "History & Culture",
    "religion": "History & Culture",
    "media": "Communication",
    "health": "Health & Feelings",
    "science": "Advanced Concepts",
    "technology": "Technology",
    "time": "Time & Plans",
    "money": "Shopping & Money",
    "quality": "Colors & Adjectives",
    "action": "Daily Actions",
    "abstract": "Thinking",
    "event": "Society",
}

DDL = """
PRAGMA foreign_keys = ON;

-- ===========================================================================
-- Dictionary data (replaced transactionally on dataset sync)
-- ===========================================================================

CREATE TABLE dataset_meta (
  key   TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

CREATE TABLE words (
  id               TEXT PRIMARY KEY,           -- Openjam UUID (or curated:<id>)
  english          TEXT NOT NULL UNIQUE,       -- lowercase lemma
  frequency_rank   INTEGER,
  level            TEXT,                       -- CEFR A1..C2
  source_list      TEXT,
  curated_id       TEXT,                       -- existing app id (e.g. a1_apple)
  emoji            TEXT,
  primary_category TEXT,                       -- app-compatible category label
  curated_locked   INTEGER NOT NULL DEFAULT 0  -- 1 = curated content wins
);
CREATE INDEX idx_words_english          ON words (english);
CREATE INDEX idx_words_level            ON words (level);
CREATE INDEX idx_words_frequency_rank   ON words (frequency_rank);
CREATE INDEX idx_words_primary_category ON words (primary_category);
CREATE INDEX idx_words_level_rank       ON words (level, frequency_rank);

CREATE TABLE word_senses (
  id             TEXT PRIMARY KEY,
  word_id        TEXT NOT NULL REFERENCES words (id) ON DELETE CASCADE,
  part_of_speech TEXT NOT NULL,
  sense_order    INTEGER NOT NULL,
  definition_en  TEXT NOT NULL,
  example_en     TEXT,
  source         TEXT NOT NULL DEFAULT 'openjam',  -- 'openjam' | 'curated'
  UNIQUE (word_id, part_of_speech, sense_order)
);
CREATE INDEX idx_word_senses_word ON word_senses (word_id);
CREATE INDEX idx_word_senses_pos  ON word_senses (part_of_speech);

CREATE TABLE sense_translations (
  id            TEXT PRIMARY KEY,
  sense_id      TEXT NOT NULL REFERENCES word_senses (id) ON DELETE CASCADE,
  language_code TEXT NOT NULL,
  meaning       TEXT NOT NULL,
  example       TEXT,
  source        TEXT NOT NULL DEFAULT 'openjam',   -- 'openjam' | 'curated'
  UNIQUE (sense_id, language_code)
);
CREATE INDEX idx_sense_translations_sense  ON sense_translations (sense_id);
CREATE INDEX idx_sense_translations_lang   ON sense_translations (language_code);
CREATE INDEX idx_sense_translations_meaning ON sense_translations (meaning);

CREATE TABLE word_phonetics (
  word_id   TEXT NOT NULL REFERENCES words (id) ON DELETE CASCADE,
  variant   TEXT NOT NULL,
  ipa       TEXT,
  audio_url TEXT,
  PRIMARY KEY (word_id, variant)
);

CREATE TABLE word_forms (
  form      TEXT NOT NULL,
  word_id   TEXT NOT NULL REFERENCES words (id) ON DELETE CASCADE,
  form_type TEXT,
  PRIMARY KEY (form, word_id)
);
CREATE INDEX idx_word_forms_form ON word_forms (form);
CREATE INDEX idx_word_forms_word ON word_forms (word_id);

CREATE TABLE categories (
  id         TEXT PRIMARY KEY,
  slug       TEXT NOT NULL UNIQUE,
  name_en    TEXT NOT NULL,
  name_fa    TEXT,
  parent_id  TEXT REFERENCES categories (id) ON DELETE SET NULL,
  group_slug TEXT,
  word_count INTEGER
);

CREATE TABLE word_categories (
  word_id     TEXT NOT NULL REFERENCES words (id) ON DELETE CASCADE,
  category_id TEXT NOT NULL REFERENCES categories (id) ON DELETE CASCADE,
  PRIMARY KEY (word_id, category_id)
);
CREATE INDEX idx_word_categories_category ON word_categories (category_id);

CREATE TABLE expressions (
  id             TEXT PRIMARY KEY,
  english        TEXT NOT NULL UNIQUE,
  head_word_id   TEXT,
  head_english   TEXT,
  frequency_rank INTEGER,
  level          TEXT,
  source_list    TEXT,
  ipa            TEXT,
  audio_url      TEXT
);
CREATE INDEX idx_expressions_level ON expressions (level);
CREATE INDEX idx_expressions_head  ON expressions (head_english);

CREATE TABLE expression_senses (
  id            TEXT PRIMARY KEY,
  expression_id TEXT NOT NULL REFERENCES expressions (id) ON DELETE CASCADE,
  sense_order   INTEGER NOT NULL,
  definition_en TEXT NOT NULL,
  example_en    TEXT
);
CREATE INDEX idx_expression_senses_expr ON expression_senses (expression_id);

CREATE TABLE expression_translations (
  id                   TEXT PRIMARY KEY,
  expression_sense_id  TEXT NOT NULL REFERENCES expression_senses (id) ON DELETE CASCADE,
  language_code        TEXT NOT NULL,
  meaning              TEXT NOT NULL,
  example              TEXT
);

-- App-curated vocabulary (482 words) migrated from assets/data/vocabulary.json.
-- Curated translations/definitions are never overwritten by dataset sync.
CREATE TABLE curated_words (
  id             TEXT PRIMARY KEY,              -- existing app id, e.g. a1_apple
  word           TEXT NOT NULL UNIQUE,
  phonetic       TEXT NOT NULL DEFAULT '',
  pos            TEXT NOT NULL DEFAULT '',
  level          TEXT NOT NULL DEFAULT 'A1',
  category       TEXT NOT NULL DEFAULT '',
  emoji          TEXT NOT NULL DEFAULT '',
  definition_en  TEXT NOT NULL,
  translation_fa TEXT NOT NULL,
  example_en     TEXT NOT NULL DEFAULT '',
  example_fa     TEXT NOT NULL DEFAULT '',
  synonyms       TEXT NOT NULL DEFAULT '[]',     -- JSON array
  antonyms       TEXT NOT NULL DEFAULT '[]',     -- JSON array
  collocations   TEXT NOT NULL DEFAULT '[]',     -- JSON array
  openjam_word_id TEXT                           -- matched Openjam word UUID
);
CREATE INDEX idx_curated_words_openjam ON curated_words (openjam_word_id);

-- ===========================================================================
-- App-owned state (never wiped by dataset sync)
-- ===========================================================================

CREATE TABLE app_meta (
  key   TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

CREATE TABLE player_vocabulary (
  word_id    TEXT PRIMARY KEY,        -- curated id or Openjam word id
  saved      INTEGER NOT NULL DEFAULT 0,
  favorite   INTEGER NOT NULL DEFAULT 0,
  note       TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);

CREATE TABLE learning_progress (
  word_id          TEXT PRIMARY KEY,
  encounters       INTEGER NOT NULL DEFAULT 0,
  attempts         INTEGER NOT NULL DEFAULT 0,
  correct_count    INTEGER NOT NULL DEFAULT 0,
  incorrect_count  INTEGER NOT NULL DEFAULT 0,
  mastery          REAL NOT NULL DEFAULT 0,
  repetitions      INTEGER NOT NULL DEFAULT 0,
  interval_days    INTEGER NOT NULL DEFAULT 0,
  ease_factor      REAL NOT NULL DEFAULT 2.5,
  last_played_at   INTEGER,
  last_correct_at  INTEGER,
  review_due_at    INTEGER
);

CREATE TABLE game_sessions (
  id                 TEXT PRIMARY KEY,
  game_type          TEXT NOT NULL,
  stage_id           TEXT,
  started_at         INTEGER NOT NULL,
  ended_at           INTEGER,
  duration_ms        INTEGER,
  score              INTEGER NOT NULL DEFAULT 0,
  questions_answered INTEGER NOT NULL DEFAULT 0,
  correct_answers    INTEGER NOT NULL DEFAULT 0,
  incorrect_answers  INTEGER NOT NULL DEFAULT 0,
  victory            INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE answer_history (
  id              INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id      TEXT NOT NULL REFERENCES game_sessions (id) ON DELETE CASCADE,
  word_id         TEXT,
  sense_id        TEXT,
  selected_answer TEXT,
  correct_answer  TEXT,
  is_correct      INTEGER NOT NULL,
  response_time_ms INTEGER,
  answered_at     INTEGER NOT NULL
);
CREATE INDEX idx_answer_history_session ON answer_history (session_id);
CREATE INDEX idx_answer_history_word    ON answer_history (word_id);

-- User-submitted translation corrections stay separate from Openjam data so
-- they survive dataset refreshes and can be reported upstream.
CREATE TABLE translation_reports (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  sense_id    TEXT NOT NULL,
  meaning     TEXT,
  comment     TEXT,
  created_at  INTEGER NOT NULL
);
"""


def log(msg: str) -> None:
    print(f"[openjam-seed] {msg}", flush=True)


def http_get(url: str, timeout: int = 60, retries: int = 3) -> bytes:
    last_error: Exception | None = None
    for attempt in range(retries):
        try:
            req = urllib.request.Request(
                url,
                headers={
                    "User-Agent": "lexicon-realms-seed-builder/1.0",
                    "Accept-Encoding": "gzip",
                },
            )
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                data = resp.read()
                if resp.headers.get("Content-Encoding") == "gzip":
                    import io

                    data = gzip.decompress(data)
                return data
        except (urllib.error.URLError, TimeoutError, OSError) as exc:
            last_error = exc
            if attempt < retries - 1:
                time.sleep(1.5 * (attempt + 1))
    raise RuntimeError(f"GET {url} failed: {last_error}")


def http_get_json(url: str, timeout: int = 60) -> dict:
    return json.loads(http_get(url, timeout=timeout).decode("utf-8"))


def fetch_meta() -> dict:
    log("Fetching /v1/meta ...")
    meta = http_get_json(f"{API_BASE}/v1/meta")
    if "dataset_version" not in meta:
        raise RuntimeError(f"Unexpected /v1/meta response: {meta}")
    log(
        "Live dataset v{version} | words={w} | expressions={e}".format(
            version=meta.get("dataset_version"),
            w=meta.get("word_count"),
            e=meta.get("expression_count"),
        )
    )
    return meta


def resolve_manifest(version: str, offline: bool) -> dict:
    """Return {'source':..., 'urls': {filename: url}} for all REQUIRED_FILES."""
    if not offline:
        try:
            manifest = http_get_json(f"{API_BASE}/v1/bulk/manifest")
            if manifest.get("files") and manifest.get("dataset_version") == version:
                urls: dict[str, str] = {}
                files = manifest["files"]
                for key, filename in MANIFEST_KEYS.items():
                    if key in files:
                        urls[filename] = files[key]
                fa = (files.get("translations") or {}).get("fa")
                if fa:
                    urls["translations_fa.json"] = fa
                if "words_en.json" in urls:
                    base = urls["words_en.json"].rsplit("/", 1)[0]
                    for extra in ("phonetics.json", "word_forms.json"):
                        urls.setdefault(extra, f"{base}/{extra}")
                missing = [f for f in REQUIRED_FILES if f not in urls]
                if not missing:
                    log("Resolved bulk URLs from /v1/bulk/manifest")
                    return {"source": "manifest", "urls": urls}
                log(f"Manifest missing files {missing}; resolving siblings from repo")
            else:
                log(
                    "Manifest unavailable or version mismatch "
                    f"(manifest={manifest.get('dataset_version')}); resolving from GitHub repo"
                )
        except Exception as exc:  # noqa: BLE001 - fall back to repo resolution
            log(f"Manifest request failed ({exc}); resolving from GitHub repo")

    # Fallback: locate data/json in the public repository at tag v<version>,
    # else main. Counts are still validated against /v1/meta below.
    base = None
    for ref in (f"v{version}", "main"):
        try:
            tree = http_get_json(f"{GH_API}/git/trees/{ref}?recursive=1")
            paths = {t["path"] for t in tree.get("tree", []) if t.get("type") == "blob"}
            if all(f"data/json/{f}" in paths for f in REQUIRED_FILES):
                base = f"{GH_RAW}/{ref}/data/json"
                log(f"Resolved data/json at ref '{ref}'")
                break
        except Exception as exc:  # noqa: BLE001
            log(f"GitHub tree lookup for '{ref}' failed: {exc}")
    if base is None:
        raise RuntimeError("Unable to locate Openjam data/json files in manifest or repository")

    # The repo's data/json files are the same bulk exports the manifest points at.
    return {
        "source": "github_repo",
        "urls": {f: f"{base}/{f}" for f in REQUIRED_FILES},
    }


def download_files(urls: dict[str, str], cache_dir: Path, offline: bool) -> dict[str, Path]:
    cache_dir.mkdir(parents=True, exist_ok=True)
    paths: dict[str, Path] = {}
    for name in REQUIRED_FILES:
        dest = cache_dir / name
        if dest.exists() and dest.stat().st_size > 0:
            log(f"cached  {name} ({dest.stat().st_size:,} bytes)")
            paths[name] = dest
            continue
        if offline:
            raise RuntimeError(f"Offline mode but {name} is not cached in {cache_dir}")
        url = urls[name]
        log(f"download {name} <- {url}")
        data = http_get(url, timeout=180)
        if not data:
            raise RuntimeError(f"Empty download for {name}")
        dest.write_bytes(data)
        paths[name] = dest
    return paths


def load_json(path: Path):
    with path.open("r", encoding="utf-8") as fh:
        return json.load(fh)


def validate_dataset(meta: dict, data: dict) -> None:
    words = data["words_en.json"]
    categories = data["categories.json"]
    translations = data["translations_fa.json"]
    phonetics = data["phonetics.json"]
    forms = data["word_forms.json"]
    word_categories = data["word_categories.json"]
    expressions = data["expressions.json"]

    if not isinstance(words, list) or not words:
        raise RuntimeError("words_en.json is empty or malformed")
    if len(words) != len({w["id"] for w in words}):
        raise RuntimeError("Duplicate word ids in words_en.json")
    if len(words) != len({w["english"] for w in words}):
        raise RuntimeError("Duplicate english lemmas in words_en.json")

    expected_words = int(meta.get("word_count", len(words)))
    if len(words) != expected_words:
        raise RuntimeError(
            f"Word count mismatch: downloaded {len(words)} vs /v1/meta {expected_words}"
        )
    expected_expr = int(meta.get("expression_count", len(expressions)))
    if len(expressions) != expected_expr:
        raise RuntimeError(
            f"Expression count mismatch: downloaded {len(expressions)} vs /v1/meta {expected_expr}"
        )

    sense_ids = {s["id"] for w in words for s in w["senses"]}
    if len(sense_ids) != sum(len(w["senses"]) for w in words):
        raise RuntimeError("Duplicate sense ids across words")

    required_word_keys = {"id", "english", "level", "senses"}
    for w in words:
        missing = required_word_keys - set(w.keys())
        if missing:
            raise RuntimeError(f"Word {w.get('english')} missing keys {missing}")
        for s in w["senses"]:
            for key in ("id", "part_of_speech", "sense_order", "definition_en"):
                if key not in s:
                    raise RuntimeError(f"Sense in {w['english']} missing {key}")

    tr_sense_ids = {t["sense_id"] for t in translations}
    if not tr_sense_ids.issubset(sense_ids):
        raise RuntimeError("translations_fa.json references unknown senses")

    word_ids = {w["id"] for w in words}
    if any(p["word_id"] not in word_ids for p in phonetics):
        raise RuntimeError("phonetics.json references unknown words")
    if any(f["word_id"] not in word_ids for f in forms):
        raise RuntimeError("word_forms.json references unknown words")
    cat_ids = {c["id"] for c in categories}
    if any(x["word_id"] not in word_ids or x["category_id"] not in cat_ids for x in word_categories):
        raise RuntimeError("word_categories.json references unknown ids")

    log(
        "Validated dataset: words={w} senses={s} translations={t} phonetics={p} forms={f} "
        "categories={c} word_categories={wc} expressions={e}".format(
            w=len(words),
            s=len(sense_ids),
            t=len(translations),
            p=len(phonetics),
            f=len(forms),
            c=len(categories),
            wc=len(word_categories),
            e=len(expressions),
        )
    )


def build_database(
    db_path: Path,
    meta: dict,
    data: dict,
    curated: list[dict],
    categories_fa: dict[str, str],
    category_groups: dict[str, str],
    source_urls: dict[str, str],
) -> dict:
    if db_path.exists():
        db_path.unlink()
    db_path.parent.mkdir(parents=True, exist_ok=True)

    conn = sqlite3.connect(db_path)
    conn.executescript(DDL)
    conn.execute("PRAGMA journal_mode = OFF")
    conn.execute("PRAGMA synchronous = OFF")
    conn.execute("PRAGMA foreign_keys = ON")

    words = data["words_en.json"]
    categories = data["categories.json"]
    translations = data["translations_fa.json"]
    phonetics = data["phonetics.json"]
    forms = data["word_forms.json"]
    word_categories = data["word_categories.json"]
    expressions = data["expressions.json"]

    cat_by_id = {c["id"]: c for c in categories}
    tr_by_sense = {t["sense_id"]: t for t in translations}
    phon_by_word = {}
    for p in phonetics:
        phon_by_word.setdefault(p["word_id"], []).append(p)

    # First Openjam category per word (input order) decides the app category label.
    first_cat_slug: dict[str, str] = {}
    for wc in word_categories:
        wid = wc["word_id"]
        if wid not in first_cat_slug:
            first_cat_slug[wid] = cat_by_id[wc["category_id"]]["slug"]

    curated_by_word = {c["word"].lower(): c for c in curated}
    matched_openjam: dict[str, str] = {}  # curated id -> openjam word id

    # --- categories -------------------------------------------------------
    for c in categories:
        slug = c["slug"]
        conn.execute(
            "INSERT INTO categories (id, slug, name_en, name_fa, parent_id, group_slug, word_count) "
            "VALUES (?,?,?,?,?,?,?)",
            (
                c["id"],
                slug,
                c["name_en"],
                categories_fa.get(slug),
                None,
                category_groups.get(slug),
                c.get("word_count"),
            ),
        )

    # --- words ------------------------------------------------------------
    word_rows = []
    for w in words:
        english = w["english"].lower()
        cur = curated_by_word.get(english)
        primary_slug = first_cat_slug.get(w["id"])
        primary_category = (
            cur["category"] if cur else CATEGORY_LABEL_MAP.get(primary_slug, "General")
        )
        if cur:
            matched_openjam[cur["id"]] = w["id"]
        word_rows.append(
            (
                w["id"],
                english,
                w.get("frequency_rank"),
                cur["level"] if cur else w.get("level"),
                w.get("source_list"),
                cur["id"] if cur else None,
                cur["emoji"] if cur else None,
                primary_category,
                1 if cur else 0,
            )
        )
    conn.executemany(
        "INSERT INTO words (id, english, frequency_rank, level, source_list, curated_id, emoji, "
        "primary_category, curated_locked) VALUES (?,?,?,?,?,?,?,?,?)",
        word_rows,
    )

    # --- senses -----------------------------------------------------------
    sense_rows = []
    for w in words:
        for s in w["senses"]:
            sense_rows.append(
                (
                    s["id"],
                    w["id"],
                    s["part_of_speech"],
                    s["sense_order"],
                    s["definition_en"],
                    s.get("example_en"),
                    "openjam",
                )
            )
    conn.executemany(
        "INSERT INTO word_senses (id, word_id, part_of_speech, sense_order, definition_en, example_en, source) "
        "VALUES (?,?,?,?,?,?,?)",
        sense_rows,
    )

    # --- translations -----------------------------------------------------
    tr_rows = [
        (t["id"], t["sense_id"], t["language_code"], t["meaning"], t.get("example"), "openjam")
        for t in translations
    ]
    conn.executemany(
        "INSERT INTO sense_translations (id, sense_id, language_code, meaning, example, source) "
        "VALUES (?,?,?,?,?,?)",
        tr_rows,
    )

    # --- phonetics --------------------------------------------------------
    conn.executemany(
        "INSERT INTO word_phonetics (word_id, variant, ipa, audio_url) VALUES (?,?,?,?)",
        [(p["word_id"], p["variant"], p.get("ipa"), p.get("audio_url")) for p in phonetics],
    )

    # --- forms ------------------------------------------------------------
    # The export can list the same (form, word_id) pair twice; keep the first.
    seen_forms: set[tuple[str, str]] = set()
    form_rows = []
    for f in forms:
        key = (f["form"], f["word_id"])
        if key in seen_forms:
            continue
        seen_forms.add(key)
        form_rows.append((f["form"], f["word_id"], f.get("form_type")))
    conn.executemany(
        "INSERT INTO word_forms (form, word_id, form_type) VALUES (?,?,?)",
        form_rows,
    )

    # --- word_categories --------------------------------------------------
    conn.executemany(
        "INSERT INTO word_categories (word_id, category_id) VALUES (?,?)",
        [(wc["word_id"], wc["category_id"]) for wc in word_categories],
    )

    # --- expressions ------------------------------------------------------
    expr_rows = []
    expr_sense_rows = []
    expr_tr_rows = []
    for e in expressions:
        phon = (e.get("phonetics") or [{}])[0]
        expr_rows.append(
            (
                e["id"],
                e["english"],
                e.get("head_word_id"),
                e.get("head_english"),
                e.get("frequency_rank"),
                e.get("level"),
                e.get("source_list"),
                phon.get("ipa"),
                phon.get("audio_url"),
            )
        )
        for s in e["senses"]:
            expr_sense_rows.append(
                (s["id"], e["id"], s.get("sense_order", 1), s["definition_en"], s.get("example_en"))
            )
            for t in s.get("translations", []):
                expr_tr_rows.append(
                    (
                        t["id"],
                        s["id"],
                        t.get("language_code", "fa"),
                        t["meaning"],
                        t.get("example"),
                    )
                )
    conn.executemany(
        "INSERT INTO expressions (id, english, head_word_id, head_english, frequency_rank, level, "
        "source_list, ipa, audio_url) VALUES (?,?,?,?,?,?,?,?,?)",
        expr_rows,
    )
    conn.executemany(
        "INSERT INTO expression_senses (id, expression_id, sense_order, definition_en, example_en) "
        "VALUES (?,?,?,?,?)",
        expr_sense_rows,
    )
    conn.executemany(
        "INSERT INTO expression_translations (id, expression_sense_id, language_code, meaning, example) "
        "VALUES (?,?,?,?,?)",
        expr_tr_rows,
    )

    # --- curated vocabulary migration ------------------------------------
    unmatched_curated = 0
    for c in curated:
        wid = matched_openjam.get(c["id"])
        if wid is None:
            unmatched_curated += 1
            wid = f"curated:{c['id']}"
            conn.execute(
                "INSERT INTO words (id, english, frequency_rank, level, source_list, curated_id, emoji, "
                "primary_category, curated_locked) VALUES (?,?,?,?,?,?,?,?,1)",
                (
                    wid,
                    c["word"].lower(),
                    None,
                    c.get("level", "A1"),
                    "app_curated",
                    c["id"],
                    c.get("emoji", "✨"),
                    c.get("category", "General"),
                ),
            )
        # Dedicated curated sense + translation, preserved verbatim and marked
        # with provenance so dataset sync never overwrites it.
        sense_id = f"curated:{c['id']}"
        conn.execute(
            "INSERT INTO word_senses (id, word_id, part_of_speech, sense_order, definition_en, example_en, source) "
            "VALUES (?,?,?,0,?,?,'curated')",
            (sense_id, wid, c.get("pos") or "noun", c["definitionEn"], c.get("exampleEn")),
        )
        conn.execute(
            "INSERT INTO sense_translations (id, sense_id, language_code, meaning, example, source) "
            "VALUES (?,?, 'fa', ?, ?, 'curated')",
            (sense_id, sense_id, c["translationFa"], c.get("exampleFa")),
        )
        conn.execute(
            "INSERT INTO curated_words (id, word, phonetic, pos, level, category, emoji, definition_en, "
            "translation_fa, example_en, example_fa, synonyms, antonyms, collocations, openjam_word_id) "
            "VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
            (
                c["id"],
                c["word"],
                c.get("phonetic", ""),
                c.get("pos", ""),
                c.get("level", "A1"),
                c.get("category", ""),
                c.get("emoji", "✨"),
                c["definitionEn"],
                c["translationFa"],
                c.get("exampleEn", ""),
                c.get("exampleFa", ""),
                json.dumps(c.get("synonyms", []), ensure_ascii=False),
                json.dumps(c.get("antonyms", []), ensure_ascii=False),
                json.dumps(c.get("collocations", []), ensure_ascii=False),
                matched_openjam.get(c["id"]),
            ),
        )

    # --- metadata ---------------------------------------------------------
    built_at = datetime.now(timezone.utc).replace(microsecond=0).isoformat()
    meta_rows = {
        "schema_version": SCHEMA_VERSION,
        "seed_format_version": SEED_FORMAT_VERSION,
        "dataset_version": str(meta["dataset_version"]),
        "license": meta.get("license", "MIT"),
        "homepage": meta.get("homepage", "https://github.com/amirj4m/openjam"),
        "source_attribution": meta.get("source_attribution", ""),
        "api_base": API_BASE,
        "audio_base": "https://audio.openjam.amirj4m.com",
        "built_at": built_at,
        "source_urls": json.dumps(source_urls, ensure_ascii=False),
        "word_count": str(len(words) + unmatched_curated),
        "openjam_word_count": str(len(words)),
        "sense_count": str(sum(len(w["senses"]) for w in words) + len(curated)),
        "translation_count": str(len(translations) + len(curated)),
        "openjam_sense_count": str(sum(len(w["senses"]) for w in words)),
        "openjam_translation_count": str(len(translations)),
        "phonetic_count": str(len(phonetics)),
        "form_count": str(len(form_rows)),
        "category_count": str(len(categories)),
        "word_category_count": str(len(word_categories)),
        "expression_count": str(len(expressions)),
        "curated_word_count": str(len(curated)),
        "curated_matched_count": str(len(matched_openjam)),
        "curated_unmatched_count": str(unmatched_curated),
        "levels": json.dumps(_level_distribution(words), ensure_ascii=False),
    }
    conn.executemany("INSERT INTO dataset_meta (key, value) VALUES (?,?)", meta_rows.items())

    app_meta_rows = {
        "local_dataset_version": str(meta["dataset_version"]),
        "local_schema_version": SCHEMA_VERSION,
        "seed_format_version": SEED_FORMAT_VERSION,
        "last_sync_attempt_at": "",
        "last_sync_success_at": "",
        "last_sync_status": "seeded",
    }
    conn.executemany("INSERT INTO app_meta (key, value) VALUES (?,?)", app_meta_rows.items())

    conn.commit()

    # --- integrity checks -------------------------------------------------
    conn.execute("ANALYZE")
    conn.commit()
    fk_errors = conn.execute("PRAGMA foreign_key_check").fetchall()
    if fk_errors:
        raise RuntimeError(f"foreign_key_check failed: {fk_errors[:5]}")
    integrity = conn.execute("PRAGMA integrity_check").fetchone()[0]
    if integrity != "ok":
        raise RuntimeError(f"integrity_check failed: {integrity}")

    checks = {
        "words": "SELECT COUNT(*) FROM words",
        "senses": "SELECT COUNT(*) FROM word_senses",
        "translations": "SELECT COUNT(*) FROM sense_translations",
        "phonetics": "SELECT COUNT(*) FROM word_phonetics",
        "forms": "SELECT COUNT(*) FROM word_forms",
        "categories": "SELECT COUNT(*) FROM categories",
        "word_categories": "SELECT COUNT(*) FROM word_categories",
        "expressions": "SELECT COUNT(*) FROM expressions",
        "expression_senses": "SELECT COUNT(*) FROM expression_senses",
        "expression_translations": "SELECT COUNT(*) FROM expression_translations",
        "curated_words": "SELECT COUNT(*) FROM curated_words",
    }
    counts = {k: conn.execute(sql).fetchone()[0] for k, sql in checks.items()}
    expected = {
        "words": len(words) + unmatched_curated,
        "senses": sum(len(w["senses"]) for w in words) + len(curated),
        "translations": len(translations) + len(curated),
        "phonetics": len(phonetics),
        "forms": len(form_rows),
        "categories": len(categories),
        "word_categories": len(word_categories),
        "expressions": len(expressions),
        "curated_words": len(curated),
    }
    for key, exp in expected.items():
        if counts[key] != exp:
            raise RuntimeError(f"Count mismatch for {key}: {counts[key]} != {exp}")

    # Sanity: polysemy preserved ("bank" must have multiple senses/translations)
    bank = conn.execute(
        "SELECT w.id, COUNT(s.id), COUNT(t.id) FROM words w "
        "JOIN word_senses s ON s.word_id = w.id "
        "JOIN sense_translations t ON t.sense_id = s.id "
        "WHERE w.english = 'bank' GROUP BY w.id"
    ).fetchone()
    if not bank or bank[1] < 2:
        raise RuntimeError("Polysemy check failed for 'bank'")

    # Sanity: curated translation preserved for a known differing word
    cur_apple = conn.execute(
        "SELECT meaning FROM sense_translations WHERE id = 'curated:a1_apple'"
    ).fetchone()
    if not cur_apple or cur_apple[0] != "سیب":
        raise RuntimeError("Curated translation preservation check failed")

    conn.execute("VACUUM")
    # Drift reads PRAGMA user_version; schemaVersion 1 = initial schema.
    conn.execute("PRAGMA user_version = 1")
    conn.commit()
    conn.close()

    return {
        "counts": counts,
        "expected": expected,
        "matched_curated": len(matched_openjam),
        "unmatched_curated": unmatched_curated,
        "built_at": built_at,
    }


def _level_distribution(words: list[dict]) -> dict[str, int]:
    dist: dict[str, int] = {}
    for w in words:
        lv = w.get("level") or "unknown"
        dist[lv] = dist.get(lv, 0) + 1
    return dict(sorted(dist.items()))


def load_category_fa(offline: bool) -> tuple[dict[str, str], dict[str, str]]:
    """Fetch Persian category names + group membership from /v1/categories/groups.

    Falls back to the archived docs/openjam/category_groups_v0.8.9.json.
    """
    data = None
    if not offline:
        try:
            data = http_get_json(f"{API_BASE}/v1/categories/groups", timeout=40)
        except Exception as exc:  # noqa: BLE001
            log(f"categories/groups unavailable ({exc}); using archived copy")
    if data is None:
        archived = ROOT / "docs" / "openjam" / "category_groups_v0.8.9.json"
        if archived.exists():
            data = load_json(archived)
    names_fa: dict[str, str] = {}
    groups: dict[str, str] = {}
    for g in (data or {}).get("groups", []):
        for child in g.get("children", []):
            if child.get("name_fa"):
                names_fa[child["slug"]] = child["name_fa"]
            groups[child["slug"]] = g.get("slug", "")
    return names_fa, groups


def gzip_file(src: Path, dest: Path) -> None:
    dest.parent.mkdir(parents=True, exist_ok=True)
    with src.open("rb") as f_in, dest.open("wb") as raw_out:
        with gzip.GzipFile(filename="", mode="wb", fileobj=raw_out, compresslevel=9, mtime=0) as gz:
            shutil.copyfileobj(f_in, gz, length=1024 * 1024)


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--offline", action="store_true", help="Use cached files only")
    parser.add_argument("--skip-download", action="store_true", help="Reuse cache if present")
    parser.add_argument("--keep-uncompressed", action="store_true")
    args = parser.parse_args()

    meta = fetch_meta() if not args.offline else _cached_meta()
    version = str(meta["dataset_version"])
    cache_dir = CACHE_ROOT / version

    manifest = resolve_manifest(version, offline=args.offline or args.skip_download)
    files = download_files(manifest["urls"], cache_dir, offline=args.offline)
    source_urls = manifest["urls"]

    data = {name: load_json(path) for name, path in files.items()}
    validate_dataset(meta, data)

    categories_fa, category_groups = load_category_fa(offline=args.offline)
    curated = load_json(CURATED_PATH)
    log(f"Merging {len(curated)} curated app words ...")

    report = build_database(OUT_DB, meta, data, curated, categories_fa, category_groups, source_urls)

    gzip_file(OUT_DB, OUT_GZ)
    db_size = OUT_DB.stat().st_size
    gz_size = OUT_GZ.stat().st_size

    meta_out = {
        "dataset_version": version,
        "schema_version": SCHEMA_VERSION,
        "seed_format_version": SEED_FORMAT_VERSION,
        "license": meta.get("license", "MIT"),
        "homepage": meta.get("homepage"),
        "source_attribution": meta.get("source_attribution"),
        "built_at": report["built_at"],
        "source": manifest["source"],
        "source_urls": source_urls,
        "counts": report["counts"],
        "levels": _level_distribution(data["words_en.json"]),
        "curated_matched": report["matched_curated"],
        "curated_unmatched": report["unmatched_curated"],
        "sqlite_bytes": db_size,
        "gzip_bytes": gz_size,
        "sqlite_sha256": sha256(OUT_DB),
        "gzip_sha256": sha256(OUT_GZ),
    }
    OUT_META.write_text(json.dumps(meta_out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    if not args.keep_uncompressed:
        OUT_DB.unlink()

    log("Seed database built successfully:")
    log(f"  dataset_version : {version}")
    log(f"  words           : {report['counts']['words']:,} ({report['matched_curated']} curated matched, "
        f"{report['unmatched_curated']} curated-only)")
    log(f"  senses          : {report['counts']['senses']:,}")
    log(f"  translations    : {report['counts']['translations']:,}")
    log(f"  phonetics       : {report['counts']['phonetics']:,}")
    log(f"  forms           : {report['counts']['forms']:,}")
    log(f"  categories      : {report['counts']['categories']}")
    log(f"  expressions     : {report['counts']['expressions']}")
    log(f"  SQLite size     : {db_size / (1024 * 1024):.2f} MB")
    log(f"  gzip asset size : {gz_size / (1024 * 1024):.2f} MB  -> {OUT_GZ.relative_to(ROOT)}")
    log(f"  metadata        : {OUT_META.relative_to(ROOT)}")
    return 0


def _cached_meta() -> dict:
    """Read dataset_meta from the most recent cached build for offline rebuilds."""
    meta_file = OUT_META
    if meta_file.exists():
        m = load_json(meta_file)
        return {
            "dataset_version": m["dataset_version"],
            "license": m.get("license", "MIT"),
            "homepage": m.get("homepage"),
            "source_attribution": m.get("source_attribution"),
            "word_count": m["counts"]["words"] - m.get("curated_unmatched", 0),
            "expression_count": m["counts"]["expressions"],
        }
    raise RuntimeError("Offline mode requires an existing assets/database/vocabulary_seed.meta.json")


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as exc:  # noqa: BLE001
        log(f"ERROR: {exc}")
        sys.exit(1)
