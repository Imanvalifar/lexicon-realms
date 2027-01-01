"""Opt-in release staging for the three large Flutter startup transfers."""
import base64
import gzip
import hashlib
import json
from pathlib import Path
from urllib.parse import quote

PIECE_BYTES = 256 * 1024


def sha(data):
    return hashlib.sha256(data).hexdigest()


def replace_once(path, marker, value):
    source = path.read_text(encoding='utf8')
    if source.count(marker) != 1:
        raise ValueError(f'Expected one {marker} in {path}')
    path.write_text(source.replace(marker, value), encoding='utf8')


def stage_fonts(site, assets):
    # Preserve the manifest and all font descriptors byte for byte. Flutter's
    # asset resolver maps only these keys to their immutable release copies.
    root = (site / 'assets').resolve()
    folder = root / 'startup-fonts'
    folder.mkdir()

    def alias(key):
        path = (root / key).resolve()
        if not path.is_relative_to(root) or not path.is_file():
            raise ValueError(f'Invalid local font asset: {key}')
        raw = path.read_bytes()
        digest = hashlib.sha256(raw).digest()
        target = folder / (digest.hex() + path.suffix)
        target.write_bytes(raw)
        name = target.relative_to(root).as_posix()
        assets['assets/' + name] = dict(
            size=len(raw), integrity='sha256-' + base64.b64encode(digest).decode(), cacheFirst=True)
        return name

    manifest = alias('FontManifest.json')
    families = json.loads((root / manifest).read_bytes())
    keys = {font['asset'] for family in families for font in family['fonts']}
    aliases = {key: alias(key) for key in sorted(keys)}
    marker = '  for (const build of _flutter.buildConfig.builds) {'
    replace_once(site / 'flutter_bootstrap.js', marker,
                 f'  _flutter.buildConfig.fontManifest = {json.dumps(manifest)};\n'
                 '  _flutter.buildConfig.extraAssets = Object.assign({}, '
                 f'_flutter.buildConfig.extraAssets, {json.dumps(aliases)});\n' + marker)


def stage_recovery(site: Path):
    # Flutter appends its own variant, JS and WASM filenames. Version the
    # entire group, keeping canonical copies for the release verification job.
    renderer = site / 'canvaskit'
    files = {variant + name: (renderer / variant / name).read_bytes()
             for variant in ('', 'chromium/') for name in ('canvaskit.js', 'canvaskit.wasm')}
    group = sha(json.dumps({k: sha(v) for k, v in files.items()}, sort_keys=True).encode())
    base = f'canvaskit/{group}/'
    parts = site / 'startup-parts'
    parts.mkdir()
    assets = {}

    def add(path, raw):
        compressed = gzip.compress(raw, compresslevel=6, mtime=0)
        keys = []
        for offset in range(0, len(compressed), PIECE_BYTES):
            piece = compressed[offset:offset + PIECE_BYTES]
            key = sha(piece)
            (parts / (key + '.bin')).write_bytes(piece)
            keys.append(key)
        assets[path] = dict(integrity='sha256-' + base64.b64encode(hashlib.sha256(raw).digest()).decode(),
                            size=len(raw), gzipHash=sha(compressed), compressed=len(compressed),
                            pieces=keys)

    main = (site / 'main.dart.js').read_bytes()
    token = base64.b64encode(hashlib.sha256(main).digest()).decode()
    add('main.dart.js?v=' + quote(token, safe=''), main)
    for name, raw in files.items():
        path = base + name
        (site / path).parent.mkdir(parents=True, exist_ok=True)
        (site / path).write_bytes(raw)
        if name.endswith('.wasm'):
            add(path, raw)
    stage_fonts(site, assets)

    # Embed the trusted allowlist in the worker. No runtime manifest fetch,
    # dynamic code loading, or dependency on a second worker script version.
    worker = Path(__file__).with_suffix('.js').read_text(encoding='utf8')
    manifest = json.dumps(assets, sort_keys=True, separators=(',', ':'))
    replace_once(site / 'offline.js', '/* startup delivery */',
                 f'const startupAssets = {manifest};\n{worker}')
    replace_once(site / 'flutter_bootstrap.js', "canvasKitBaseUrl: 'canvaskit/'",
                 f"canvasKitBaseUrl: '{base}'")
    replace_once(site / 'index.html', '/* prepare startup retry */ false', 'true')
