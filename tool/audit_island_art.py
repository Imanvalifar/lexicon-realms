"""Check island art for byte duplicates, recolours and reused crops.

Run alongside prepare_scenery.py --check using the same development packages.
A match warrants visual inspection. This deliberately ignores file names,
colour and alpha, and checks horizontal reflections as well as central crops.
The Flutter tests check that each file is assigned to just one island.
"""
from hashlib import sha256
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.fft import dctn

ART = Path(__file__).resolve().parents[1] / 'assets/images'
MAX_DISTANCE = 10


def fingerprints(image):
    gray = image.convert('L')
    w, h = gray.size
    for fraction in (1, .9, .8, .7):
        dx, dy = round(w * (1 - fraction)), round(h * (1 - fraction))
        for x, y in ([(0, 0)] if fraction == 1 else
                     [(dx // 2, dy // 2), (0, 0), (dx, 0), (0, dy), (dx, dy)]):
            crop = gray.resize((48, 48), Image.Resampling.LANCZOS,
                               box=(x, y, x + w - dx, y + h - dy))
            for pixels in (np.asarray(crop), np.asarray(crop)[:, ::-1]):
                values = dctn(pixels, norm='ortho')[:10, :10].ravel()[1:]
                yield values > np.median(values)


def audit(files):
    hashes = {}
    prints = []
    for path in files:
        digest = sha256(path.read_bytes()).digest()
        if digest in hashes:
            raise ValueError(f'Identical files: {hashes[digest]} and {path}')
        hashes[digest] = path
        with Image.open(path) as image:
            # Exclude the translucent overlap and its codec padding.
            if path.parent.name == 'maps':
                image = image.crop((0, 0, image.width, 864))
            prints.append(list(fingerprints(image)))
    fingerprints_by_asset = np.asarray(prints)
    closest = (100, '', '')
    for i, path in enumerate(files):
        # Check every full illustration against every other asset's crops.
        delta = np.count_nonzero(fingerprints_by_asset[i, 0] != fingerprints_by_asset,
                                 axis=2)
        delta[i] = 100
        j, _ = np.unravel_index(delta.argmin(), delta.shape)
        score = int(delta[j].min())
        closest = min(closest, (score, path, files[j]))
        if score <= MAX_DISTANCE:
            raise ValueError(f'Review similar art ({score}/99): {path} and {files[j]}')
    print(f'{len(files)} distinct files, minimum distance {closest[0]}/99: '
          f'{closest[1].relative_to(ART)} and {closest[2].relative_to(ART)}')


if __name__ == '__main__':
    audit(sorted(ART.glob('*/*/*.avif')))
