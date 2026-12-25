"""Builds a compact web-friendly vocabulary seed from the bundled native seed.

The native seed keeps all 20,962 Openjam words (16k of them are C2). Shipping
that 20 MB gzipped file to web browsers makes the published web bundle large
enough to time out during uploads. For web we keep every A1-C1 word, unlevelled
words and every curated word (with all their senses, translations, phonetics,
forms and categories), drop the C2-only tail and vacuum + re-gzip.

Run: python tool/build_web_seed.py
Writes: web/vocab_seed.js (window.__lexiconVocabSeedB64 = base64 of gzip).

Shipped as a <script> file instead of a .bin/.gz HTTP download because download
managers (e.g. IDM) hijack binary file requests: they pop up "Download File Info"
dialogs and cancel the browser request (seen as HTTP 204), so seed loading fails
and spams the user with download windows.
"""

from __future__ import annotations

import base64
import gzip
import os
import sqlite3
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC_GZ = os.path.join(ROOT, 'assets', 'database', 'vocabulary_seed.sqlite.gz')
OUT_JS = os.path.join(ROOT, 'web', 'vocab_seed.js')


def main() -> None:
    raw = gzip.open(SRC_GZ, 'rb').read()
    with tempfile.NamedTemporaryFile(suffix='.sqlite', delete=False) as tmp:
        tmp.write(raw)
        tmp_path = tmp.name

    conn = None
    try:
        conn = sqlite3.connect(tmp_path)
        conn.execute('PRAGMA foreign_keys = ON')
        conn.execute(
            """
            DELETE FROM words
            WHERE (level = 'C2')
              AND curated_id IS NULL
              AND id NOT IN (
                  SELECT openjam_word_id FROM curated_words
                  WHERE openjam_word_id IS NOT NULL
              )
            """
        )
        kept = conn.execute('SELECT COUNT(*) FROM words').fetchone()[0]
        conn.execute(
            "UPDATE dataset_meta SET value = ? WHERE key = 'word_count'",
            (str(kept),),
        )
        conn.commit()
        # Compact user/progress tables: they are all empty in the seed anyway.
        conn.execute('VACUUM')
        conn.close()
        conn = None

        with open(tmp_path, 'rb') as fh:
            compact = fh.read()
        gz = gzip.compress(compact, compresslevel=9, mtime=0)
        b64 = base64.b64encode(gz).decode('ascii')
        with open(OUT_JS, 'w', encoding='ascii') as fh:
            fh.write(f'window.__lexiconVocabSeedB64="{b64}";\n')

        print(
            f'words kept: {kept} | raw: {len(compact) / 1e6:.1f} MB '
            f'| gz: {len(gz) / 1e6:.2f} MB | js: {os.path.getsize(OUT_JS) / 1e6:.2f} MB -> {OUT_JS}'
        )
    finally:
        if conn is not None:
            conn.close()
        if os.path.exists(tmp_path):
            os.remove(tmp_path)


if __name__ == '__main__':
    main()
