"""Derive the A1 starter from the exact compact seed in the staged web release."""
import base64
import gzip
import hashlib
import json
import sqlite3
from pathlib import Path

PLAYER = ('game_sessions', 'answer_history', 'learning_progress', 'player_vocabulary',
          'translation_reports')
POOL = """SELECT * FROM words WHERE level=? AND primary_category=?
          ORDER BY (frequency_rank IS NULL), frequency_rank ASC LIMIT 400"""


def require(ok, message):
    if not ok:
        raise ValueError(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def verified_gzip(script, expected):
    require(digest(script) == expected, 'seed digest mismatch')
    # The seed builder writes a text file. Verify the exact transport hash
    # before accepting either platform's terminal newline.
    script = script.removesuffix(b'\n').removesuffix(b'\r')
    prefix = b'window.__lexiconVocabSeedB64="'
    require(script.startswith(prefix) and script.endswith(b'";'), 'seed wrapper')
    return base64.b64decode(script[len(prefix):-2], validate=True)


def verified_seed(script, expected):
    return gzip.decompress(verified_gzip(script, expected))


def stage_parts(site, compressed, full_hash, raw):
    """Address the exact JSON bodies by hash, with no executable payload."""
    folder = site / 'seed-parts'
    folder.mkdir(exist_ok=True)

    def write(value):
        data = json.dumps(value, sort_keys=True, separators=(',', ':')).encode('ascii')
        key = digest(data)
        (folder / (key + '.json')).write_bytes(data)
        return key

    size = 256 * 1024
    return write({
        'format': 1,
        'fullIntegrity': 'sha256-' + full_hash,
        'fullSqliteSha256': digest(raw),
        'sqliteBytes': len(raw),
        'gzipSha256': digest(compressed),
        'gzipBytes': len(compressed),
        'pieceBytes': size,
        'pieces': [write(base64.b64encode(compressed[i:i+size]).decode('ascii'))
                   for i in range(0, len(compressed), size)],
    })


def validate(db):
    require(db.execute('PRAGMA integrity_check').fetchall() == [('ok',)], 'integrity')
    require(not db.execute('PRAGMA foreign_key_check').fetchall(), 'foreign keys')


def starter(full, args, identity):
    db = sqlite3.connect(':memory:')
    db.deserialize(full)
    db.execute('PRAGMA foreign_keys=ON')
    validate(db)
    require(all(not db.execute(f'SELECT 1 FROM {t} LIMIT 1').fetchone()
                for t in PLAYER), 'unexpected user records in input')
    pool = db.execute(POOL, args).fetchall()
    require(len(pool) >= 12, 'production would widen to the entire level')
    with db:
        db.execute('CREATE TEMP TABLE selected AS ' + POOL, args)
        db.execute('DELETE FROM words WHERE id NOT IN (SELECT id FROM selected)')
        db.execute('DELETE FROM curated_words WHERE id NOT IN '
                   '(SELECT curated_id FROM selected WHERE curated_id IS NOT NULL)')
        db.execute('DELETE FROM expressions')
        db.execute('DELETE FROM categories WHERE id NOT IN '
                   '(SELECT category_id FROM word_categories)')
        # Mark this as incomplete even if the original seed metadata changes.
        db.execute("INSERT INTO dataset_meta VALUES ('web_seed_state','incomplete')")
        db.execute("DELETE FROM dataset_meta WHERE key LIKE '%count'")
        db.execute("INSERT INTO dataset_meta VALUES ('word_count',?)", (str(len(pool)),))
        db.execute("UPDATE dataset_meta SET value=? WHERE key='dataset_version'", (identity,))
        db.execute("UPDATE app_meta SET value=? WHERE key='local_dataset_version'", (identity,))
        db.execute("UPDATE app_meta SET value='starter' WHERE key='last_sync_status'")
        db.execute('ANALYZE')
    db.execute('VACUUM')
    validate(db)
    require(db.execute(POOL, args).fetchall() == pool, 'ordered question pool changed')
    missing = db.execute("""
        SELECT w.id FROM words w LEFT JOIN curated_words c ON c.id=w.curated_id
        WHERE coalesce(c.level,w.level) != ? OR coalesce(c.category,w.primary_category) != ?
           OR (w.curated_id IS NOT NULL AND c.id IS NULL)
           OR NOT EXISTS (
               SELECT 1 FROM word_senses s JOIN sense_translations t ON t.sense_id=s.id
               WHERE s.word_id=w.id AND t.language_code='fa'
                 AND trim(t.meaning)!='' AND trim(s.definition_en)!='')
    """, args).fetchall()
    require(not missing, f'incomplete entries {missing}')
    raw = db.serialize()
    db.close()
    return raw, pool


def stage_starter(site: Path, full_hash: str) -> dict:
    """Bind the starter to the full script hash already computed for this release."""
    stage = json.loads((site / 'assets/assets/data/campaign.json').read_text(encoding='utf8'))['stages'][0]
    require((stage['id'], stage['mode'], stage['cefrLevels'], stage['categories']) ==
            ('wildpaw_isle_1', 'orchardRush', ['A1'], ['Animals']), 'revisit first stage')
    args = (stage['cefrLevels'][0], stage['categories'][0])
    script = (site / 'vocab_seed.js').read_bytes()
    expected = base64.b64decode(full_hash, validate=True).hex()
    compressed = verified_gzip(script, expected)
    full = gzip.decompress(compressed)
    raw, pool = starter(full, args, 'starter:' + expected)
    payload = base64.b64encode(gzip.compress(raw, compresslevel=9, mtime=0))
    # A late or retried starter must never fill the full seed's global.
    wrapped = b'window.__lexiconStarterB64="' + payload + b'";\n'
    path = 'starter/' + digest(wrapped) + '.js'
    (site / 'starter').mkdir(exist_ok=True)
    (site / path).write_bytes(wrapped)
    return {
        'format': 1,
        'state': 'incomplete',
        'partsManifestSha256': stage_parts(site, compressed, full_hash, full),
        'stageId': stage['id'],
        'level': args[0],
        'wordCount': len(pool),
        'path': path,
        'scriptIntegrity': 'sha256-' + base64.b64encode(hashlib.sha256(wrapped).digest()).decode(),
        'sqliteSha256': digest(raw),
        'fullIntegrity': 'sha256-' + full_hash,
        'fullSqliteSha256': digest(full),
    }
