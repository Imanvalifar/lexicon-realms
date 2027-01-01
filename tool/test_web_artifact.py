"""Exercise the release CLI and artifact gates with local compiler fixtures."""
import json
import os
from pathlib import Path
import shutil
import sys
import tempfile
import unittest
from unittest.mock import patch

import build_web_release as builder
from test_web_starter import ROOT, copy_release_inputs
from web_artifact import (DEV_ORIGIN, RELEASE, ROLLBACK, TRIAL, check_build, check_dev_sites,
                          package_dev, verify_dev_pair)


class WebArtifactTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.standard = self.root / 'web_release'
        self.dev = self.root / 'dev'
        self.compiled = self.root / 'web'
        env = patch.dict(os.environ, {
            'GITHUB_REPOSITORY': 'test/realms', 'GITHUB_SHA': 'a' * 40, 'GITHUB_RUN_ID': '123',
            'GITHUB_RUN_ATTEMPT': '1', 'GITHUB_REF': 'refs/heads/main', 'GITHUB_EVENT_NAME': 'push'
        }, clear=True)
        env.start()
        self.addCleanup(env.stop)

    def compiler_fixture(self, cmd, **kwargs):
        if cmd[0] == sys.executable:
            return  # Use the repository's real compact seed and audio inputs.
        self.assertEqual(cmd[1:4], ['build', 'web', '--release'])
        self.assertIn('--no-web-resources-cdn', cmd)
        mode = RELEASE
        if '--dart-define=LEXICON_DEV_GUEST_STARTER=true' in cmd:
            mode = TRIAL
        elif '--dart-define=LEXICON_DEV_GUEST_ROLLBACK=true' in cmd:
            mode = ROLLBACK
        site = next((Path(arg.split('=', 1)[1]) for arg in cmd if arg.startswith('--output=')),
                    self.compiled)
        if mode != RELEASE:
            self.assertTrue(site.is_relative_to(self.dev))
        site.mkdir(parents=True)
        copy_release_inputs(site)
        (site / 'main.dart.js').write_text(f'performance.mark("lexicon-build-{mode}");')
        shutil.copyfile(ROOT / 'web/offline.js', site / 'offline.js')
        (site / 'assets/FontManifest.json').write_text('[]')
        for variant in ('', 'chromium'):
            folder = site / 'canvaskit' / variant
            folder.mkdir()
            for name in ('canvaskit.js', 'canvaskit.wasm'):
                (folder / name).write_bytes(name.encode())

    def build(self, flag):
        with patch.multiple(builder, RELEASE_DIR=self.standard, BUILD_WEB=self.compiled,
                            DEV_ROOT=self.dev), patch.object(sys, 'argv', ['builder', flag]), \
                patch.object(builder.subprocess, 'run', self.compiler_fixture):
            builder.main()

    def test_standard_provenance(self):
        self.build('--startup-recovery')
        check_build(self.standard, RELEASE, promote=True)
        with patch.dict(os.environ, GITHUB_RUN_ID='999'):
            with self.assertRaisesRegex(ValueError, 'provenance'):
                check_build(self.standard, RELEASE, promote=True)
        with patch.dict(os.environ, GITHUB_EVENT_NAME='pull_request'):
            with self.assertRaisesRegex(ValueError, 'requires main'):
                check_build(self.standard, RELEASE, promote=True)
        with patch.dict(os.environ, GITHUB_RUN_ATTEMPT='2', VERIFIED_BUILD_ATTEMPT='1'):
            check_build(self.standard, RELEASE, promote=True)
        (self.standard / 'unexpected.js').write_text('altered')
        with self.assertRaisesRegex(ValueError, 'payload'):
            check_build(self.standard, RELEASE, promote=True)

    def test_dev_pair_and_wrong_artifacts(self):
        self.build('--dev-guest-rollback')
        self.build('--dev-guest-starter')
        self.assertFalse(self.standard.exists())
        bundle = package_dev(self.dev)
        checked = self.root / 'checked'
        verify_dev_pair(bundle, checked)
        for mode in (TRIAL, ROLLBACK):
            site = checked / mode
            with self.assertRaisesRegex(ValueError, 'artifact identity'):
                check_build(site, RELEASE, promote=True)
            # Renaming the manifest cannot turn the compiled program into a release.
            (site / (mode + '.json')).rename(site / 'release.json')
            with self.assertRaisesRegex(ValueError, 'compiled Flutter mode'):
                check_build(site, RELEASE, promote=True)

        boot = self.dev / TRIAL / 'flutter_bootstrap.js'
        original = boot.read_text()
        boot.write_text(original.replace(DEV_ORIGIN, 'https://app.lexiconrealms.ir'))
        with self.assertRaisesRegex(ValueError, 'installer or origin'):
            check_dev_sites(self.dev)
        boot.write_text(original)
        rollback = self.dev / ROLLBACK / (ROLLBACK + '.json')
        manifest = json.loads(rollback.read_bytes())
        manifest['dictionary']['schema'] = 'incompatible'
        rollback.write_text(json.dumps(manifest))
        with self.assertRaisesRegex(ValueError, 'provenance'):
            check_dev_sites(self.dev)
        shutil.copyfile(bundle / (TRIAL + '.tar.gz'), bundle / (ROLLBACK + '.tar.gz'))
        with self.assertRaisesRegex(ValueError, 'archive digest'):
            verify_dev_pair(bundle, self.root / 'swapped')


if __name__ == '__main__':
    unittest.main()
