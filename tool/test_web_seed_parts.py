"""Focused loopback test. Run python3 -B tool/test_web_seed_parts.py with Chromium + Playwright."""
import base64
import hashlib
import json
import shutil
import tempfile
import threading
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from unittest import TestCase, main

from playwright.sync_api import Error, sync_playwright

from web_starter import digest, stage_starter, verified_seed

ROOT = Path(__file__).resolve().parents[1]


class SeedPartsTest(TestCase):
    def test_resume(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        site = Path(tmp.name)
        for name in ('vocab_seed.js', 'seed_parts.mjs'):
            shutil.copyfile(ROOT / 'web' / name, site / name)
        campaign = site / 'assets/assets/data/campaign.json'
        campaign.parent.mkdir(parents=True)
        shutil.copyfile(ROOT / 'assets/data/campaign.json', campaign)
        script = (site / 'vocab_seed.js').read_bytes()
        raw = verified_seed(script, digest(script))
        release = stage_starter(site, base64.b64encode(hashlib.sha256(script).digest()).decode())
        folder = site / 'seed-parts'
        key = release['partsManifestSha256']
        manifest = json.loads((folder / (key + '.json')).read_bytes())
        parts = manifest['pieces']
        self.assertEqual(manifest['fullSqliteSha256'], digest(raw))
        self.assertEqual(len(parts), 21)
        (site / 'index.html').write_text('<title>seed test</title>')
        seen = []
        failures = {parts[3]: 503}

        class Handler(SimpleHTTPRequestHandler):
            def log_message(self, *_):
                pass

            def do_GET(self):
                if self.path.startswith('/seed-parts/'):
                    obj = Path(self.path).stem
                    seen.append(obj)
                    if obj in failures:
                        self.send_error(failures.pop(obj))
                        return
                super().do_GET()

        server = ThreadingHTTPServer(('127.0.0.1', 0), partial(Handler, directory=site))
        threading.Thread(target=server.serve_forever, daemon=True).start()
        self.addCleanup(server.server_close)
        self.addCleanup(server.shutdown)
        with sync_playwright() as pw:
            browser = pw.chromium.launch(executable_path=shutil.which('chromium'))
            print('Chromium', browser.version)
            context = browser.new_context()
            page = context.new_page()

            def load():
                page.goto(f'http://127.0.0.1:{server.server_port}/')
                page.evaluate("""async () => {
                  const {downloadSeed} = await import('./seed_parts.mjs');
                  window.run = async r => (await downloadSeed(r)).length;
                }""")

            def run(candidate=release):
                return page.evaluate('r => run(r)', candidate)

            def variant(**fields):
                data = json.dumps({**manifest, **fields}).encode()
                (folder / (digest(data) + '.json')).write_bytes(data)
                return {**release, 'partsManifestSha256': digest(data)}

            load()
            self.assertEqual(seen, [])
            with self.assertRaisesRegex(Error, 'Seed HTTP 503'):
                run()
            self.assertEqual(seen, [key, *parts[:4]])
            seen.clear()
            load()
            path = folder / (parts[3] + '.json')
            original = path.read_bytes()
            path.write_bytes((folder / (parts[4] + '.json')).read_bytes())
            with self.assertRaisesRegex(Error, 'object digest mismatch'):
                run()
            self.assertEqual(seen, [parts[3]])
            path.write_bytes(original)
            seen.clear()
            self.assertEqual(run(), len(raw))
            self.assertEqual(seen, parts[3:])
            print('PASS no eager requests, 503, reload, mixed HTTP 200 rejected,',
                  len(seen), 'remaining pieces, raw bytes', len(raw))
            seen.clear()
            context.set_offline(True)
            self.assertEqual(run(), len(raw))
            context.set_offline(False)
            self.assertEqual(seen, [])
            page.evaluate("""async key => {
              const c = await caches.open('lexicon-seed-parts-v1');
              await c.put('/seed-parts/' + key + '.json', new Response('corrupt'));
            }""", parts[1])
            self.assertEqual(run(), len(raw))
            self.assertEqual(seen, [parts[1]])
            with self.assertRaisesRegex(Error, 'manifest mismatch'):
                run(variant(fullIntegrity='wrong-release'))
            with self.assertRaisesRegex(Error, 'gzip mismatch'):
                run(variant(pieces=[parts[1], parts[0], *parts[2:]]))
            with self.assertRaisesRegex(Error, 'SQLite mismatch'):
                run({**variant(fullSqliteSha256='0'*64), 'fullSqliteSha256': '0'*64})
            print('PASS offline assembly, one corrupt cache entry repaired,',
                  'release binding, reordered parts and wrong SQLite digest rejected')
            print('Manifest', key, 'gzip bytes', manifest['gzipBytes'],
                  'pieces', len(parts), 'size', manifest['pieceBytes'])
            print('gzip SHA256', manifest['gzipSha256'], 'SQLite SHA256', digest(raw))
            browser.close()


if __name__ == '__main__':
    main()
