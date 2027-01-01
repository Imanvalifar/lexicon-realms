"""Focused release staging test. Run python3 -B tool/test_web_starter.py with Node 22+."""
import base64
import gzip
import json
from pathlib import Path
import shutil
import sqlite3
import subprocess
import tempfile
import unittest

from build_web_release import guest_bootstrap, version_startup_files
from probe_web_starter import verify_rows
from web_starter import digest, stage_starter, validate, verified_seed

ROOT = Path(__file__).resolve().parents[1]

# Execute the staged bootstrap with Flutter's loader and script transport isolated.
# A request from eligibility checks would fail the test before seed() is called.
CHECK_JS = r"""
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const hash = data => require('node:crypto').createHash('sha256').update(data);
const source = fs.readFileSync('flutter_bootstrap.js', 'utf8');
const full = fs.readFileSync('vocab_seed.js');
const integrity = 'sha256-' + hash(full).digest('base64');
const requests = [];
const ctx = vm.createContext({
  window: {DecompressionStream}, navigator: {}, document: {
    baseURI: 'https://example.invalid/',
    createElement: () => ({remove() {}}),
    head: {append(script) {
      requests.push(script.src);
      assert.equal(script.integrity, integrity);
      assert.equal(new URL(script.src).pathname, '/vocab_seed.js');
      vm.runInContext(full.toString(), ctx);
      script.onload();
    }}
  },
  URL, Blob, Response, DecompressionStream, Uint8Array, atob,
  lexiconBoot: {database() {}},
  _flutter: {buildConfig: {builds: []}, loader: {load: async () => {}}}
});
vm.runInContext(source.replace('{{flutter_js}}','').replace('{{flutter_build_config}}',''), ctx);
const boot = ctx.window.lexiconStartup;
assert.equal('guest' in boot, false);
assert.equal(typeof boot.openFull, 'function');
const guest = {newGuest:true, hasProfile:false, hasDatabase:false, isReview:false,
  level:'A1', stageId:'wildpaw_isle_1'};
assert.equal(boot.starterFor(guest), null);
Object.assign(ctx.window, {
  caches: {open() {}}, crypto: {subtle: {digest() {}}}, AbortSignal
});
assert.equal(boot.starterFor(guest), null);
ctx.navigator.locks = {request() {}};
assert.equal(boot.starterFor(), null);
for (const key of Object.keys(guest)) {
  const partial = {...guest};
  delete partial[key];
  assert.equal(boot.starterFor(partial), null);
}
for (const change of [{newGuest:false}, {hasProfile:true}, {hasDatabase:true},
  {isReview:true}, {level:'A2'}, {level:'B1'}, {level:'C1'}, {stageId:'wildpaw_isle_2'}]) {
  assert.equal(boot.starterFor({...guest, ...change}), null);
}
const manifest = boot.starterFor(guest);
assert.equal(manifest.fullIntegrity, integrity);
assert.equal(manifest.state, 'incomplete');
assert.equal(requests.length, 0);
const small = fs.readFileSync(manifest.path);
assert.equal(manifest.path, 'starter/' + hash(small).digest('hex') + '.js');
assert.equal(manifest.scriptIntegrity, 'sha256-' + hash(small).digest('base64'));
vm.runInContext(small.toString(), ctx);
assert.equal(ctx.window.__lexiconVocabSeedB64, undefined);
Promise.all([boot.seed(),boot.seed()]).then(([a,b]) => {
  assert.equal(a,b);
  assert.equal(requests.length,1);
  assert.equal(hash(a).digest('hex'),manifest.fullSqliteSha256);
  console.log(JSON.stringify(manifest));
}).catch(error => { console.error(error); process.exitCode = 1; });
"""


def copy_release_inputs(site):
    for name in ('index.html', 'flutter_bootstrap.js', 'vocab_seed.js',
                 'sfx_bundle.js', 'drift_worker.js', 'sqlite3.wasm',
                 'seed_writer.mjs', 'seed_parts.mjs'):
        shutil.copyfile(ROOT / 'web' / name, site / name)
    campaign = site / 'assets/assets/data/campaign.json'
    campaign.parent.mkdir(parents=True)
    shutil.copyfile(ROOT / 'assets/data/campaign.json', campaign)
    (site / 'main.dart.js').write_text('// staging fixture')


class ReleaseStarterTest(unittest.TestCase):
    def test_dev_policy(self):
        dev = guest_bootstrap()
        self.assertIn('"origin": "https://dev.lexiconrealms.ir"', dev)
        self.assertIn('"diagnostics": false', dev)
        for control in ('127.0.0.1', 'lexiconGuestPlayQA', 'probeStarterQA', 'openStarterQA'):
            self.assertNotIn(control, dev)
        with self.assertRaises(ValueError):
            guest_bootstrap(preview_only=True)
        for port in (80, 65536, '443@example.invalid'):
            with self.assertRaises(ValueError):
                guest_bootstrap(loopback_port=port)

    def test_staging_and_selection(self):
        with tempfile.TemporaryDirectory() as folder:
            site = Path(folder)
            copy_release_inputs(site)
            script = (site / 'vocab_seed.js').read_bytes()
            with self.assertRaisesRegex(ValueError, 'digest mismatch'):
                stage_starter(site, base64.b64encode(bytes(32)).decode())
            self.assertFalse((site / 'starter').exists())
            version_startup_files(site)
            bootstrap = (site / 'flutter_bootstrap.js').read_text(encoding='utf8')
            for entry in ('async function install(', 'probeStarterQA', 'openStarterQA',
                          'lexiconGuestPlayQA', 'https://dev.lexiconrealms.ir'):
                self.assertNotIn(entry, bootstrap)
            self.assertEqual(script, (site / 'vocab_seed.js').read_bytes())
            result = subprocess.check_output(['node', '-e', CHECK_JS], cwd=site, text=True)
            manifest = json.loads(result)
            wrapped = (site / manifest['path']).read_bytes()
            raw = gzip.decompress(base64.b64decode(wrapped.split(b'"')[1], validate=True))
            self.assertEqual(digest(raw), manifest['sqliteSha256'])
            full = verified_seed(script, digest(script))
            db = sqlite3.connect(':memory:')
            try:
                db.deserialize(raw)
                validate(db)
                meta = dict(db.execute('SELECT key, value FROM dataset_meta'))
                self.assertEqual(meta['web_seed_state'], 'incomplete')
                self.assertEqual(meta['dataset_version'], 'starter:' + digest(script))
                self.assertEqual(manifest['wordCount'], 16)
                self.assertEqual(db.execute('SELECT count(*) FROM words').fetchone(), (16,))
                db.execute("ATTACH ':memory:' AS seed")
                db.deserialize(full, name='seed')
                verify_rows(db)
            finally:
                db.close()
            print('Starter JS', len(wrapped), 'gzip(JS,6)', len(gzip.compress(wrapped, 6)))
            print(result.strip())


if __name__ == '__main__':
    unittest.main()
