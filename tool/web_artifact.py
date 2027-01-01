"""Bind each staged Flutter build to its compiled mode, source run and dictionary."""
import argparse
import base64
import gzip
import hashlib
import json
import os
from pathlib import Path
import re
import sqlite3
import tarfile
from urllib.parse import quote

if __package__:
    from .web_starter import digest, require, verified_gzip
else:
    from web_starter import digest, require, verified_gzip

DEV_ROOT = Path(__file__).resolve().parents[1] / 'build/dev-guest'
DEV_ORIGIN = 'https://dev.lexiconrealms.ir'
RELEASE = 'release'
TRIAL = 'dev-guest-trial'
ROLLBACK = 'dev-guest-rollback'
MODES = (RELEASE, TRIAL, ROLLBACK)


def guest_bootstrap(*, loopback_port=None, preview_only=False) -> str:
    # The CLI never takes an origin, port or test controls from its caller.
    origin = DEV_ORIGIN
    if loopback_port is not None:
        if type(loopback_port) is not int or not 1024 <= loopback_port <= 65535:
            raise ValueError('Invalid loopback test port')
        origin = f'http://127.0.0.1:{loopback_port}'
    elif preview_only:
        raise ValueError('Preview requires a disposable loopback origin')
    policy = dict(origin=origin, play=not preview_only, diagnostics=loopback_port is not None)
    source = Path(__file__).with_name('guest_starter.js').read_text(encoding='utf8')
    marker = '/* guest policy */ {}'
    if source.count(marker) != 1:
        raise SystemExit('Missing guest policy marker')
    return source.replace(marker, json.dumps(policy))


def guest_section(script):
    return '/* guest start */' + script + '/* guest end */'


def provenance():
    result = {key: os.environ.get('GITHUB_' + name) for key, name in (
        ('repository', 'REPOSITORY'), ('commit', 'SHA'), ('ref', 'REF'),
        ('run', 'RUN_ID'), ('attempt', 'RUN_ATTEMPT'))}
    if 'DEV_TRIAL_HEAD' in os.environ:
        result['headCommit'] = os.environ['DEV_TRIAL_HEAD']
    return result


def sha(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def payload_hash(site, mode):
    files = {}
    for path in site.rglob('*'):
        require(not path.is_symlink(), 'unexpected site symlink')
        name = path.relative_to(site).as_posix()
        if path.is_file() and name != mode + '.json':
            if mode == RELEASE and name == 'sha256sums.txt':
                continue  # Added after release.json is sealed.
            files[name] = sha(path)
    return digest(json.dumps(files, sort_keys=True).encode())


def embedded(bootstrap, name):
    prefix = f'  const {name} = '
    require(bootstrap.count(prefix) == 1, f'missing or ambiguous {name}')
    return json.JSONDecoder().raw_decode(bootstrap.split(prefix)[1])[0]


def dictionary(site, starter):
    script = (site / 'vocab_seed.js').read_bytes()
    full = digest(script)
    integrity = 'sha256-' + base64.b64encode(bytes.fromhex(full)).decode()
    original = verified_gzip(script, full)
    raw = gzip.decompress(original)
    require(starter['fullIntegrity'] == integrity and
            starter['fullSqliteSha256'] == digest(raw), 'unbound full seed')
    db = sqlite3.connect(':memory:')
    try:
        db.deserialize(raw)
        schema = db.execute("SELECT value FROM dataset_meta WHERE key='schema_version'").fetchone()
        require(schema and schema[0], 'missing dictionary schema')
    finally:
        db.close()

    def part(key):
        require(re.fullmatch('[a-f0-9]{64}', key), 'invalid seed object name')
        data = (site / 'seed-parts' / (key + '.json')).read_bytes()
        require(digest(data) == key, 'corrupt recovery object')
        return json.loads(data)

    key = starter['partsManifestSha256']
    manifest = part(key)
    require(manifest['fullIntegrity'] == integrity and
            manifest['fullSqliteSha256'] == digest(raw), 'wrong recovery manifest')
    compressed = b''.join(base64.b64decode(part(k), validate=True) for k in manifest['pieces'])
    require(digest(compressed) == manifest['gzipSha256'] and compressed == original,
            'wrong recovery parts')
    return dict(fullSeedSha256=full, schema=schema[0], partsManifestSha256=key)


def describe(site, mode):
    require(mode in MODES, 'unknown build mode')
    main = (site / 'main.dart.js').read_bytes()
    markers = set(re.findall(rb'lexicon-build-[a-z-]+', main))
    require(markers == {('lexicon-build-' + mode).encode()}, 'wrong compiled Flutter mode')
    boot = (site / 'flutter_bootstrap.js').read_text(encoding='utf8')
    require(not any(name in boot for name in ('openStarterQA', 'probeStarterQA', 'lexiconGuestPlayQA')),
            'synthetic QA entry in release')
    installer = guest_bootstrap() if mode == TRIAL else ''
    require(boot.count(guest_section(installer)) == 1, 'wrong Dev installer or origin')
    if mode != TRIAL:
        require('const {origin, play, diagnostics}' not in boot and DEV_ORIGIN not in boot,
                'unexpected guest installer')
    require('async openFull(' in boot and 'async resumeSeed(' in boot and
            'lexicon.pending-guest-seed.v1' in boot, 'missing recovery guard')
    hashes = embedded(boot, 'hashes')
    index = (site / 'index.html').read_text(encoding='utf8')
    for name in ('main.dart.js', 'flutter_bootstrap.js', 'drift_worker.js', 'sqlite3.wasm',
                 'seed_writer.mjs', 'seed_parts.mjs', 'vocab_seed.js'):
        token = base64.b64encode(bytes.fromhex(sha(site / name))).decode()
        if name != 'flutter_bootstrap.js':
            require(hashes.get(name) == token, f'unbound {name}')
        if name in ('main.dart.js', 'flutter_bootstrap.js'):
            require(f'"{name}?v={quote(token, safe="")}"' in index, f'stale {name}')
    starter = embedded(boot, 'starter')
    path = starter['path']
    require(re.fullmatch(r'starter/[a-f0-9]{64}\.js', path) and
            sha(site / path) == Path(path).stem, 'invalid starter asset')
    return dict(format=1, mode=mode, target='standard' if mode == RELEASE else DEV_ORIGIN + '/',
                **provenance(), dictionary=dictionary(site, starter),
                payloadSha256=payload_hash(site, mode))


def record_build(site, mode):
    data = describe(site, mode)
    (site / (mode + '.json')).write_text(json.dumps(data, sort_keys=True) + '\n', encoding='utf8')


def check_build(site, mode, *, promote=False):
    manifests = [name for name in MODES if (site / (name + '.json')).exists()]
    require(manifests == [mode], 'missing or wrong artifact identity')
    actual = json.loads((site / (mode + '.json')).read_bytes())
    expected = describe(site, mode)
    if promote:
        require(mode == RELEASE and expected['ref'] == 'refs/heads/main' and
                os.environ.get('GITHUB_EVENT_NAME') in ('push', 'workflow_dispatch') and
                all(provenance().values()), 'promotion requires main release provenance')
        # Rerunning only a failed deploy job keeps the original verify job's archive.
        expected['attempt'] = os.environ.get('VERIFIED_BUILD_ATTEMPT', expected['attempt'])
    require(actual == expected, 'incorrect build provenance, origin or payload')
    return actual


def check_dev_sites(root):
    trial = check_build(root / TRIAL, TRIAL)
    rollback = check_build(root / ROLLBACK, ROLLBACK)
    require(trial['dictionary'] == rollback['dictionary'], 'incompatible recovery dictionary')
    for mode in (TRIAL, ROLLBACK):
        site = root / mode
        require('const startupAssets = ' in (site / 'offline.js').read_text(encoding='utf8'),
                'missing startup recovery worker')
        try:
            check_build(site, RELEASE)
        except ValueError:
            continue
        raise ValueError('Dev artifact passed the ordinary release gate')
    return trial['dictionary']


def package_dev(root):
    shared = check_dev_sites(root)
    bundle = root / 'package'
    bundle.mkdir()
    archives = {}
    for mode in (TRIAL, ROLLBACK):
        path = bundle / (mode + '.tar.gz')
        with tarfile.open(path, 'w:gz', compresslevel=1) as archive:
            archive.add(root / mode, arcname=mode)
        archives[path.name] = sha(path)
    pair = dict(format=1, target=DEV_ORIGIN + '/', **provenance(), dictionary=shared, archives=archives)
    (bundle / 'dev-guest-pair.json').write_text(json.dumps(pair, sort_keys=True) + '\n', encoding='utf8')
    return bundle


def verify_dev_pair(bundle, destination):
    destination.mkdir()
    pair = json.loads((bundle / 'dev-guest-pair.json').read_bytes())
    archives = {}
    for mode in (TRIAL, ROLLBACK):
        path = bundle / (mode + '.tar.gz')
        archives[path.name] = sha(path)
        require(archives[path.name] == pair['archives'][path.name], 'wrong Dev archive digest')
        with tarfile.open(path, 'r:gz') as archive:
            for member in archive:
                require((member.isfile() or member.isdir()) and
                        Path(member.name).parts[:1] == (mode,) and '..' not in Path(member.name).parts,
                        'unexpected Dev archive member')
            archive.extractall(destination, filter='data')
    shared = check_dev_sites(destination)
    require(pair == dict(format=1, target=DEV_ORIGIN + '/', **provenance(),
                         dictionary=shared, archives=archives), 'wrong pair identity or origin')
    print('PASS verified Dev-only trial and installer-off rollback, standard gate refused both', shared)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('action', choices=['check-release', 'promote', 'package-dev'])
    parser.add_argument('site', type=Path)
    args = parser.parse_args()
    if args.action == 'package-dev':
        bundle = package_dev(args.site)
        verify_dev_pair(bundle, args.site / 'checked')
    else:
        print(check_build(args.site, RELEASE, promote=args.action == 'promote'))
