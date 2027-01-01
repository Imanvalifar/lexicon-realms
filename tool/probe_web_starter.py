"""Private feasibility probe. Run python3 tool/probe_web_starter.py.

Exercises SQLite on disposable copies only. No startup or build hook.
Requires Python 3.11+ with SQLite serialize/deserialize support.
"""
import base64
import gzip
import json
import sqlite3
import tempfile
from pathlib import Path

import build_web_seed
from web_starter import PLAYER, digest, require, starter, validate, verified_seed

ROOT = Path(__file__).resolve().parents[1]
# Same dictionary boundary and insertion order as AppDatabase.replaceDictionaryFrom.
DICTIONARY = (
    'words', 'word_senses', 'sense_translations', 'word_phonetics',
    'word_forms', 'categories', 'word_categories', 'expressions',
    'expression_senses', 'expression_translations', 'curated_words', 'dataset_meta',
)


def verify_rows(db):
    # Compare every hydrated row for the first-stage IDs, including all forms,
    # senses, translations and pronunciations. No projection of user tables.
    ids = 'SELECT id FROM main.words'
    filters = {
        'words': f'id IN ({ids})',
        'word_senses': f'word_id IN ({ids})',
        'word_phonetics': f'word_id IN ({ids})',
        'word_forms': f'word_id IN ({ids})',
        'word_categories': f'word_id IN ({ids})',
        'categories': 'id IN (SELECT category_id FROM main.word_categories)',
        'sense_translations': 'sense_id IN (SELECT id FROM main.word_senses)',
        'curated_words': 'id IN (SELECT curated_id FROM main.words)',
    }
    for table, condition in filters.items():
        actual = db.execute(f'SELECT * FROM main.{table} ORDER BY rowid').fetchall()
        full = db.execute(f'SELECT * FROM seed.{table} WHERE {condition} ORDER BY rowid').fetchall()
        require(actual == full, f'row mismatch in {table}')
        print(table, len(actual))


def snapshot(db, tables):
    return [db.execute(f'SELECT * FROM main.{table} ORDER BY rowid').fetchall()
            for table in tables]


def install(db, stop=False):
    # SQL model only. Attaching a local file does not prove Drift worker support.
    with db:
        for table in reversed(DICTIONARY):
            db.execute(f'DELETE FROM main.{table}')
        for table in DICTIONARY:
            db.execute(f'INSERT INTO main.{table} SELECT * FROM seed.{table}')
            if stop and table == 'word_senses':
                raise InterruptedError
        db.execute("""UPDATE app_meta SET value=(SELECT value FROM dataset_meta
                      WHERE key='dataset_version') WHERE key='local_dataset_version'""")
        db.execute("UPDATE app_meta SET value='seeded' WHERE key='last_sync_status'")
        validate(db)


def probe(directory):
    stage = json.loads((ROOT / 'assets/data/campaign.json').read_text())['stages'][0]
    require((stage['id'], stage['mode'], stage['cefrLevels'], stage['categories']) ==
            ('wildpaw_isle_1', 'orchardRush', ['A1'], ['Animals']), 'revisit first stage')
    args = (stage['cefrLevels'][0], stage['categories'][0])
    path = directory / 'vocab_seed.js'
    build_web_seed.OUT_JS = str(path)
    build_web_seed.main()
    script = path.read_bytes()
    expected = digest(script)
    print('Generated script SHA-256', expected)
    try:
        verified_seed(script[:-1] + b'!', expected)
    except ValueError as error:
        require(str(error) == 'seed digest mismatch', 'wrong failure')
    else:
        raise ValueError('altered script accepted')
    full = verified_seed(script, expected)
    small, pool = starter(full, args, 'starter:' + expected)
    print('Ordered pool', [row[1] for row in pool])
    for label, raw in [('full', full), ('starter', small)]:
        gz = gzip.compress(raw, compresslevel=9, mtime=0)
        wrapped = b'window.__lexiconVocabSeedB64="' + base64.b64encode(gz) + b'";\n'
        require(verified_seed(wrapped, digest(wrapped)) == raw, 'round trip')
        print(label, 'SQLite', len(raw), 'gzip', len(gz), 'JS', len(wrapped),
              'gzip(JS,6)', len(gzip.compress(wrapped, 6, mtime=0)), 'raw SHA-256', digest(raw))
    seed = directory / 'full.sqlite'
    seed.write_bytes(full)
    db = sqlite3.connect(':memory:')
    db.deserialize(small)
    db.execute('PRAGMA foreign_keys=ON')
    db.execute('ATTACH DATABASE ? AS seed', (str(seed),))
    verify_rows(db)
    word = pool[0][0]
    with db:
        db.execute("INSERT INTO game_sessions(id,game_type,stage_id,started_at) "
                   "VALUES ('probe','orchardRush',?,1)", (stage['id'],))
        db.execute("INSERT INTO answer_history(session_id,word_id,is_correct,answered_at) "
                   "VALUES ('probe',?,1,2)", (word,))
        db.execute('INSERT INTO learning_progress(word_id,attempts) VALUES (?,1)', (word,))
        db.execute('INSERT INTO player_vocabulary(word_id,saved,created_at,updated_at) '
                   'VALUES (?,1,2,2)', (word,))
    progress = snapshot(db, PLAYER)
    before = snapshot(db, DICTIONARY + ('app_meta',))
    try:
        install(db, stop=True)
    except InterruptedError:
        pass
    else:
        raise ValueError('interruption not exercised')
    require(before == snapshot(db, DICTIONARY + ('app_meta',)), 'rollback failed')
    require(progress == snapshot(db, PLAYER), 'progress changed after abort')
    install(db)
    for table in DICTIONARY + ('app_meta',):
        for a, b in (('main', 'seed'), ('seed', 'main')):
            require(not db.execute(f'SELECT * FROM {a}.{table} EXCEPT '
                                   f'SELECT * FROM {b}.{table} LIMIT 1').fetchone(), table)
    require(progress == snapshot(db, PLAYER), 'progress changed after upgrade')
    print('PASS digest rejection, pool parity, rollback, promotion, saved rows, integrity, FK')
    db.close()


if __name__ == '__main__':
    with tempfile.TemporaryDirectory() as folder:
        probe(Path(folder))
