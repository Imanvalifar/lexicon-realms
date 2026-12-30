"""Measure the unmodified release over local HTTP with compression and Chrome CDP."""
import functools
import gzip
import http.server
import json
import shutil
import sys
import threading
from pathlib import Path
from playwright.sync_api import sync_playwright

root = Path(sys.argv[1]).resolve()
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


def test(browser, slow):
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
    page.on('pageerror', lambda e: print('pageerror', str(e)[:250]))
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
        page.wait_for_function("""()=>Array.from(document.querySelectorAll('flt-semantics')).some(e=>/Slow motion/.test(e.innerText+' '+e.ariaLabel))""",timeout=30000)
        describe()
        report('activity')
        snap('activity')
        assert not page.get_by_text('Continue Adventure').count()
        click('Slow motion')
        snap('playing')
        assert page.get_by_text('Normal speed').or_(page.locator('[aria-label="Normal speed"]')).count()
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
        ctx.close()


with sync_playwright() as pw:
    chrome = shutil.which('google-chrome') or shutil.which('chromium')
    browser = pw.chromium.launch(executable_path=chrome, args=['--use-angle=swiftshader','--enable-unsafe-swiftshader'])
    print(browser.version)
    failures = []
    for slow in [False, True]:
        try:
            test(browser,slow)
        except Exception as error:
            print(error)
            failures.append(error)
    browser.close()
    if failures:
        raise failures[0]
