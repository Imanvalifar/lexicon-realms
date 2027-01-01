"""Run python3 -B tool/test_worker_promotion.py with Chromium and Playwright.

Use --bridge for staged bootstrap callbacks or --tabs for lock handoff.
Use --entry alone for a fresh Flutter QA target after restoring pinned dependencies.
Only disposable loopback origins. No application profile or deployment required.
"""
import base64
import gzip
import shutil
import subprocess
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
    if '--entry' in sys.argv:
        if sys.argv[1:] != ['--entry']:
            raise SystemExit('Run --entry separately')
        run_entry(site)
        return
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


def run_entry(site):
    # Build directly into a new disposable directory. Never stage a QA
    # entrypoint in build/web or web_release, or reuse a compiled fixture.
    subprocess.run([
        'flutter', 'build', 'web', '--release', '--no-pub', '--no-web-resources-cdn',
        '--target=tool/web_starter_qa.dart', '--dart-define=LEXICON_STARTER_QA=true',
        f'--output={site}',
    ], cwd=ROOT, check=True)
    version_startup_files(site)
    with ThreadingHTTPServer(('127.0.0.1', 0), partial(Local, directory=site)) as server:
        threading.Thread(target=server.serve_forever, daemon=True).start()
        try:
            with sync_playwright() as p:
                browser = p.chromium.launch(executable_path=shutil.which('chromium'))
                page = browser.new_page(service_workers='block')
                test_entry(page, server.server_port)
                browser.close()
        finally:
            server.shutdown()


def wait_for_part(page, paused):
    deadline = time.monotonic() + 15
    while not paused and time.monotonic() < deadline:
        page.wait_for_timeout(25)
    if not paused:
        raise AssertionError('No initial full dictionary part was paused')


def test_entry(page, port):
    origin = f'http://127.0.0.1:{port}/'
    starts, parts, paused, unexpected = [], [], [], []

    def intercept(route):
        url = route.request.url
        if not url.startswith(origin) or url.startswith(origin + 'vocab_seed.js'):
            unexpected.append(url)
            route.abort()
            return
        if url.startswith(origin + 'starter/'):
            starts.append(url)
        if url.startswith(origin + 'seed-parts/'):
            parts.append(url)
            if len(parts) == 2:  # Manifest delivered, first actual piece pending.
                paused.append(route)
                return
        route.continue_()

    page.context.route('**/*', intercept)
    page.add_init_script(path=ROOT / 'tool/web_starter_qa.js')
    page.on('pageerror', lambda error: print(str(error)[:300], flush=True))
    page.goto(origin)
    button = page.get_by_role('button').first
    button.wait_for(timeout=45000)
    wait_for_part(page, paused)
    if len(starts) != 1 or unexpected:
        raise AssertionError((starts, parts, unexpected))
    button.click(timeout=10000)
    page.wait_for_function("performance.getEntriesByName('qa-answer-saved').length === 1",
                           timeout=10000)
    print('PASS Flutter first answer persisted while first full dictionary part held')
    paused.pop().continue_()
    page.wait_for_function("performance.getEntriesByName('qa-promoted').length === 1",
                           timeout=90000)
    if unexpected or len(starts) != 1 or len(parts) != 22 or len(set(parts)) != 22:
        raise AssertionError((starts, parts, unexpected))
    print('PASS one promotion, same queue, answer, session and mastery, refreshed curriculum')


def test_bridge(browser, port, expected):
    # Independent disposable origins with saved data but no preferences.
    for storage in ('indexedDB', 'opfs', 'denied'):
        saved = browser.new_page()
        saved.add_init_script(path=ROOT / 'tool/web_starter_qa.js')
        saved.goto(f'http://127.0.0.1:{port}/')
        saved.evaluate("""async storage => {
            if (storage === 'indexedDB') {
                await new Promise((resolve, reject) => {
                    const request = indexedDB.open('saved-player');
                    request.onsuccess = () => { request.result.close(); resolve(); };
                    request.onerror = () => reject(request.error);
                });
            } else if (storage === 'opfs') {
                const root = await navigator.storage.getDirectory();
                await root.getFileHandle('saved-player', {create:true});
            } else {
                Object.defineProperty(window, 'caches', {
                    get() { throw new DOMException('Denied', 'SecurityError'); }
                });
            }
            if (await window.probeStarterQA()) throw new Error('unsafe probe for ' + storage);
            const guest = {newGuest:true, hasProfile:false, hasDatabase:false, isReview:false,
                           level:'A1', stageId:'wildpaw_isle_1'};
            const opened = await window.openStarterQA(guest, () => {
                throw new Error('opened for ' + storage);
            });
            if (opened || localStorage.length) throw new Error(storage);
        }""", storage)
        saved.close()
    print('PASS existing IndexedDB, OPFS and denied cache storage refused')

    page = browser.new_page()
    seen, paused, starts = [], [], []
    page.on('console', lambda msg: print(msg.text) if msg.text.startswith('PASS') else None)

    def corrupt_once(route):
        seen.append(route.request.url)
        if len(seen) == 2:
            paused.append(route)
        elif len(seen) == 4:
            route.fulfill(status=200, body=b'"wrong version"')
        else:
            route.continue_()

    def bad_starter_once(route):
        starts.append(route.request.url)
        if len(starts) == 1:
            route.fulfill(status=200, body=b'window.__lexiconStarterB64="wrong";')
        else:
            route.continue_()

    page.add_init_script(path=ROOT / 'tool/web_starter_qa.js')
    page.route('**/starter/*.js', bad_starter_once)
    page.route('**/seed-parts/*.json', corrupt_once)
    page.goto(f'http://127.0.0.1:{port}/')
    page.evaluate("""async () => {
        const {withSeedWriter} = await import('./seed_writer.mjs');
        const busy = await withSeedWriter(() => window.probeStarterQA());
        if (busy.status !== 'finished' || busy.result !== false) throw new Error('busy preflight');
        if (!await window.probeStarterQA()) throw new Error('fresh origin rejected');
        if (localStorage.length || sessionStorage.length || (await caches.keys()).length ||
            (await indexedDB.databases()).length) throw new Error('preflight wrote storage');
    }""")
    print('PASS read-only preflight refused busy writer, accepted clean origin')
    if seen or starts:
        raise AssertionError('startup fetched starter or seed parts')
    page.evaluate("""hashes => {
        window.bridge = import('./worker_promotion.mjs').then(m => m.testBridge(hashes));
    }""", expected)
    wait_for_part(page, paused)
    page.evaluate('window.recordDuringTransfer()')
    paused.pop().continue_()
    page.evaluate('window.bridge')
    if len(starts) != 2 or starts[0] != starts[1]:
        raise AssertionError(starts)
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
