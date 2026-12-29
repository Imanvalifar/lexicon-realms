"""Bake registered motion maps and extended terrain from the original art.

Development only: Python 3.11+, Pillow >=12 (AVIF), numpy and scipy.
Motion regions use percentages. Foreground contours and rotors use source pixels.
"""
import argparse
import io
import json
from tempfile import NamedTemporaryFile
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter, minimum_filter

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets/environment'
ART = ROOT / 'assets/images'
SCENES = json.loads(Path(__file__).with_name('scenery.json').read_text())


def publish(path, data):
    """Never expose a partially encoded texture to a running Flutter build."""
    if path.exists() and path.read_bytes() == data:
        return
    with NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        pending = Path(tmp.name)
        try:
            tmp.write(data)
            tmp.close()
            pending.chmod(0o644)
            pending.replace(path)
        finally:
            pending.unlink(missing_ok=True)


def save(image, path, **options):
    encoded = io.BytesIO()
    image.save(encoded, format=Image.registered_extensions()[path.suffix], **options)
    publish(path, encoded.getvalue())


def motion(image, scene, panel):
    w, h = image.size
    r, g, b, a = np.asarray(image.convert('RGBA'), dtype=float).transpose(2, 0, 1)
    y, x = np.ogrid[:h, :w]
    clip = lambda t: np.clip(t, 0, 1)

    def shape(points):
        assert len(points) % 2 == 0 and all(0 <= c <= 100 for c in points), points
        path = Image.new('L', image.size)
        draw = ImageDraw.Draw(path)
        coords = [round(n * (h if i % 2 else w) / 100) for i, n in enumerate(points)]
        if len(points) == 4:
            draw.rectangle(coords, fill=1)
        else:
            draw.polygon(coords, fill=1)
        return np.asarray(path, dtype=float)

    def regions(name, gate=1, anchored=False):
        result = np.zeros_like(r)
        for points in scene.get(name, []):
            zone = shape(points)
            if anchored:
                top, bottom = min(points[1::2]), max(points[1::2])
                zone *= clip((bottom - y * 100 / h) / (bottom - top)) ** .65
            result = np.maximum(result, zone)
        return result * gate

    # Restrict brush strokes to local colour families. Fences, windows,
    # stones and tree trunks within a foliage stroke should stay still.
    green = clip((g - r + 12) / 32) * clip((g - b - 12) / 40)
    petals = np.maximum(clip((r - g - 28) / 46) * clip((b - g + 16) / 40),
                        clip((b - g - 18) / 52) * clip((r - g + 18) / 30))
    blue = clip((b - r - 15) / 55) * clip((g - r - 5) / 36)
    foam = clip((b - r + 5) / 26) * clip((b - 108) / 86)
    hot = clip((r - b - 68) / 80) * clip((r - 102) / 90)
    wind = np.maximum.reduce([
        regions('leaves', green), regions('flowers', petals),
        regions('grass', green * .31), regions('sway', anchored=True),
        regions('haze', .47), regions('fabric', .8, True),
    ])
    surface = regions('water', blue)
    falls = regions('falls', foam)
    lava = regions('lava', hot)
    vx = surface * .65
    vy = np.maximum.reduce([falls, lava * .64, surface * .19])
    for dx, dy, *polygon in scene.get('flow', []):
        assert -1 <= dx <= 1 and 0 <= dy <= 1
        zone = shape(polygon)
        vx = np.where(zone, dx, vx)
        vy = np.where(zone, dy, vy)

    emission = np.maximum(lava, regions('shine', .65))
    for cx, cy, radius in scene.get('lights', []):
        d2 = (x - cx * w / 100)**2 + (y - cy * h / 100)**2
        emission = np.maximum(emission, np.exp(-d2 / (radius * w / 100)**2))

    # Keep displacement inside the silhouette and out of the feathered join.
    safe = minimum_filter(a, size=9) == 255
    safe &= regions('protect') == 0
    if panel:
        safe &= y < h * .862
    safe = gaussian_filter(safe.astype(float), 1.8) * safe

    def pack(channel):
        # Linear, low-amplitude motion. Quantize before PNG compression.
        value = gaussian_filter(channel, 1.45) * safe
        return np.rint(value * 31) / 31

    # Flutter supplies premultiplied samples. Keep alpha >= .5 so direction
    # survives premultiplication, and reserve exact neutral [128,0,0,255].
    rgba = np.stack([128 + pack(vx)*124, pack(vy)*255, pack(emission)*255,
                     255 - pack(wind)*127], axis=-1)
    mask = Image.fromarray(rgba.round().astype('uint8'))
    mask = mask.resize((round(w / 3), round(h / 3)), Image.Resampling.BOX)
    # Quantize after area filtering, preserving the neutral channels.
    pixels = np.asarray(mask, dtype=float)
    mask = Image.fromarray(np.minimum(255, np.rint(pixels / 8) * 8).astype("uint8"))
    assert mask.getbbox() and len(np.unique(np.asarray(mask).reshape(-1,4),axis=0)) > 2
    return mask


def rotor(image, spec, name):
    """Pack a registered roof plate and the original sail into one sheet."""
    x, y, radius = spec['pivot']
    hub = spec['hub']
    left, top = x - radius, y - radius
    d = radius * 2
    source = image.convert('RGBA').crop((left, top, x + radius, y + radius))
    blade = spec['blade']
    outline = [(u-left, v-top) for u, v in zip(blade[::2], blade[1::2])]
    alpha = Image.new('L', source.size)
    ImageDraw.Draw(alpha).polygon(outline, 255)
    sail = source.copy()
    sail.putalpha(alpha.filter(ImageFilter.GaussianBlur(.48)))
    # The other tips extend beyond the source. Recover their full span
    # from the single intact sail, keeping the painted hub stationary.
    blades = Image.new('RGBA', source.size)
    for angle in range(0, 360, 90):
        blades.alpha_composite(sail.rotate(angle))
    spindle = Image.new('L', source.size)
    ImageDraw.Draw(spindle).ellipse((radius-hub, radius-hub, radius+hub, radius+hub), 255)
    blades.paste(source, (0, 0), spindle)
    plate = Image.new('RGBA', source.size)
    u, v, start, end = spec['patch']
    with Image.open(ROOT / 'tool/plates' / (name + '.webp')) as roof:
        plate.paste(roof, (u-left, v-top))
    yy, xx = np.ogrid[top:y+radius, left:x+radius]
    if (u, v) == (left, top) and (start, end) == (x + radius, y + radius):
        # A freestanding rotor needs a clean plate on all four sides.
        distance = np.minimum(np.minimum(xx-left, start-xx), np.minimum(yy-top, end-yy))
    else:
        # Bank-mounted sails extend beyond the top and right edges.
        distance = np.minimum(xx-start, end-yy)
    fade = np.clip(distance / 12, 0, 1)
    plate.putalpha(Image.fromarray((255 * fade * (xx < image.width)).astype('uint8')))
    sheet = Image.new('RGBA', (2*d, d))
    sheet.paste(plate)
    sheet.paste(blades, (d, 0))
    return sheet


def quilt(inputs):
    """Synthesize one non-periodic clearing from matching panels.

    Sample the unobstructed middle of matching paintings at native scale.
    Minimize overlap error among candidate patches, cross-fading only a
    narrow boundary. No reflection, rescaling or repeating tiles.
    """
    sources = []
    for key in inputs:
        with Image.open(ART / (key + '.avif')) as im:
            rect = SCENES[key].get('swatch')
            if rect:
                sources.append(np.asarray(im.crop(rect).convert('RGB'), dtype=np.float32))
    assert sources, f'No unobstructed ground sample for {inputs}'
    rng = np.random.default_rng(907)
    size, overlap = 88, 14
    step = size - overlap
    n = 1024
    field = np.zeros((n + size, n + size, 3), np.float32)
    ramp = np.linspace(0, 1, overlap, dtype=np.float32)
    for y in range(0, n, step):
        for x in range(0, n, step):
            target = field[y:y+size, x:x+size]
            weight = np.ones((size, size), np.float32)
            if y:
                weight[:overlap] = ramp[:, None]
            if x:
                weight[:, :overlap] = np.minimum(weight[:, :overlap], ramp)
            best = None
            error = float('inf')
            for _ in range(15):
                source = sources[rng.integers(len(sources))]
                v, u = rng.integers([source.shape[0]-size+1, source.shape[1]-size+1])
                patch = source[v:v+size, u:u+size]
                diff = patch[::4, ::4] - target[::4, ::4]
                score = (diff**2 * (1 - weight[::4, ::4, None])).sum()
                if score < error:
                    best, error = patch, score
            target += (best - target) * weight[:, :, None]
    # The panels are spaced 864 px apart, with the original 160 px overlap.
    alpha = np.clip((990 - np.arange(n)[:, None]) / 110, 0, 1)
    alpha = alpha**2 * (3 - 2*alpha)
    result = Image.fromarray(field[:n, :n].round().astype('uint8'))
    result.putalpha(Image.fromarray(np.broadcast_to((255*alpha).round().astype('uint8'), (n, n))))
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true', help='check inventory, registration and mask pixels')
    args = parser.parse_args()
    inventory = {str(f.relative_to(ART).with_suffix('')).replace('\\', '/')
                 for kind in ['maps', 'realms'] for f in ART.glob(f'*/{kind}/*.avif')}
    assert inventory == SCENES.keys(), inventory ^ SCENES.keys()
    for folder in ['masks', 'ground', 'layers']:
        (OUT / folder).mkdir(parents=True, exist_ok=True)
    grounds = {}
    definitions = ['// Generated by tool/prepare_scenery.py. Edit tool/scenery.json instead.',
                   "part of 'environment_art.dart';", '', 'const environments = <String, EnvironmentArt>{']
    for key, scene in sorted(SCENES.items()):
        world, kind, name = key.split('/')
        panel = kind == 'maps'
        ground = scene.get('ground')
        assert bool(ground) == panel
        if panel:
            grounds.setdefault(f'{world}_{ground}', []).append(key)
        with Image.open(ART / (key + '.avif')) as im:
            if panel:
                assert im.size == (492, 1024)
            mask = motion(im, scene, panel)
            path = OUT / 'masks' / f'{world}_{name}.png'
            if args.check:
                assert np.array_equal(mask, Image.open(path)), key
            else:
                save(mask, path, optimize=True)
            extension = f", Ground.{ground}" if panel else ''
            if spec := scene.get('rotor'):
                if not panel:
                    extension += ", null"
                layer = OUT / 'layers' / f'{world}_{name}.webp'
                sheet = rotor(im, spec, f'{world}_{name}')
                if args.check:
                    assert Image.open(layer).size == sheet.size
                else:
                    save(sheet, layer, quality=95, method=6)
                x, y, radius = spec['pivot']
                extension += f", Rotor({x}, {y}, {radius}, {spec['rate']})"
            if points := scene.get('foreground'):
                assert panel and len(points) >= 3, key
                assert all(0 <= x <= im.width and 0 <= y <= 160 for x, y in points), key
                assert len({x < im.width/2 for x, _ in points}) == 1, key
                if not scene.get('rotor'):
                    extension += ", null"
                offsets = ', '.join(f'Offset({x}, {y})' for x, y in points)
                extension += f", [{offsets}]"
            if split := scene.get('bankSplit'):
                assert panel and len(split) == 2 and all(100 < x < im.width - 100 for x in split), key
                if not scene.get('foreground'):
                    if not scene.get('rotor'):
                        extension += ", null"
                    extension += ", []"
                extension += f", (top: {split[0]}, bottom: {split[1]})"
            definitions.append(f"  '{key}': EnvironmentArt('{key}', {im.width}, {im.height}, "
                               f"Biome.{scene['biome']}, {scene['wind']}{extension}),")
    definitions.append('};\n')
    dart = ROOT / 'lib/core/environment/environment_art.g.dart'
    data = '\n'.join(definitions)
    if args.check:
        assert data == dart.read_text()
    else:
        publish(dart, data.encode())
    for name, keys in grounds.items():
        path = OUT / 'ground' / f'{name}.avif'
        if not args.check:
            save(quilt(keys), path, quality=63, speed=7, max_threads=2)
        with Image.open(path) as im:
            assert im.size == (1024, 1024) and im.mode == 'RGBA'
    print(f'{len(SCENES)} masks, {len(grounds)} clearings, '
          f'{sum(p.stat().st_size for p in OUT.glob("*/*")):,} bundled bytes')


if __name__ == '__main__':
    main()
