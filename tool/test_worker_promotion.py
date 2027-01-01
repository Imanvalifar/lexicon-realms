"""Run python3 -B tool/test_worker_promotion.py with Chromium and Playwright.

Use --bridge for staged bootstrap callbacks or --tabs for lock handoff.
Only disposable loopback origins. No application profile or deployment required.
"""
import base64
import gzip
import shutil
import sys
import tempfile
import threading
import time
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from playwright.sync_api import sync_playwright

from build_web_release import version_startup_files
from test_web_starter import copy_release_inputs
from web_starter import digest, starter, verified_seed

ROOT = Path(__file__).resolve().parents[1]


class Local(SimpleHTTPRequestHandler):
    def log_message(self, *_):
        pass


def run(site):
    shutil.copyfile(ROOT / 'tool/worker_promotion.mjs', site / 'worker_promotion.mjs')
    script = (ROOT / 'web/vocab_seed.js').read_bytes()
    full = verified_seed(script, digest(script))
    if '--bridge' in sys.argv:
        copy_release_inputs(site)
        index = site / 'index.html'
        index.write_text(index.read_text().replace('$FLUTTER_BASE_HREF', '/'))
        boot = site / 'flutter_bootstrap.js'
        loader = 'const _flutter = {loader:{load:async () => {}},buildConfig:{builds:[]}};'
        boot.write_text(boot.read_text().replace('{{flutter_js}}', loader)
                        .replace('{{flutter_build_config}}', ''))
        version_startup_files(site)
        wrapped, = (site / 'starter').glob('*.js')
        small = gzip.decompress(base64.b64decode(wrapped.read_bytes().split(b'"')[1], validate=True))
    else:
        for name in ('drift_worker.js', 'sqlite3.wasm', 'seed_writer.mjs'):
            shutil.copyfile(ROOT / 'web' / name, site / name)
        small, _ = starter(full, ('A1', 'Animals'), 'starter:' + digest(script))
        (site / 'full').write_bytes(full)
        (site / 'index.html').write_text('<link rel=icon href=data:,><title>Isolated worker test</title>')
    (site / 'starter.sqlite').write_bytes(small)
    expected = dict(full=digest(full), starter=digest(small), version='starter:' + digest(script))
    with ThreadingHTTPServer(('127.0.0.1', 0), partial(Local, directory=site)) as server:
        threading.Thread(target=server.serve_forever, daemon=True).start()
        try:
            with sync_playwright() as p:
                browser = p.chromium.launch(executable_path=shutil.which('chromium'))
                print('Chromium', browser.version, 'full SQLite SHA-256', expected['full'])
                if '--bridge' in sys.argv:
                    test_bridge(browser, server.server_port, expected)
                    browser.close()
                    return
                if '--tabs' in sys.argv:
                    test_tabs(browser, server.server_port, expected)
                    browser.close()
                    return
                page = browser.new_page()
                page.on('console', lambda msg: print(msg.text[:220], flush=True))
                page.on('pageerror', lambda e: print(str(e)[:200]))
                page.goto(f'http://127.0.0.1:{server.server_port}/')
                page.evaluate("""async hashes => {
                    const m = await import('./worker_promotion.mjs');
                    await m.test(hashes);
                }""", expected)
                browser.close()
        finally:
            server.shutdown()


def test_bridge(browser, port, expected):
    page = browser.new_page()
    seen = []
    page.on('console', lambda msg: print(msg.text) if msg.text.startswith('PASS') else None)

    def corrupt_once(route):
        seen.append(route.request.url)
        if len(seen) == 4:
            route.fulfill(status=200, body=b'"wrong version"')
        else:
            route.continue_()

    page.route('**/seed-parts/*.json', corrupt_once)
    page.goto(f'http://127.0.0.1:{port}/')
    if seen:
        raise AssertionError('startup fetched seed parts')
    page.evaluate("""async hashes => {
        const m = await import('./worker_promotion.mjs');
        await m.testBridge(hashes);
    }""", expected)
    # Manifest and 21 parts. Only the rejected third part should be repeated.
    if len(seen) != 23 or len(set(seen)) != 22 or seen[3] != seen[4]:
        raise AssertionError(seen)
    print('PASS staged entry, no eager parts, 22 unique objects, only corrupt HTTP 200 refetched')


def test_tabs(browser, port, expected):
    ctx = browser.new_context()
    owner, rival = ctx.new_page(), ctx.new_page()
    opened = []
    rival.on('worker', lambda worker: opened.append(worker.url))
    rival.on('console', lambda msg: print(msg.text, flush=True) if msg.text.startswith('QA lockedImport') else None)
    for page in (owner, rival):
        page.goto(f'http://127.0.0.1:{port}/')
        page.evaluate("""async hashes => {
          const m = await import('./worker_promotion.mjs');
          window.tryImport = first => m.lockedImport(hashes, first);
        }""", expected)
    owner.evaluate("""() => {
        window.holding = tryImport(true).catch(e => window.failure = String(e));
    }""")
    owner.wait_for_function('window.midImport || window.failure', timeout=30000)
    if owner.evaluate('window.failure'):
        raise RuntimeError(owner.evaluate('window.failure'))
    if rival.evaluate('tryImport(false)') != {'status': 'busy'} or opened:
        raise AssertionError('contender entered while transaction was open')
    print('PASS owner transaction holds 4602 uncommitted words, contender busy, zero rival workers')
    owner.close()
    # Playwright's wait_for_function tests predicate truthiness before awaiting
    # a Promise. Await each import outcome directly; only poll when lock is busy.
    deadline = time.monotonic() + 45
    while True:
        result = rival.evaluate('tryImport(false)')
        if result == {'status': 'finished', 'result': 'promoted'}:
            break
        if result != {'status': 'busy'}:
            raise AssertionError(f'Unexpected successor result: {result}')
        if time.monotonic() >= deadline:
            raise AssertionError('Successor did not acquire the writer lock within 45 seconds')
        time.sleep(0.1)
    print('PASS owner tab closed, successor reopened original starter and user snapshot, committed once')
    rival.reload()
    result = rival.evaluate("""async hashes => {
        const m = await import('./worker_promotion.mjs');
        return m.lockedImport(hashes, false, true);
    }""", expected)
    if result != {'status': 'finished', 'result': 'unchanged'}:
        raise AssertionError(result)
    print('PASS reload refused second promotion, all 12 dictionary tables and five user tables, '
          'sequences, custom metadata, integrity and FK checks passed')


if __name__ == '__main__':
    with tempfile.TemporaryDirectory() as temp:
        run(Path(temp))
