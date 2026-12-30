"""Measure the unmodified release over local HTTP with compression and Chrome CDP."""
import functools
import gzip
import http.server
import json
import shutil
import sys
import tempfile
import threading
from pathlib import Path
from playwright.sync_api import sync_playwright

root = Path(sys.argv[1]).resolve()
candidate = Path('web_release').resolve()
failures_by_path = {}
out = Path('measurements')
out.mkdir(exist_ok=True)


@functools.lru_cache(maxsize=256)
def body(path):
    data = path.read_bytes()
    if path.suffix in ('.js', '.wasm', '.json', '.html', '.ttf', '.svg'):
        return gzip.compress(data, 6), True
    return data, False


wire = []


class Site(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *_):
        pass

    def do_GET(self):
        path = Path(self.translate_path(self.path)).resolve()
        if path == root:
            path /= 'index.html'
        if root not in path.parents or not path.is_file():
            self.send_error(404)
            return
        filename = str(path.relative_to(root))
        if failures_by_path.get(filename):
            failures_by_path[filename] -= 1
            self.send_error(503)
            print('injected 503',filename)
            return
        data, compressed = body(path)
        self.send_response(200)
        self.send_header('Content-Type', self.guess_type(str(path)))
        self.send_header('Content-Length', str(len(data)))
        if compressed:
            self.send_header('Content-Encoding', 'gzip')
        self.send_header('Cache-Control', 'max-age=600')
        self.end_headers()
        self.wfile.write(data)
        wire.append([str(path.relative_to(root)), len(data)])


server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), functools.partial(Site, directory=root))
threading.Thread(target=server.serve_forever, daemon=True).start()
url = 'http://127.0.0.1:%d/' % server.server_port
for name in ['main.dart.js', 'vocab_seed.js', 'sfx_bundle.js', 'canvaskit/canvaskit.wasm', 'canvaskit/chromium/canvaskit.wasm']:
    if (root / name).is_file():
        body(root / name)


def use(path):
    global root
    root = path
    server.RequestHandlerClass = functools.partial(Site, directory=root)
    wire.clear()


def test(browser, slow):
    original = root
    label = root.name + ('-2mbps' if slow else '-local')
    ctx = browser.new_context(viewport=dict(width=390, height=844), locale='en-US')
    wire.clear()
    page = ctx.new_page()
    page.set_default_timeout(12000)
    cdp = ctx.new_cdp_session(page)
    cdp.send('Network.enable')
    if slow:
        cdp.send('Network.emulateNetworkConditions', dict(offline=False, latency=150, downloadThroughput=250000, uploadThroughput=125000))
        cdp.send('Emulation.setCPUThrottlingRate', dict(rate=2))
    page.add_init_script("""addEventListener('flutter-first-frame',()=>window.frameTime=performance.now(),{once:true});
      performance.setResourceTimingBufferSize(2000);""")
    errors = []
    page.on('pageerror', lambda e: errors.append(str(e)[:250]))
    page.on('response', lambda r: errors.append((r.status,r.url[:135])) if r.status>=400 else None)
    page.on('request',lambda r:print('External URL',r.url[:110]) if r.url.startswith('https:') else None)
    page.add_init_script("""window.played=[];
      const play=HTMLMediaElement.prototype.play;
      HTMLMediaElement.prototype.play=function(...args){
        this.addEventListener('playing',()=>window.played.push(this.currentSrc.split(':')[0]),{once:true});
        return play.apply(this,args)
      }""")
    page.on('console', lambda m: print(m.type, m.text[:180]) if m.type in ('error','warning') else None)
    page.on('requestfailed', lambda r: print('failed',r.url[:135],r.failure))

    def snap(key):
        page.screenshot(path=out / f'{label}-{key}.png',timeout=15000)

    def report(key):
        data = page.evaluate("""() => ({ms:Math.round(performance.now()),frame:Math.round(window.frameTime),
          worker:!!navigator.serviceWorker.controller,
          entries:['navigation','resource'].flatMap(type=>performance.getEntriesByType(type)).map(e=>
          [e.name.replace(location.origin,''), Math.round(e.startTime), Math.round(e.responseEnd), e.transferSize,e.encodedBodySize])})""")
        data['network'] = list(wire)
        (out / f'{label}-{key}.json').write_text(json.dumps(data,indent=2))
        data['served'] = sum(row[1] for row in data.pop('network'))
        entries = data.pop('entries')
        print(label,key,data,'transfer',sum(row[3] for row in entries))
        if key in ['cold','warm','end']:
            print([entry for entry in entries if '/assets/' not in entry[0] or entry[3]>50000][:36])

    def semantics():
        page.locator('flt-semantics-placeholder').first.evaluate('el=>el.click()')
        page.locator('flt-semantics').first.wait_for(state='attached')

    def describe():
        print('visible',page.locator('flt-semantics').evaluate_all("""els=>els.map(e=>{
          let b=e.getBoundingClientRect();return [e.role||e.getAttribute('role'),e.getAttribute('aria-label')||e.innerText?.slice(0,55),Math.round(b.x+b.width/2),Math.round(b.y+b.height/2)]}).filter(a=>a[1]).slice(-36)"""))

    def click(text):
        for _ in range(7):
            point = page.locator('flt-semantics').evaluate_all("""(els,text)=>els.map(e=>{
              let b=e.getBoundingClientRect();
              return [e.ariaLabel||e.innerText||e.title||'',b.x+b.width/2,b.y+b.height/2,e.getAttribute("role")==="button"?0:1];
            }).filter(([s,x,y])=>s.includes(text)&&x>0&&x<innerWidth&&y>(text==='English'?0:60)&&y<innerHeight-4)
              .sort((a,b)=>a[0].length-b[0].length||a[3]-b[3])[0]""", text)
            if point:
                print('click',text,point)
                page.mouse.click(point[1],point[2])
                page.wait_for_timeout(950)
                return
            page.mouse.move(190,640)
            page.mouse.wheel(0,350)
            page.wait_for_timeout(500)
        describe()
        raise RuntimeError('No visible '+text)

    try:
        page.goto(url,wait_until='commit')
        if slow:
            page.wait_for_function('window.frameTime>0||performance.now()>30500', timeout=45000)
            if not page.evaluate('!!window.frameTime'):
                snap('30s')
        page.wait_for_function('window.frameTime>0',timeout=95000)
        report('cold')
        page.wait_for_selector('#boot-splash',state='detached')
        semantics()
        report('onboarding')
        snap('fa')
        describe()
        click('English')
        report('language-response')
        snap('en')
        click('Continue')
        click('Knight')
        click('Continue')
        click('Surprise me')
        click('Continue as')
        click('Skip and start at A1')
        click('Play as a guest')
        report('home')
        snap('home')
        describe()
        page.wait_for_function("""()=>Array.from(document.querySelectorAll('flt-semantics')).some(e=>/Wildpaw|Pawprint|Word Garden/i.test(e.innerText+' '+e.ariaLabel))""",timeout=60000)
        report('quest-ready')
        click('Continue Adventure')
        describe()
        # Accessibility keeps the orchard still and hides the motion toggle.
        # Wait for the actual answer buttons painted on the game board.
        buttons = '''()=>Array.from(document.querySelectorAll('flt-semantics[role=button]'))
          .filter(e=>{let b=e.getBoundingClientRect();return b.top>215&&b.bottom<849&&b.width>100&&b.width<240&&b.height<95&&(e.ariaLabel||e.innerText)})
          .map(e=>e.ariaLabel||e.innerText)'''
        page.wait_for_function('()=>('+buttons+')().length>=2',timeout=20000)
        page.wait_for_function("""()=>Array.from(document.querySelectorAll('flt-semantics')).some(e=>/Hint/.test(e.innerText+' '+e.ariaLabel))""",timeout=18000)
        print('Audio events',page.evaluate('played'))
        report('activity')
        snap('activity')
        assert not page.get_by_text('Continue Adventure').count()
        answers = page.evaluate(buttons)
        print('game buttons',answers)
        click(answers[0])
        page.wait_for_timeout(1200)
        snap('playing')
        describe()
        print('next buttons',page.evaluate(buttons))
        page.wait_for_function('before=>JSON.stringify(('+buttons+')())!==JSON.stringify(before)',arg=answers,timeout=9000)
        print('Game input changed answer set')
        print('Soft errors',errors)
        if original == candidate:
            assert not errors,errors
        if original == candidate:
            assert len([n for n,_ in wire if n=='vocab_seed.js'])==1
            assert len([n for n,_ in wire if n=='sfx_bundle.js'])==1
    finally:
        snap('last')
        report('end')
        wire.clear()
        page.reload(wait_until='commit')
        page.wait_for_function('window.frameTime>0',timeout=90000)
        report('warm')
        page.wait_for_timeout(1500)
        snap('warm')
        report('warm-settled')
        if original == candidate:
            assert not page.evaluate("""performance.getEntriesByType('resource').some(e=>/vocab_seed|sfx_bundle/.test(e.name))""")
            if not slow:
                page.wait_for_function('!!navigator.serviceWorker.controller')
                ctx.set_offline(True)
                page.reload(wait_until='commit')
                page.wait_for_function('window.frameTime>0',timeout=22000)
                semantics()
                page.wait_for_function("""()=>Array.from(document.querySelectorAll('flt-semantics')).some(e=>/Wildpaw/.test(e.innerText+' '+e.ariaLabel))""",timeout=15000)
                snap('offline-home')
                print('Warm offline reload with working guest and quest')
                ctx.set_offline(False)
        if original != candidate and candidate.exists() and not slow:
            profile = page.evaluate('localStorage.getItem("flutter.player_profile_v1")')
            assert profile
            opfs = page.evaluate("""navigator.storage.getDirectory().then(async d=>Array.fromAsync(d.keys()))""")
            print('OPFS',opfs)
            page.close()
            use(candidate)
            page = ctx.new_page()
            page.set_viewport_size(dict(width=1366,height=850))
            ctx.new_cdp_session(page).send('Network.clearBrowserCache')
            page.add_init_script("addEventListener('flutter-first-frame',()=>window.frameTime=performance.now())")
            page.goto(url, wait_until='commit')
            page.wait_for_function('window.frameTime>0',timeout=45000)
            semantics()
            page.wait_for_function("""()=>Array.from(document.querySelectorAll('flt-semantics')).some(e=>/Wildpaw/.test(e.innerText+' '+e.ariaLabel))""",timeout=30000)
            assert profile == page.evaluate('localStorage.getItem("flutter.player_profile_v1")')
            assert not [n for n,_ in wire if n in ('vocab_seed.js','sfx_bundle.js')]
            report('upgrade-ready')
            snap('upgrade-wide')
            print('Previous guest and visible adventure verified with cleared HTTP cache')
            use(original)
        ctx.close()


def recover(browser):
    use(candidate)
    profile_dir=tempfile.TemporaryDirectory()
    def restart():
        ctx=pw.chromium.launch_persistent_context(profile_dir.name,executable_path=chrome,args=['--use-angle=swiftshader','--enable-unsafe-swiftshader'],viewport=dict(width=1170,height=810),locale='fa-IR')
        ctx.add_init_script("""addEventListener('flutter-first-frame',()=>window.frameTime=performance.now());
            delete window.SharedWorker;
            delete window.DecompressionStream;""")
        return ctx
    ctx=restart()
    page = ctx.new_page()
    page.set_default_timeout(34000)

    page.on('pageerror',lambda e: print('recovery error',str(e)[:200]))
    page.on('requestfailed',lambda r: print('recovery request',r.url[:110],r.failure))
    failed = {'vocab_seed.js':2,'sfx_bundle.js':1}
    failures_by_path.update(failed)
    def snap(key):
        page.screenshot(path=out / ('recover-'+key+'.png'))
    def campaign():
        page.wait_for_function("""()=>performance.getEntriesByType('resource').some(e=>e.name.includes('campaign.json')&&e.encodedBodySize)""")
    try:
        page.goto(url,wait_until='commit')
        page.wait_for_function('window.frameTime>0')
        retry = page.locator('#boot-recovery button')
        retry.wait_for(state='visible')
        snap('failed-seed')
        with page.expect_response('**/vocab_seed.js*') as response:
            retry.click()
        assert response.value.status==503
        retry.wait_for(state='visible')
        ctx.set_offline(True)
        page.wait_for_timeout(300)
        ctx.set_offline(False)
        campaign()
        retry.wait_for(state='hidden')
        snap('reconnected')
        print('Seed manual retry and offline/online recovery: campaign loaded; HTTP success count',
              len([n for n,_ in wire if n=='vocab_seed.js']))
        assert not any(n=='sfx_bundle.js' for n,_ in wire)
        assert page.evaluate("""async()=>{try{await lexiconStartup.sound('tap.wav')}catch{return true}}""")
        assert page.evaluate("""async()=>{let [a,b]=await Promise.all(['tap.wav','coin.wav'].map(n=>lexiconStartup.sound(n)));return a.startsWith('UklG')&&b.startsWith('UklG')}""")
        print('SFX failure recovered; one shared bundle request after retry')
        assert len([n for n,_ in wire if n=='sfx_bundle.js'])==1
        print('IndexedDB',page.evaluate('indexedDB.databases()'))
        assert page.evaluate("indexedDB.databases().then(d=>d.some(x=>x.name.includes('lexicon_realms')))")
        ctx.close()
        wire.clear()
        ctx=restart()
        page=ctx.new_page()
        page.set_default_timeout(34000)
        ctx.new_cdp_session(page).send('Network.clearBrowserCache')
        page.goto(url,wait_until='commit')
        campaign()
        assert not any(n in ['vocab_seed.js','sfx_bundle.js'] for n,_ in wire)
        print('No SharedWorker or native decompressor: cold HTTP cache with prior IndexedDB stayed seed-free')
        snap('indexeddb')
    finally:
        snap('end')
        ctx.close()
        failures_by_path.clear()


def wasm(browser):
    for path in ('canvaskit/chromium/canvaskit.wasm','sqlite3.wasm'):
        use(candidate)
        failures_by_path[path]=1
        ctx=browser.new_context()
        page=ctx.new_page()
        page.set_default_timeout(39000)
        page.add_init_script("addEventListener('flutter-first-frame',()=>window.frameTime=performance.now())")
        page.on('pageerror',lambda e: print('wasm failure',str(e)[:100]))
        try:
            page.goto(url,wait_until='commit')
            control=page.locator('#boot-retry' if path.startswith('canvas') else '#boot-recovery button')
            control.wait_for(state='visible')
            assert failures_by_path[path]==0
            page.screenshot(path=out / ('error-'+Path(path).name+'.png'))
            control.click()
            page.wait_for_function("""()=>window.frameTime>0&&performance.getEntriesByType('resource').some(e=>e.name.includes('campaign.json')&&e.encodedBodySize)""")
            print('WASM retry reached the real curriculum',path)
        finally:
            ctx.close()
            failures_by_path.clear()


with sync_playwright() as pw:
    chrome = shutil.which('google-chrome') or shutil.which('chromium')
    browser = pw.chromium.launch(executable_path=chrome, args=['--use-angle=swiftshader','--enable-unsafe-swiftshader'])
    print(browser.version)
    failures = []
    for site in sys.argv[1:]:
        for slow in [False, True]:
            use(Path(site).resolve())
            try:
                test(browser,slow)
            except Exception as error:
                print(error)
                failures.append(error)
    for check in [recover,wasm]:
        try:
            check(browser)
        except Exception as error:
            print(check.__name__,error)
            failures.append(error)
    browser.close()
    use(candidate)
    for engine in ['firefox','webkit']:
        try:
            browser = getattr(pw,engine).launch(headless=engine!='firefox',timeout=20000)
            print(engine,browser.version)
            page = browser.new_page(viewport=dict(width=1366,height=850),locale='fa-IR')
            page.on('pageerror',lambda e: print(engine,'error',str(e)[:200]))
            page.add_init_script("addEventListener('flutter-first-frame',()=>window.frameTime=performance.now())")
            page.goto(url,wait_until='commit')
            page.wait_for_function('window.frameTime>0',timeout=30000)
            page.wait_for_function("""()=>performance.getEntriesByType('resource').some(e=>e.name.includes('campaign.json'))""",timeout=35000)
            print(engine,'rendered frame',page.evaluate('window.frameTime'),'and curriculum loaded')
            page.screenshot(path=out / (engine+'-rtl.png'))
            browser.close()
        except Exception as error:
            print(engine,'unverified',str(error)[:350])
    if failures:
        raise failures[0]
