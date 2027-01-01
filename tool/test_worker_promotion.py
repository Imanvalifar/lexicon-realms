"""Run python3 -B tool/test_worker_promotion.py with Chromium and Playwright.

Use --bridge for staged bootstrap callbacks or --tabs for lock handoff.
Use --entry for the isolated starter or --guest for the normal lib/main.dart entry
with loopback-only database deferral and opt-in first play. Both require restored pinned dependencies.
Use --artifact-pair after package-dev to exercise both recovered sites.
Only disposable loopback origins. No application profile or deployment required.
"""
import base64
import gzip
import hashlib
import json
import shutil
import subprocess
import sys
import tempfile
import threading
import time
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import quote
from playwright.sync_api import sync_playwright

from build_web_release import guest_bootstrap, version_startup_files
from test_web_starter import copy_release_inputs
from web_artifact import DEV_ROOT, ROLLBACK, TRIAL, sha
from web_starter import digest, starter, verified_seed

ROOT = Path(__file__).resolve().parents[1]


class Local(SimpleHTTPRequestHandler):
    def log_message(self, *_):
        pass


def stage_variants(site, port, *, isolated=False):
    # Serve complete, correctly versioned bootstrap variants on one real
    # origin. Never inject eligibility or installation code into the page.
    active = guest_bootstrap(loopback_port=port)
    if isolated:
        fixture = (ROOT / 'tool/web_starter_qa.js').read_text(encoding='utf8')
        active = active.replace('/* isolated entry */', fixture)
    version_startup_files(site, guest_script=active)
    bootstrap = site / 'flutter_bootstrap.js'
    index = site / 'index.html'
    source, html = bootstrap.read_text(encoding='utf8'), index.read_text(encoding='utf8')
    variants = {'active': active, 'off': '', 'dev': guest_bootstrap(),
                'client': guest_bootstrap(loopback_port=port),
                'preview': guest_bootstrap(loopback_port=port, preview_only=True)}

    def version(data):
        return quote(base64.b64encode(hashlib.sha256(data).digest()), safe='')

    initial = version(bootstrap.read_bytes())
    if source.count(active) != 1 or html.count(initial) != 1:
        raise AssertionError('Missing versioned guest bootstrap')

    def select(mode):
        bootstrap.write_text(source.replace(active, variants[mode]), encoding='utf8')
        index.write_text(html.replace(initial, version(bootstrap.read_bytes())), encoding='utf8')

    return select


def run(site):
    with ThreadingHTTPServer(('127.0.0.1', 0), partial(Local, directory=site)) as server:
        run_site(site, server)


def run_site(site, server):
    if any(flag in sys.argv for flag in ('--entry', '--guest', '--artifact-pair')):
        if len(sys.argv) != 2:
            raise SystemExit('Run each compiled entry separately')
        run_entry(site, server, guest='--entry' not in sys.argv)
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
        select = stage_variants(site, server.server_port, isolated=True)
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
    threading.Thread(target=server.serve_forever, daemon=True).start()
    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(executable_path=shutil.which('chromium'))
            print('Chromium', browser.version, 'full SQLite SHA-256', expected['full'])
            if '--bridge' in sys.argv:
                test_policy(browser, server.server_port, select)
                test_bridge(browser, server.server_port, expected, select)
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


def run_entry(site, server, *, guest):
    # Build directly into a new disposable directory. Never stage a QA
    # entrypoint in build/web or web_release, or reuse a compiled fixture.
    target = 'lib/main.dart' if guest else 'tool/web_starter_qa.dart'
    flag = 'LEXICON_DEFER_GUEST_QA' if guest else 'LEXICON_STARTER_QA'
    subprocess.run([
        'flutter', 'build', 'web', '--release', '--no-pub', '--no-web-resources-cdn',
        f'--target={target}', f'--dart-define={flag}=true',
        f'--output={site}',
    ], cwd=ROOT, check=True)
    select = stage_variants(site, server.server_port, isolated=not guest)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(executable_path=shutil.which('chromium'))
            if '--artifact-pair' in sys.argv:
                # Keep the real browser origin and storage across switches.
                # Serve the unmodified, extracted packages, never fake Dev DNS.
                checked = DEV_ROOT / 'checked'
                sites = {'qa': site, TRIAL: checked / TRIAL, ROLLBACK: checked / ROLLBACK}

                def serve(mode):
                    server.RequestHandlerClass = partial(Local, directory=sites[mode])

                if sha(site / 'vocab_seed.js') != sha(sites[ROLLBACK] / 'vocab_seed.js'):
                    raise AssertionError('QA and rollback dictionaries differ')
                serve(TRIAL)
                test_guest(browser, server.server_port, 'wrong-origin', serve)
                serve('qa')
                test_guest(browser, server.server_port, 'artifact-rollback', serve)
            elif guest:
                for action in ('guest', 'exam', 'missing-probe', 'decline', 'play', 'restart', 'rollback'):
                    select({'guest': 'preview', 'missing-probe': 'off'}.get(action, 'active'))
                    test_guest(browser, server.server_port, action, select)
            else:
                page = browser.new_page(service_workers='block')
                test_entry(page, server.server_port)
            browser.close()
    finally:
        server.shutdown()


def test_guest(browser, port, action, select):
    origin = f'http://127.0.0.1:{port}/'
    page = browser.new_page(service_workers='block', viewport={'width': 1440, 'height': 1080})
    labels = json.loads((ROOT / 'lib/l10n/app_fa.arb').read_text(encoding='utf8'))
    seeds, unexpected = [], []
    activate = action in ('play', 'restart', 'rollback', 'artifact-rollback')
    starts, parts, paused = [], [], []

    def intercept(route):
        url = route.request.url
        if activate and url.startswith(origin + 'starter/'):
            starts.append(url)
            route.continue_()
            return
        if activate and url.startswith(origin + 'seed-parts/'):
            parts.append(url)
            if len(parts) == 2:
                paused.append(route)
                return
            route.continue_()
            return
        if not url.startswith(origin) or url.startswith((origin + 'starter/', origin + 'seed-parts/')):
            unexpected.append(url)
            route.abort()
            return
        if url.startswith(origin + 'vocab_seed.js'):
            seeds.append(url)
        route.continue_()

    def button(key):
        return page.get_by_role('button', name=labels[key].split('{')[0].strip())

    def opening_count():
        return page.evaluate("performance.getEntriesByName('lexicon-database-opening').length")

    def ready_once(*, candidate=False):
        page.wait_for_function("performance.getEntriesByName('lexicon-database-ready').length === 1",
                               timeout=45000)
        marks = page.evaluate("performance.getEntriesByName('lexicon-guest-starter-candidate').length")
        if marks != int(candidate):
            statuses = page.evaluate("""() => performance.getEntriesByType('mark')
                .filter(entry => entry.name.startsWith('lexicon-guest-status-'))
                .map(entry => [entry.name, Math.round(entry.startTime)])""")
            raise AssertionError(('unexpected starter candidate count', marks, candidate, statuses))
        if opening_count() != 1 or len(seeds) != 1 or unexpected:
            raise AssertionError((opening_count(), seeds, unexpected))

    def play_first_stage():
        def status(code, timeout=45000):
            page.wait_for_function(
                "code => performance.getEntriesByName('lexicon-guest-status-' + code).length === 1",
                arg=code, timeout=timeout)

        def ready():
            page.wait_for_function("performance.getEntriesByName('lexicon-database-ready').length === 1",
                                   timeout=90000)
            if opening_count() != 1 or seeds or unexpected or len(starts) != 1:
                raise AssertionError((opening_count(), seeds, unexpected, starts))

        profile = "localStorage.getItem('flutter.player_profile_v1')"
        try:
            button('continueAdventure').wait_for(timeout=15000)
            saved = page.evaluate(profile)
            if not saved or starts or parts or seeds or opening_count():
                raise AssertionError('starter must wait for the first-stage choice')
            button('continueAdventure').click()
            status('starter-open')
            wait_for_part(page, paused)
            button('guideDoneOrSkip').click()
            status('game-playing')
            page.keyboard.press('1')
            status('answer-saved', 10000)
            if opening_count() != 1 or seeds or unexpected or len(starts) != 1 or len(parts) != 2:
                raise AssertionError((opening_count(), seeds, unexpected, starts, parts))
            print('PASS normal guest Orchard Rush answer persisted while first full part held', flush=True)
            paused.pop().abort()
            status('waiting-for-retry')
            if page.evaluate('lexiconStartup.maySeed()'):
                raise AssertionError('missing pending recovery fence')
            if action in ('restart', 'rollback', 'artifact-rollback'):
                if action == 'artifact-rollback':
                    select(ROLLBACK)
                elif action == 'rollback':
                    select('off')
                page.reload()
                if action != 'restart' and page.evaluate("'guest' in lexiconStartup"):
                    raise AssertionError('rollback still exposes the installer')
            else:
                page.locator('#boot-recovery button').click()
            ready()
            if action == 'artifact-rollback':
                # Only the QA observer can read the reopened answer. First
                # require the actual installer-off build to finish recovery.
                if not page.evaluate('''!lexiconStartup.guest && lexiconStartup.maySeed() &&
                    performance.getEntriesByName('lexicon-build-dev-guest-rollback').length === 1'''):
                    raise AssertionError('packaged rollback did not finish on its own')
                if len(parts) != 23 or page.evaluate(profile) != saved:
                    raise AssertionError('packaged rollback changed profile or failed to finish')
                select('qa')
                page.reload()
                ready()
                if page.evaluate("performance.getEntriesByName('lexicon-guest-status-resuming').length"):
                    raise AssertionError('QA had to resume after the packaged rollback')
            else:
                status('promoted')
            if action == 'play':
                status('game-preserved')
                status('full-curriculum')
                page.reload()
                ready()
            status('reopened-progress')
            if not page.evaluate('lexiconStartup.maySeed()'):
                raise AssertionError('completed recovery retained a pending fence')
            if len(parts) != 23 or len(set(parts)) != 22 or parts[1] != parts[2]:
                raise AssertionError(('expected only the interrupted piece to repeat', parts))
            if page.evaluate(profile) != saved:
                raise AssertionError('promotion or reload changed the saved guest')
            print('PASS normal guest', action, 'promoted once, one database, profile and progress retained')
        except Exception:
            print('Guest phases', page.evaluate("""() => performance.getEntriesByType('mark')
                .filter(entry => entry.name.startsWith('lexicon-guest-'))
                .map(entry => [entry.name, Math.round(entry.startTime)])"""), flush=True)
            raise

    page.context.route('**/*', intercept)
    page.on('pageerror', lambda error: print(str(error)[:300], flush=True))
    page.goto(origin)
    if page.evaluate("'openStarterQA' in window || 'probeStarterQA' in window"):
        raise AssertionError('normal application contains isolated test controls')
    if action == 'wrong-origin':
        ready_once()
        if not page.evaluate('''!('guest' in lexiconStartup) &&
                performance.getEntriesByName('lexicon-build-dev-guest-trial').length === 1'''):
            raise AssertionError('wrong trial build or installer exposed on loopback')
        print('PASS archived Dev trial on loopback refused installation and initialized full data once')
        page.close()
        return
    if action == 'missing-probe':
        ready_once()
        print('PASS missing QA probe fell back to one full open without waiting for input')
        page.close()
        return
    placeholder = page.locator('flt-semantics-placeholder')
    placeholder.or_(button('onboardingContinue')).first.wait_for(state='attached', timeout=45000)
    if placeholder.count():
        placeholder.evaluate('(node) => node.click()')
    button('onboardingContinue').click()
    button('onboardingWorldAdultTitle').click()
    button('onboardingContinue').click()
    button('onboardingNameIdea').click()
    button('onboardingContinueAs').click()
    button('onboardingPlacementSkip').wait_for()
    if opening_count() or seeds:
        raise AssertionError('database opened before the placement choice')
    if action == 'exam':
        button('onboardingPlacementStart').click()
        ready_once()
        print('PASS placement exam released the full database exactly once')
    else:
        button('onboardingPlacementSkip').click()
        button('onboardingAccountSkip').wait_for()
        if opening_count() or seeds:
            raise AssertionError('placement skip alone opened the database')
        if not page.evaluate("performance.getEntriesByName('lexicon-guest-status-campaign-start').length === 1"):
            raise AssertionError('QA campaign prefetch did not start before guest consent')
        button('onboardingAccountSkip').click()
        if activate:
            play_first_stage()
            page.close()
            return
        if action == 'decline':
            button('home').click()
        ready_once(candidate=True)
        profile = "localStorage.getItem('flutter.player_profile_v1')"
        saved = page.evaluate(profile)
        if not saved:
            raise AssertionError('no locally saved guest profile')
        page.reload()
        ready_once()
        if page.evaluate(profile) != saved:
            raise AssertionError('guest profile changed on reload')
        print('PASS actual guest consent released one full open, reload kept profile without reseeding')
    page.close()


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


def test_policy(browser, port, select):
    root = f'http://127.0.0.1:{port}/'
    for mode, suffix in [('off', ''), ('dev', ''), ('active', '?guest=true'), ('active', '#play')]:
        select(mode)
        page = browser.new_page()
        page.goto(root + suffix)
        page.evaluate("""() => {
            window.lexiconGuestPlayQA = true;
            if ('guest' in lexiconStartup || 'openStarterQA' in window ||
                'probeStarterQA' in window || typeof lexiconStartup.openFull !== 'function') {
                throw new Error('installer exposed outside the configured root');
            }
        }""")
        page.close()
    select('active')
    page = browser.new_page()
    page.goto(root)
    page.evaluate("""async () => {
        const frame = document.createElement('iframe');
        const loaded = new Promise(resolve => { frame.onload = resolve; });
        frame.src = location.href;
        document.body.append(frame);
        await loaded;
        if ('guest' in frame.contentWindow.lexiconStartup) throw new Error('embedded install');
    }""")
    page.close()
    print('PASS disabled and Dev releases reject loopback, query, fragment and frame refused')


def test_bridge(browser, port, expected, select):
    # Independent disposable origins with saved data but no preferences.
    for storage in ('indexedDB', 'opfs', 'denied'):
        saved = browser.new_page()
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
            if (await lexiconStartup.guest.probe()) throw new Error('unsafe probe for ' + storage);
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

    page.route('**/starter/*.js', bad_starter_once)
    page.route('**/seed-parts/*.json', corrupt_once)
    page.goto(f'http://127.0.0.1:{port}/')
    page.evaluate("""async () => {
        const {withSeedWriter} = await import('./seed_writer.mjs');
        const busy = await withSeedWriter(() => lexiconStartup.guest.probe());
        if (busy.status !== 'finished' || busy.result !== false) throw new Error('busy preflight');
        if (!await lexiconStartup.guest.probe()) throw new Error('fresh origin rejected');
        const shared = window.SharedWorker;
        try {
            window.SharedWorker = undefined;
            if (await lexiconStartup.guest.probe()) throw new Error('unsupported browser accepted');
        } finally {
            window.SharedWorker = shared;
        }
        if (localStorage.length || sessionStorage.length || (await caches.keys()).length ||
            (await indexedDB.databases()).length) throw new Error('preflight wrote storage');
    }""")
    print('PASS read-only preflight refused busy writer, accepted clean origin')
    select('client')
    preview_page = browser.new_page()
    preview_page.goto(f'http://127.0.0.1:{port}/')
    preview_page.evaluate(r"""async () => {
        const key = 'flutter.player_profile_v1';
        const stage = {level:'A1', stageId:'wildpaw_isle_1', isReview:false};
        const profile = JSON.stringify({level:1, totalXp:0, stageRecords:{}});
        const hash = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(profile));
        const profileHash = Array.from(new Uint8Array(hash), b => b.toString(16).padStart(2,'0')).join('');
        const saved = JSON.stringify(profile);
        const preview = stage =>
            lexiconStartup.guest.preview(profileHash, stage, Date.now() + 2000);
        for (const [change, expected] of [[{isReview:true}, false], [{level:'A2'}, false],
                [{stageId:'wildpaw_isle_2'}, false], [{}, true]]) {
            if (!await lexiconStartup.guest.probe()) throw new Error('missing clean preflight');
            localStorage.setItem(key, saved);
            if (await preview({...stage, ...change}) !== expected ||
                await preview(stage)) throw new Error('unexpected selection or replay');
            if (await lexiconStartup.guest.probe() || await preview(stage) ||
                localStorage.getItem(key) !== saved) throw new Error('returning profile');
            localStorage.removeItem(key);
        }
        if (!await lexiconStartup.guest.probe()) throw new Error('missing preflight');
        localStorage.setItem(key, JSON.stringify('changed'));
        if (await preview(stage)) throw new Error('replaced profile accepted');
        localStorage.removeItem(key);
        const keys = caches.keys.bind(caches);
        for (const expires of [false, true]) {
            if (!await lexiconStartup.guest.probe()) throw new Error('missing clean preflight');
            localStorage.setItem(key, saved);
            const count = () => performance.getEntriesByName(
                'lexicon-guest-status-manifest-accepted').length;
            const before = count();
            let release;
            caches.keys = () => new Promise(resolve => { release = resolve; });
            let now = Date.now();
            const realNow = Date.now;
            Date.now = () => now;
            try {
                const pending = lexiconStartup.guest.preview(profileHash, stage, now + 2000);
                // Wait for the storage request to be held before advancing the clock.
                await new Promise((resolve, reject) => {
                    const deadline = performance.now() + 2000;
                    function check() {
                        if (release) resolve();
                        else if (performance.now() >= deadline) reject(new Error('cache check did not start'));
                        else setTimeout(check, 0);
                    }
                    check();
                });
                if (count() !== before) throw new Error('accepted before the storage check');
                if (expires) now += 2000;
                release(await keys());
                if (await pending !== !expires || count() !== before + Number(!expires)) {
                    throw new Error('incorrect decision for slow storage');
                }
                if (await preview(stage)) throw new Error('reused slow preview token');
            } finally {
                Date.now = realNow;
                caches.keys = keys;
                localStorage.removeItem(key);
            }
        }
        for (const code of ['stored-profile-mismatch', 'manifest-refused',
                            'manifest-accepted', 'preflight-token-missing', 'selector-deadline']) {
            if (!performance.getEntriesByName('lexicon-guest-status-' + code).length) {
                throw new Error('missing diagnostic ' + code);
            }
        }
        if ((await indexedDB.databases()).length || (await caches.keys()).length ||
            performance.getEntriesByType('resource').some(r =>
                /\/(starter|seed-parts)\/|vocab_seed/.test(r.name))) throw new Error('preview wrote or fetched');
        const {withSeedWriter} = await import('./seed_writer.mjs');
        if (!await lexiconStartup.guest.probe()) throw new Error('missing cancellation preflight');
        localStorage.setItem(key, saved);
        localStorage.setItem('flutter.app_settings_v1', JSON.stringify(JSON.stringify({
            userCefrLevel:'A1', hasCompletedPlacement:true, hasCompletedOnboarding:true
        })));
        if (!await preview(stage)) throw new Error('missing cancellation offer');
        let fullOpens = 0;
        const full = async () => { fullOpens++; return true; };
        const rival = await withSeedWriter(() => lexiconStartup.openFull(full));
        if (rival.result !== 'busy' || fullOpens || await lexiconStartup.openFull(full) !== 'finished' ||
            fullOpens !== 1) throw new Error('full opener raced the installing tab');
        localStorage.clear();
        if (await lexiconStartup.guest.probe() ||
            await lexiconStartup.guest.install(() => { throw new Error('cancelled offer reached Drift'); })) {
            throw new Error('full open retained an install offer');
        }
    }
    """)
    preview_page.close()
    print('PASS one read-only A1 candidate, refused review, level, stage, replay and profile changes')
    # A separate origin context exercises the same guarded handoff as --guest.
    install = browser.new_page(service_workers='block')
    downloads = []

    def starter_response(route):
        downloads.append(route.request.url)
        if len(downloads) == 1:
            route.fulfill(status=200, body=b'corrupt starter')
        else:
            route.continue_()

    install.route('**/starter/*.js', starter_response)
    install.goto(f'http://127.0.0.1:{port}/')
    install.evaluate("""async expected => {
        const {withSeedWriter} = await import('./seed_writer.mjs');
        const stage = {level:'A1', stageId:'wildpaw_isle_1', isReview:false};
        const profile = JSON.stringify({level:1, totalXp:0, stageRecords:{}});
        const hash = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(profile));
        const profileHash = Array.from(new Uint8Array(hash), b => b.toString(16).padStart(2,'0')).join('');
        const settings = JSON.stringify({userCefrLevel:'A1', hasCompletedPlacement:true,
                                         hasCompletedOnboarding:true});
        const prepare = async () => {
            localStorage.clear();
            if (!await lexiconStartup.guest.probe()) throw new Error('fresh preflight refused');
            localStorage.setItem('flutter.player_profile_v1', JSON.stringify(profile));
            localStorage.setItem('flutter.app_settings_v1', JSON.stringify(settings));
            if (!await lexiconStartup.guest.preview(profileHash, stage, Date.now() + 2000)) {
                throw new Error('guest preview refused');
            }
        };
        let calls = 0;
        const open = async (bytes, id, current, reserve) => {
            calls++;
            const nested = await withSeedWriter(() => true);
            const hash = Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256', bytes)),
                                    byte => byte.toString(16).padStart(2,'0')).join('');
            if (nested.status !== 'busy' || !current() || hash !== expected.starter ||
                'starter:' + id !== expected.version) throw new Error('invalid initializer handoff');
            if (!reserve() || reserve() || !current() || lexiconStartup.maySeed()) {
                throw new Error('recovery fence was not one-shot');
            }
            return true;
        };
        if (await lexiconStartup.guest.install(open)) throw new Error('missing token accepted');
        for (const key of ['flutter.player_profile_v1', 'flutter.app_settings_v1',
                           'flutter.srs_cards_v1', 'cloud-session']) {
            await prepare();
            localStorage.setItem(key, JSON.stringify('changed'));
            if (await lexiconStartup.guest.install(open)) throw new Error('changed state accepted');
        }
        await prepare();
        const busy = await withSeedWriter(() => lexiconStartup.guest.install(open));
        if (busy.result !== false) throw new Error('busy writer accepted');
        await prepare();
        let refused = false;
        try { await lexiconStartup.guest.install(open); } catch (_) { refused = true; }
        if (!refused || calls) throw new Error('invalid integrity reached initializer');
        await prepare();
        if (!await lexiconStartup.guest.install(open) || await lexiconStartup.guest.install(open) || calls !== 1) {
            throw new Error('installation was not one-shot');
        }
    }""", expected)
    if len(downloads) != 2 or downloads[0] != downloads[1]:
        raise AssertionError(downloads)
    select('off')
    install.reload()
    install.evaluate("""async () => {
        const boot = lexiconStartup;
        if (boot.guest || boot.maySeed()) throw new Error('disabled release lost the fence');
        const root = await navigator.storage.getDirectory();
        await root.getFileHandle('saved-player', {create:true});
        let opens = 0;
        const open = async () => { opens++; return true; };
        const shared = window.SharedWorker;
        window.SharedWorker = undefined;
        if (await boot.openFull(open) !== 'unavailable' || opens || boot.maySeed()) {
            throw new Error('missing backend authorized a rival open');
        }
        window.SharedWorker = shared;
        const lock = navigator.locks.request.bind(navigator.locks);
        navigator.locks.request = () => { throw new DOMException('Denied', 'SecurityError'); };
        if (await boot.openFull(open) !== 'unavailable' || opens || boot.maySeed()) {
            throw new Error('denied lock authorized a rival open');
        }
        navigator.locks.request = lock;
        if (await boot.openFull(open) !== 'finished' || opens !== 1 || boot.maySeed()) {
            throw new Error('rollback allowed a second initializer');
        }
        boot.fullReady();
        if (!boot.maySeed()) throw new Error('verified completion did not release the fence');
    }""")
    install.close()
    select('active')
    print('PASS disabled rollback kept pending database fenced across missing backend and denied lock')
    print('PASS guarded guest handoff, busy writer, profile/settings, review, cloud, SRI and replay')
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
