"""Two-tab test for the inactive promotion lock. Requires Chromium and Playwright."""
import shutil
import tempfile
import threading
import unittest
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from playwright.sync_api import Error, sync_playwright


class SeedWriterTest(unittest.TestCase):
    def test_tabs(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        site = Path(tmp.name)
        shutil.copyfile(Path(__file__).resolve().parents[1] / 'web/seed_writer.mjs',
                        site / 'seed_writer.mjs')
        (site / 'index.html').write_text('<link rel="icon" href="data:,">')
        server = ThreadingHTTPServer(('127.0.0.1', 0),
                                     partial(SimpleHTTPRequestHandler, directory=site))
        self.addCleanup(server.server_close)
        threading.Thread(target=server.serve_forever, daemon=True).start()
        self.addCleanup(server.shutdown)
        with sync_playwright() as pw:
            browser = pw.chromium.launch(executable_path=shutil.which('chromium'))
            print('Chromium', browser.version)
            ctx = browser.new_context()
            a, b = ctx.new_page(), ctx.new_page()
            for page in (a, b):
                page.goto(f'http://127.0.0.1:{server.server_port}/')
                page.evaluate("""async () => {
                  window.guard = (await import('./seed_writer.mjs')).withSeedWriter;
                  window.writes = 0;
                  window.attempt = () => guard(() => ++window.writes);
                }""")

            def hold():
                a.evaluate("""() => {
                  window.release = null;
                  window.pending = guard(() => new Promise(r => window.release = r));
                }""")
                a.wait_for_function('typeof window.release === "function"', timeout=3000)
                self.assertEqual(b.evaluate('attempt()'), {'status': 'busy'})

            hold()
            self.assertEqual(b.evaluate('writes'), 0)
            self.assertEqual(a.evaluate('release(false); pending'),
                             {'status': 'finished', 'result': False})
            self.assertEqual(b.evaluate('attempt()'), {'status': 'finished', 'result': 1})
            print('PASS exclusive access, no queued writer, asynchronous release and result')
            with self.assertRaisesRegex(Error, 'failed import'):
                a.evaluate("""guard(async () => {
                  throw new DOMException('failed import', 'SecurityError');
                })""")
            self.assertEqual(b.evaluate('attempt()')['result'], 2)
            hold()
            a.close()
            b.wait_for_function("""async () => (await attempt()).status === 'finished'""",
                                timeout=3000)
            self.assertEqual(b.evaluate('writes'), 3)
            print('PASS import error propagated, release after rejection and owner tab close')
            for getter in ['return undefined', "throw new DOMException('blocked','SecurityError')"]:
                b.evaluate("Object.defineProperty(navigator,'locks',{configurable:true,get(){"
                           + getter + "}}); void 0")
                self.assertEqual(b.evaluate('attempt()'), {'status': 'unavailable'})
            self.assertEqual(b.evaluate('writes'), 3)
            print('PASS missing or denied Web Locks never invokes the writer')
            browser.close()


if __name__ == '__main__':
    unittest.main()
