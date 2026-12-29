"""Register the opacity of adjacent map paintings without re-encoding their RGB.

Run before prepare_scenery.py using the same development dependencies. Coordinates
in map_joins.json are sparse art-direction guides within the 492 x 160 overlap.
"""
import argparse
import io
import json
import re
import struct
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, maximum_filter
from scipy.sparse import csr_matrix
from scipy.sparse.csgraph import breadth_first_order, maximum_flow

from prepare_scenery import ART, ROOT, publish

GUIDES = json.loads(Path(__file__).with_name('map_joins.json').read_text())
HEIGHT, WIDTH, STEP = 1024, 492, 864
OVERLAP = HEIGHT - STEP


def matte(upper, lower, guide):
    """Find a connected cut around the contours, including overhangs.

    Neighbouring pixels prefer to stay in the same painting. Crossing into
    the other painting is cheap where colours agree or where the change
    follows a real edge. The vertical bias keeps the boundary in the overlap.
    """
    top = upper.astype(float)
    bottom = lower.astype(float)

    def distance(a, b):
        return np.sqrt(np.mean((a - b) ** 2, axis=-1))

    delta = distance(top, bottom)
    ids = np.arange(delta.size).reshape(delta.shape)
    source, sink = delta.size, delta.size + 1
    rows, cols, weights = [], [], []

    def edge(i, j, cost):
        rows.append(i.ravel())
        cols.append(j.ravel())
        weights.append(cost.ravel())

    for i, j in [(np.s_[:, :-1], np.s_[:, 1:]), (np.s_[:-1, :], np.s_[1:, :])]:
        gradient = np.maximum(distance(top[i], top[j]), distance(bottom[i], bottom[j]))
        mismatch = (delta[i] + delta[j]) / 2
        for a, b in [(i, j), (j, i)]:
            crossing = distance(top[a], bottom[b])
            extra = np.maximum(0, crossing - 1.2 * gradient)
            edge(ids[a], ids[b], 4 + .1 * mismatch + .18 * crossing + 1.2 * extra)

    target = np.full(WIDTH, 64)
    if guide:
        x, y = zip(*guide)
        assert all(0 <= i < WIDTH and 0 < j < OVERLAP for i, j in guide)
        assert all(a < b for a, b in zip(x, x[1:]))
        target = np.interp(np.arange(WIDTH), x, y)
    offset = np.arange(OVERLAP)[:, None] - target
    bias = np.abs(offset) * (.66 if guide else .023)
    bias[:3] = bias[-3:] = 10000
    edge(np.full_like(ids, source), ids, bias * (offset < 0))
    edge(ids, np.full_like(ids, sink), bias * (offset >= 0))
    costs = np.rint(np.concatenate(weights) * 32).astype(np.int32)
    graph = csr_matrix((costs, (np.concatenate(rows), np.concatenate(cols))),
                       shape=(sink + 1, sink + 1))
    residual = graph - maximum_flow(graph, source, sink).flow
    region = np.zeros(sink + 1)
    region[breadth_first_order(residual, source, return_predecessors=False)] = 1
    solid = region[:-2].reshape(delta.shape)

    # Antialias the edge. Allow a slightly wider transition only on matching
    # textures, never the previous full-height dissolve across a landmark.
    detail = maximum_filter(gaussian_filter(delta, 1), size=9)
    sharp = np.clip((detail - 16) / 16, 0, 1)
    alpha = gaussian_filter(solid, .88) * sharp + gaussian_filter(solid, 3) * (1 - sharp)
    alpha[0], alpha[-1] = 1, 0
    return np.rint(255 * alpha).astype(np.uint8)


def planes(data):
    """Read only the two still AVIF layouts used by this project.

    Both have one contiguous extent per item. Older exports store its address
    in base_offset, newer ones in extent_offset. Reject unfamiliar layouts.
    """
    p = data.index(b'iloc')
    start = data.index(b'mdat') + 4
    assert data[p+4:p+12] in (bytes.fromhex('0000000044400002'), bytes.fromhex('0000000044000002'))
    assert struct.unpack_from('>I', data, start - 8)[0] == len(data) - start + 8
    base = data[p+9] == 0x40
    cursor = p + 12
    chunks = {}
    for item in (1, 2):
        assert struct.unpack_from('>HH', data, cursor) == (item, 0)
        cursor += 4
        address = cursor if base else cursor + 2
        if base:
            cursor += 4
        count, offset, length = struct.unpack_from('>HII', data, cursor)
        assert count == 1 and (not base or offset == 0)
        position = struct.unpack_from('>I', data, address)[0]
        chunks[item] = (position, address, cursor + 6, data[position:position+length])
        cursor += 10
    end = start
    for position, _, _, payload in sorted(chunks.values()):
        assert position == end and payload
        end += len(payload)
    assert end == len(data)
    return start, chunks


def replace_alpha(data, pixels, alpha):
    # Use the AVIF encoder for the auxiliary monochrome stream alone. Copy
    # the primary compressed stream byte-for-byte to avoid generation loss.
    carrier = np.full_like(pixels, 255)
    carrier[:, :, 3] = alpha
    stream = io.BytesIO()
    Image.fromarray(carrier).save(stream, format='AVIF', quality=100, speed=8, max_threads=1)
    packet = planes(stream.getvalue())[1][2][3]
    start, chunks = planes(data)
    result = bytearray(data[:start])
    for item in sorted(chunks, key=chunks.get):
        _, address, length, content = chunks[item]
        if item == 2:
            content = packet
        struct.pack_into('>I', result, address, len(result))
        struct.pack_into('>I', result, length, len(content))
        result.extend(content)
    struct.pack_into('>I', result, start - 8, len(result) - start + 8)
    decoded = np.asarray(Image.open(io.BytesIO(result)))
    assert np.array_equal(decoded[:, :, :3], pixels[:, :, :3])
    assert np.array_equal(decoded[:, :, 3], alpha)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    args = parser.parse_args()
    routes = ROOT / 'lib/features/home/presentation/widgets/map/map_scenery.dart'
    panels = re.findall(r'MapArtStyle\.\w+\s*=>\s*const\s*\[([^]]+)\]', routes.read_text())
    assert panels, 'Missing map routes'
    seen = set()
    changed = 0
    for world in ['adult', 'kid']:
        for route in panels:
            names = re.findall(r"'(\w+)'", route)
            assert len(names) == 3
            for name, next_name in zip(names, names[1:]):
                key = f'{world}/{name}'
                assert key not in seen, key
                seen.add(key)
                path = ART / world / 'maps' / f'{name}.avif'
                upper = np.asarray(Image.open(path))
                lower = np.asarray(Image.open(path.with_name(next_name + '.avif')))
                assert lower.shape == upper.shape == (HEIGHT, WIDTH, 4)
                assert lower[:OVERLAP, :, 3].min() == 255
                alpha = np.full((HEIGHT, WIDTH), 255, dtype=np.uint8)
                alpha[STEP:] = matte(upper[STEP:, :, :3], lower[:OVERLAP, :, :3], GUIDES.get(key))
                if np.array_equal(upper[:, :, 3], alpha):
                    continue
                if args.check:
                    raise ValueError(f'Outdated overlap for {key}')
                publish(path, replace_alpha(path.read_bytes(), upper, alpha))
                changed += 1
    assert not GUIDES.keys() - seen, GUIDES.keys() - seen
    print(f'{len(seen)} map joins, {changed} changed')


if __name__ == '__main__':
    main()
