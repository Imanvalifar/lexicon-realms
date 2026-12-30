"""Run local-only speech verification without adding native SDKs to app dependencies."""
from hashlib import sha256
import json
import os
from pathlib import Path
import shutil
import subprocess
import tarfile
import tempfile

LAB = Path(__file__).resolve().parent
APP = LAB.parent.parent
RUNTIME = Path(os.environ['SPEECH_RUNTIME']).resolve()
SOURCE = Path(os.environ['SPEECH_SOURCE']).resolve()
RESULTS = Path(os.environ['SPEECH_RESULTS']).resolve()
ARCHIVES = {
    'sherpa_onnx': 'b7e65d5956f8c9213fd339c68ea058cdec7ad24bd35f9bfc5c18178d3d73b2f9',
    'sherpa_onnx_linux': '22fb91a1c50b7bc24d93d0b67c87cf2a3a38f7564d7f14343d704a1201848960',
}


def prepare(work):
    for name, digest in ARCHIVES.items():
        archive = RUNTIME / (name + '.tgz')
        if sha256(archive.read_bytes()).hexdigest() != digest:
            raise ValueError('Wrong runtime digest for ' + name)
        with tarfile.open(archive) as package:
            for member in package:
                if member.isfile() and member.name.startswith(('lib/', 'linux/x64/')):
                    package.extract(member, path=work / name, filter='data')
    for asset in ['assets', 'lib', 'shaders']:
        (work / asset).symlink_to(APP / asset, target_is_directory=True)
    for item in ['pubspec.yaml', 'pubspec.lock', '.metadata', '.flutter-plugins-dependencies']:
        shutil.copyfile(APP / item, work / item)
    shutil.copytree(LAB / 'test', work / 'test')
    # Use the app's locked dependencies plus exactly one isolated Linux binding.
    # No writes to the app package configuration or developer pub cache.
    target = work / '.dart_tool'
    target.mkdir()
    source = APP / '.dart_tool'
    shutil.copyfile(source / 'package_graph.json', target / 'package_graph.json')
    config = json.loads((source / 'package_config.json').read_text())
    for package in config['packages']:
        if not package['rootUri'].startswith('file:'):
            package['rootUri'] = (source / package['rootUri']).resolve().as_uri() + '/'
    for name, root in [('sherpa_onnx', work / 'sherpa_onnx'), ('local_speech', LAB)]:
        config['packages'].append(dict(name=name, rootUri=root.as_uri() + '/',
                                       packageUri='lib/', languageVersion='3.13'))
    (target / 'package_config.json').write_text(json.dumps(config))


def run(work, name, test, kids=False):
    flutter = Path(shutil.which('flutter')).resolve()
    environment = dict(os.environ, KIDS=str(kids).lower(), SPEECH_SOURCE=str(SOURCE),
                       SPEECH_TEST_HOME=str(work / 'storage'), SPEECH_RESULTS=str(RESULTS),
                       FLUTTER_ROOT=str(flutter.parent.parent),
                       LD_LIBRARY_PATH=str(work / 'sherpa_onnx_linux/linux/x64'))
    with (RESULTS / name).open('w') as log:
        subprocess.run([str(flutter), 'test', '--no-pub', '-r', 'expanded', 'test/' + test],
                       check=True, env=environment, cwd=work, timeout=200,
                       stdout=log, stderr=subprocess.STDOUT)


if __name__ == '__main__':
    RESULTS.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='lexicon-speech-') as tmp:
        work = Path(tmp)
        prepare(work)
        run(work, 'runtime', 'runtime_test.dart')
        run(work, 'adult', 'entry_test.dart')
        run(work, 'child', 'entry_test.dart', kids=True)
