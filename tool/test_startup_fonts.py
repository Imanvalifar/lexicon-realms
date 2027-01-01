"""Run python3 -B tool/test_startup_fonts.py /path/to/drift/extension/devtools/build."""
import gzip
import hashlib
import json
import shutil
import sys
import tempfile
import threading
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from playwright.sync_api import sync_playwright

from startup_recovery import stage_fonts
from test_startup_recovery import ROOT, stage_fixture


def digest(data):
    return hashlib.sha256(data).hexdigest()


def font_urls(site):
    raw = (site / 'assets/FontManifest.json').read_bytes()
    names = ['FontManifest.json', *(f['asset'] for family in json.loads(raw) for f in family['fonts'])]
    urls = {}
    for name in names:
        data = (site / 'assets' / name).read_bytes()
        key = 'assets/startup-fonts/' + digest(data) + Path(name).suffix
        assert (site / key).read_bytes() == data
        urls[key] = gzip.compress(data, 6, mtime=0)
    return urls


def test_versions(context, site, url, bodies, seen, failures):
    # Two disposable releases reuse a logical asset name with different
    # checked-in fonts. The real app and its manifest stay untouched.
    keys = {}
    for label, filename in [('a', 'Vazirmatn.ttf'), ('b', 'NotoSansArabic-Regular.ttf')]:
        folder = site / label
        (folder / 'assets').mkdir(parents=True)
        data = (ROOT / 'assets/fonts' / filename).read_bytes()
        (folder / 'assets/test.ttf').write_bytes(data)
        (folder / 'assets/FontManifest.json').write_text('[{"family":"Test","fonts":[{"asset":"test.ttf"}]}]')
        (folder / 'flutter_bootstrap.js').write_text('  for (const build of _flutter.buildConfig.builds) {')
        registry = {}
        stage_fonts(folder, registry)
        key, = [path for path in registry if path.endswith('.ttf')]
        keys[label] = key
        bodies.update(font_urls(folder))
        # Same worker implementation, with the corresponding generated allowlist.
        source = (site / 'offline.js').read_text()
        prefix, tail = source.split('const startupAssets = ', 1)
        _, end = json.JSONDecoder().raw_decode(tail)
        (site / (label + '.js')).write_text(prefix + 'const startupAssets = ' + json.dumps(registry) + tail[end:])
    assert keys['a'] != keys['b']

    def blank():
        page = context.new_page()
        page.goto(url + 'blank.html')
        page.set_default_timeout(10000)
        return page

    def install(page, label):
        script = label + '.js'
        page.evaluate('script => navigator.serviceWorker.register(script).then(() => true)', script)
        page.close()  # allow normal activation without skipWaiting or clearing site state
        page = blank()
        page.wait_for_function('file => navigator.serviceWorker.controller?.scriptURL === file',
                               arg=url + script)
        return page

    def read(key):
        return page.evaluate("""async key => {
            try {
                const body = await (await fetch(key)).arrayBuffer();
                const hash = await crypto.subtle.digest('SHA-256', body);
                return Array.from(new Uint8Array(hash), b => b.toString(16).padStart(2, '0')).join('');
            } catch (_) { return 'failed'; }
        }""", key)

    page = blank()
    seen.clear()
    first, second = keys['a'], keys['b']
    failures[first] = 'corrupt'
    assert read(first) != Path(first).stem  # seed the HTTP cache before control
    page = install(page, 'a')
    assert read(first) == 'failed' and seen == [first, first], seen
    failures.clear()
    assert read(first) == Path(first).stem and seen == [first] * 3, seen
    seen.clear()
    failures[first] = 'unavailable'
    assert read(first) == Path(first).stem and not seen
    print('PASS corrupt HTTP cache + wrong 200 rejected, one successful repair, warm hit during outage')

    page = install(page, 'b')
    failures[second] = 'unavailable'
    assert read(second) == 'failed' and seen == [second], seen
    failures.pop(second)
    assert read(second) == Path(second).stem and seen == [second, second], seen
    seen.clear()
    page = install(page, 'a')
    assert read(first) == Path(first).stem and not seen, seen
    print('PASS A -> B outage failed closed, B retry matched, rollback A matched with zero font requests')


def run(source, site, *, staged=False):
    if staged:
        shutil.copytree(source, site, dirs_exist_ok=True)
    else:
        stage_fixture(source, site)
    (site / 'blank.html').write_text('<!doctype html><title>Version test</title>')
    assert (source / 'assets/FontManifest.json').read_bytes() == (site / 'assets/FontManifest.json').read_bytes()
    bodies = font_urls(site)
    seen, failures = [], {}

    class Local(SimpleHTTPRequestHandler):
        def log_message(self, *_):
            pass

        def do_GET(self):
            key = self.path[1:]
            if key not in bodies:
                if key.endswith(('.ttf', '.otf', 'FontManifest.json')):
                    seen.append(key)
                return super().do_GET()
            seen.append(key)
            if failures.get(key) == 'unavailable':
                self.send_error(503)
                return
            data = gzip.compress(b'wrong') if failures.get(key) == 'corrupt' else bodies[key]
            self.send_response(200)
            self.send_header('Content-Type', self.guess_type(key))
            self.send_header('Content-Encoding', 'gzip')
            self.send_header('Cache-Control', 'public, max-age=0, must-revalidate')
            self.send_header('Content-Length', str(len(data)))
            self.end_headers()
            self.wfile.write(data)

    with ThreadingHTTPServer(('127.0.0.1', 0), partial(Local, directory=site)) as server, sync_playwright() as p:
        threading.Thread(target=server.serve_forever, daemon=True).start()
        url = f'http://127.0.0.1:{server.server_port}/'
        browser = p.chromium.launch(executable_path=shutil.which('chromium'), args=[
            '--use-angle=swiftshader', '--enable-unsafe-swiftshader',
            '--host-resolver-rules=MAP * ~NOTFOUND, EXCLUDE 127.0.0.1'])
        print('Chromium', browser.version)
        page = browser.new_page()
        errors = []
        page.on('pageerror', lambda e: errors.append(str(e)[:180]))
        page.on('requestfailed', lambda r: errors.append(r.url) if 'startup-fonts/' in r.url else None)
        page.add_init_script("addEventListener('flutter-first-frame', () => window.frameMs = performance.now())")
        for phase in ('cold', 'warm'):
            if phase == 'cold':
                page.goto(url)
            else:
                failures.update(dict.fromkeys(bodies, 'unavailable'))
                page.reload()
            page.wait_for_function('window.frameMs && navigator.serviceWorker.controller')
            used = page.evaluate("""() => performance.getEntriesByType('resource')
                .filter(e => e.name.includes('startup-fonts/')).map(e => new URL(e.name).pathname.slice(1))""")
            assert sorted(used) == sorted(bodies), used
            assert sorted(seen) == (sorted(bodies) if phase == 'cold' else []), seen
            assert not errors, errors
            print(phase, 'frame ms', round(page.evaluate('frameMs')), 'Flutter resources', len(used),
                  'font + manifest network requests', len(seen), 'gzip bytes', sum(len(bodies[k]) for k in seen))
            seen.clear()
        page.context.close()
        failures.clear()
        test_versions(browser.new_context(), site, url, bodies, seen, failures)
        browser.close()
        server.shutdown()


if __name__ == '__main__':
    with tempfile.TemporaryDirectory() as tmp:
        if len(sys.argv) == 3 and sys.argv[1] == "--site":
            run(Path(sys.argv[2]), Path(tmp), staged=True)
        elif len(sys.argv) == 2:
            run(Path(sys.argv[1]), Path(tmp))
        else:
            raise SystemExit("usage: test_startup_fonts.py [--site] PATH")
