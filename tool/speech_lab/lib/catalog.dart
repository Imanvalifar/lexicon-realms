import 'dart:io';

import 'package:lexicon_realms/core/services/tts/voice_provider.dart';
import 'package:lexicon_realms/core/services/tts/voice_storage.dart';
import 'package:lexicon_realms/features/library/data/speech/local_speech.dart';
import 'package:lexicon_realms/features/library/data/speech/narration_cache.dart';
import 'package:lexicon_realms/features/library/data/speech/voice_pack_store.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

import 'cpu_worker.dart';

/// Private, local-only verification catalog. Never load external manifests.
const packs = [
  PackSpec(
    id: 'tiny',
    title: 'Maya · Parisa · Mana',
    version: 'v2',
    installedBytes: 48254906,
    treeHash:
        'e35017e0fdfd2ed0b7915a45df23d4a0918bec244aa42651353b97e31fd89fa6',
    files: [
      (
        name: 'tiny-config.json',
        size: 1146,
        sha256:
            'a7dbdd2752ca4052431d2bd4bfb710f0decc8095b435c78893f8a0f64e70ea8c',
      ),
      (
        name: 'tiny-ava-v2.onnx',
        size: 36034045,
        sha256:
            'ee49d4f51882cd7acbcd28ce7ace570e47897018d03db410b6b883bcc818bed2',
      ),
      (
        name: 'lexicon_en.tsv',
        size: 3454357,
        sha256:
            '3fc930345c6b3cabc533981c4b212fa309eec83913fcdbd42919338270d64b06',
      ),
      (
        name: 'g2p_decoder.onnx',
        size: 5305604,
        sha256:
            '8d6635098a78d9c3c6af4fb0d01f7b6a5f3d4396fc10b0e61959b384c237a4bc',
      ),
      (
        name: 'g2p_encoder.onnx',
        size: 3459754,
        sha256:
            'aa22db88525e657f1c1d44ba55ebb1e7e08d8693dcc6a5a22a5c053b518a600f',
      ),
    ],
  ),
  PackSpec(
    id: 'lj',
    title: 'LJ · English',
    version: 'medium-int8',
    installedBytes: 37347875,
    treeHash:
        '72be34be79b38f6cdccbb28948cbf589ed056cb5117c51f79c2162c0cdd6902f',
    tarRoot: 'vits-piper-en_US-ljspeech-medium-int8',
    files: [
      (
        name: 'vits-piper-en_US-ljspeech-medium-int8.tar.bz2',
        size: 21090429,
        sha256:
            '24dc3bd77dd48c291e52c297878d3437c9492f245d823d7f6a06c4bbb67f4b6b',
      ),
    ],
  ),
  PackSpec(
    id: 'amir',
    title: 'Amir · فارسی',
    version: 'medium-int8',
    installedBytes: 36581299,
    treeHash:
        'e40745243daafec7ed426434ec0623212aa4a2b1af1d87f3be616f43026d63e1',
    tarRoot: 'vits-piper-fa_IR-amir-medium-int8',
    files: [
      (
        name: 'vits-piper-fa_IR-amir-medium-int8.tar.bz2',
        size: 20666906,
        sha256:
            'b79dbf0b6b9629a36fd541bfda83817ec12e2697557d87b918638445971eac46',
      ),
    ],
  ),
];

const voices = <InstalledVoice>[
  (
    engine: 'tiny',
    pack: 'tiny',
    frontend: 'tiny-v2.1',
    voice: Voice(
      id: 'tiny|maya',
      name: 'Maya',
      locale: 'en-US',
      requiresNetwork: false,
    ),
  ),
  (
    engine: 'tiny',
    pack: 'tiny',
    frontend: 'tiny-v2.1',
    voice: Voice(
      id: 'tiny|parisa',
      name: 'Parisa',
      locale: 'fa-IR',
      requiresNetwork: false,
    ),
  ),
  (
    engine: 'tiny',
    pack: 'tiny',
    frontend: 'tiny-v2.1',
    voice: Voice(
      id: 'tiny|mana',
      name: 'Mana',
      locale: 'fa-IR',
      requiresNetwork: false,
    ),
  ),
  (
    engine: 'sherpa',
    pack: 'lj',
    frontend: 'sherpa-1.13.8',
    voice: Voice(
      id: 'sherpa|lj',
      name: 'LJ',
      locale: 'en-US',
      requiresNetwork: false,
    ),
  ),
  (
    engine: 'sherpa',
    pack: 'amir',
    frontend: 'sherpa-1.13.8',
    voice: Voice(
      id: 'sherpa|amir',
      name: 'Amir',
      locale: 'fa-IR',
      requiresNetwork: false,
    ),
  ),
];

OfflineSpeech installLocalSpeech(
  AppDatabase db,
  Directory root,
  Directory source, {
  ClipOutput? output,
  SpeechWorker? worker,
}) {
  if (!Platform.isLinux) throw UnsupportedError('Validated on Linux x64 only');
  final store = VoicePackStore(
    root,
    NarrationCache(db, root),
    packs,
    open: (file, offset, control) async {
      control.check();
      return File('${source.path}/${file.name}').openRead(offset);
    },
    freeBytes: (dir) async {
      final info = await Process.run('df', ['-Pk', dir.absolute.path]);
      if (info.exitCode != 0) {
        throw const FileSystemException('Cannot inspect free space');
      }
      return int.parse(
            info.stdout
                .toString()
                .trim()
                .split('\n')
                .last
                .split(RegExp(r'\s+'))[3],
          ) *
          1024;
    },
  );
  return LocalSpeech(
    store,
    worker ?? CpuSpeechWorker(),
    voices,
    output: output,
  ).routes(primary: 'tiny', secondary: 'sherpa');
}
