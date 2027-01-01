"""Loopback Chromium test of an opt-in staged site or a local compiled Flutter fixture.

python3 -B tool/test_startup_recovery.py --site web_release
python3 -B tool/test_startup_recovery.py --fixture /path/to/drift/extension/devtools/build
"""
import argparse
import gzip
import hashlib
import json
import shutil
import tempfile
import threading
import time
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from playwright.sync_api import sync_playwright

from build_web_release import version_startup_files
from test_web_starter import copy_release_inputs

ROOT = Path(__file__).resolve().parents[1]
DROP = 97900


def stage_fixture(source, site):
    # The loader, build config, compiled main, renderer and fonts stay together.
    copy_release_inputs(site)
    for name in ('main.dart.js', 'canvaskit', 'assets'):
        path = source / name
        if path.is_dir():
            shutil.copytree(path, site / name, dirs_exist_ok=True)
        else:
            shutil.copyfile(path, site / name)
    shutil.copyfile(ROOT / 'web/offline.js', site / 'offline.js')
    index = site / 'index.html'
    index.write_text(index.read_text().replace('$FLUTTER_BASE_HREF', '/'))
    boot = site / 'flutter_bootstrap.js'
    loader, sep, _ = (source / 'flutter_bootstrap.js').read_text().partition('_flutter.loader.load({')
    assert sep and '_flutter.buildConfig =' in loader
    boot.write_text(boot.read_text().replace('{{flutter_js}}', loader).replace('{{flutter_build_config}}', ''))
    version_startup_files(site, startup_recovery=True)


def run(site, stalls=False):
    worker = (site / 'offline.js').read_text()
    manifest = json.JSONDecoder().raw_decode(worker.split('const startupAssets = ', 1)[1])[0]
    manifest = {key: spec for key, spec in manifest.items() if 'pieces' in spec}
    main, = [k for k in manifest if k.startswith('main.dart.js?')]
    chromium, = [k for k in manifest if '/chromium/' in k]
    universal, = set(manifest) - {main, chromium}
    bodies = {}
    for key, spec in manifest.items():
        raw = (site / key.split('?')[0]).read_bytes()
        bodies[key] = gzip.compress(raw, compresslevel=6, mtime=0)
        assert len(bodies[key]) > DROP
        print(key, len(raw), hashlib.sha256(raw).hexdigest(), len(bodies[key]), len(spec['pieces']))
    seen, broken, corrupt = [], set(), set()
    other_release = 'main.dart.js?v=another-release'
    disconnected = False
    testing_idle = False
    resume = threading.Event()
    timing = {}

    class Local(SimpleHTTPRequestHandler):
        def log_message(self, *_):
            pass

        def do_GET(self):
            key = self.path[1:]
            if key == other_release or self.headers.get('Range'):
                self.send_error(404)
                return
            if disconnected:
                self.close_connection = True
                return
            if key not in bodies and not key.startswith('startup-parts/'):
                return super().do_GET()
            seen.append(key)
            if testing_idle and key.startswith('startup-parts/'):
                timing.setdefault('recovery', time.monotonic())
            if key not in bodies and key not in corrupt:
                return super().do_GET()
            data = bodies.get(key, b'wrong release')
            if key in bodies and key in corrupt:
                data = gzip.compress(b'wrong release')
            self.send_response(200)
            self.send_header('Cache-Control', 'no-store')
            self.send_header('Content-Type', 'application/wasm' if key.endswith('.wasm') else 'text/javascript')
            if key in bodies:
                self.send_header('Content-Encoding', 'gzip')
            self.send_header('Content-Length', str(len(data)))
            self.end_headers()
            if testing_idle and key == main:
                self.wfile.write(data[:DROP])
                timing['stalled'] = time.monotonic()
                resume.wait(60)
            elif testing_idle and key == chromium:
                # Pace one compressed transfer at 512 kbit/s, longer than
                # the idle window. Do not charge the concurrent retry to it.
                start = time.monotonic()
                for pos in range(0, len(data), 8192):
                    end = min(pos + 8192, len(data))
                    time.sleep(max(0, start + end / 64000 - time.monotonic()))
                    self.wfile.write(data[pos:end])
                timing['progress'] = time.monotonic() - start
            else:
                self.wfile.write(data[:DROP] if key in broken else data)
            self.close_connection = True

    with ThreadingHTTPServer(('127.0.0.1', 0), partial(Local, directory=site)) as server, sync_playwright() as p:
        threading.Thread(target=server.serve_forever, daemon=True).start()
        url = f'http://127.0.0.1:{server.server_port}/'
        browser = p.chromium.launch(executable_path=shutil.which('chromium'), args=[
            '--use-angle=swiftshader', '--enable-unsafe-swiftshader',
            '--host-resolver-rules=MAP * ~NOTFOUND, EXCLUDE 127.0.0.1'])
        print('Chromium', browser.version)

        errors = []

        def page_for_test():
            page = browser.new_page()
            page.add_init_script("addEventListener('flutter-first-frame', () => window.rendered = true)")
            page.on('pageerror', lambda e: errors.append(str(e)[:150]))
            page.set_default_timeout(20000)
            return page

        def frame(timeout=20000):
            page.wait_for_function('window.rendered === true', timeout=timeout)
            page.wait_for_function('!!navigator.serviceWorker.controller')
            assert not errors, errors

        def parts(key):
            return ['startup-parts/' + digest + '.bin' for digest in manifest[key]['pieces']]

        def retry():
            with page.expect_navigation(wait_until='domcontentloaded'):
                page.locator('#boot-retry').click()

        page = page_for_test()
        page.goto(url)
        frame()
        assert sorted(seen) == sorted([main, chromium]), seen
        seen.clear()
        page.reload()
        frame()
        assert sorted(seen) == sorted([main, chromium]), seen
        print('PASS first and controlled Flutter frames, one gzip main and WASM each, zero recovery requests')
        if stalls:
            seen.clear()
            testing_idle = True
            try:
                page.reload(wait_until='domcontentloaded')
                frame(55000)
                delay = timing['recovery'] - timing['stalled']
                assert 14 <= delay < 22 and timing['progress'] > 25, timing
                assert sorted(seen) == sorted([main, chromium, *parts(main)]), seen
                print(f'PASS stalled JS cut over after {delay:.2f}s of inactivity, '
                      f'512 kbit/s WASM completed in {timing["progress"]:.2f}s '
                      'without recovery requests, real Flutter frame')
            finally:
                testing_idle = False
                resume.set()
        page.context.close()

        # A real missing Content-Length tail, including an initial visit with no worker.
        seen.clear()
        broken.add(main)
        page = page_for_test()
        page.goto(url)
        page.locator('#boot-retry').wait_for(state='visible')
        assert not page.evaluate('!!navigator.serviceWorker.controller')
        assert seen.count(main) == 1 and not any(k.startswith('startup-parts/') for k in seen), seen
        seen.clear()
        broken.add(chromium)
        retry()
        frame()
        assert sorted(seen) == sorted([main, chromium, *parts(main), *parts(chromium)]), seen
        print('PASS cold failure, explicit retry acquired worker, both gzip bodies cut at', DROP,
              'bytes, exact parts and real Flutter first frame')

        # A wrong HTTP 200 must fail closed and leave verified pieces reusable.
        seen.clear()
        broken.add(universal)
        keys = parts(universal)
        corrupt.add(keys[2])
        compile_wasm = """async key => {
            try { await WebAssembly.compileStreaming(fetch(key)); return true; }
            catch (_) { return false; }
        }"""
        assert not page.evaluate(compile_wasm, universal)
        assert seen == [universal, *keys[:3]], seen
        corrupt.clear()
        seen.clear()
        page.reload()
        frame()
        assert page.evaluate(compile_wasm, universal)
        assert sorted(seen) == sorted([main, chromium, universal, *keys[2:]]), seen
        print('PASS wrong HTTP 200 stopped, reload reused verified pieces, universal WASM compiled')

        seen.clear()
        page.evaluate("""async key => {
            const cache = await caches.open('lexicon-startup-parts-v1');
            await cache.put(key, new Response('corrupt'));
        }""", keys[0])
        assert page.evaluate(compile_wasm, universal)
        assert seen == [universal, keys[0]], seen
        print('PASS exact cache repair, one damaged part refetched')

        def verified(key):
            result = page.evaluate("""async key => {
                const response = await fetch(key);
                const digest = await crypto.subtle.digest('SHA-256', await response.arrayBuffer());
                return 'sha256-' + btoa(String.fromCharCode(...new Uint8Array(digest)));
            }""", key)
            return result == manifest[key]['integrity']

        seen.clear()
        broken.clear()
        corrupt.add(main)
        assert verified(main) and seen == [main], seen
        assert page.evaluate('async key => (await fetch(key)).status', other_release) == 404
        assert page.evaluate("""async key =>
            (await fetch(key, {headers: {Range: 'bytes=0-9'}})).status""", main) == 404
        print('PASS complete but stale gzip 200 rejected, other version and Range excluded')
        disconnected = True
        assert all(verified(key) for key in manifest)
        print('PASS all three recovered hashes with the server closing before headers')
        browser.close()
        server.shutdown()


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--stalls', action='store_true',
                        help='Hold a partial JS body open while pacing WASM at 512 kbit/s')
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument('--fixture', type=Path)
    group.add_argument('--site', type=Path)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        if args.fixture:
            stage_fixture(args.fixture, Path(tmp))
        run(args.site or Path(tmp), args.stalls)
