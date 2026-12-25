"""Bundles sound-effect WAV files into a JS map (web/sfx_bundle.js) as base64.

Why: download managers (e.g. IDM) intercept HTTP requests to `.wav` files and
pop up download dialogs. Embedding SFX bytes in a <script> file and playing
them via BytesSource (in-memory blob URL) avoids network audio URLs.
"""

from __future__ import annotations

import base64
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SFX_DIR = os.path.join(ROOT, 'assets', 'audio', 'sfx')
OUT_JS = os.path.join(ROOT, 'web', 'sfx_bundle.js')


def main() -> None:
    entries = {}
    for name in sorted(os.listdir(SFX_DIR)):
        if name.endswith('.wav'):
            with open(os.path.join(SFX_DIR, name), 'rb') as fh:
                entries[name] = base64.b64encode(fh.read()).decode('ascii')
    payload = json.dumps(entries, separators=(',', ':'))
    with open(OUT_JS, 'w', encoding='ascii') as fh:
        fh.write(f'window.__lexiconSfxB64={payload};\n')
        fh.write(
            'window.__getLexiconSfxB64 = function(n) '
            '{ return window.__lexiconSfxB64[n] || null; };\n'
        )
    print(f'SFX bundle: {len(entries)} files, {os.path.getsize(OUT_JS) / 1024:.0f} KB')


if __name__ == '__main__':
    main()
