import 'package:lexicon_realms/core/services/tts/voice_provider.dart';

import 'local_speech.dart';
import 'voice_pack_store.dart';

// One immutable manifest for the model, both frontends and the speaker map.
const tinyRevision = '188fd27c7df8a3672f06ccc172885916256b87e6';
const tinyPack = PackSpec(
  id: 'tiny',
  title: 'Maya · Parisa · Mana',
  version: 'v2',
  installedBytes: 48254906,
  treeHash: 'e35017e0fdfd2ed0b7915a45df23d4a0918bec244aa42651353b97e31fd89fa6',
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
);

const tinyVoices = <InstalledVoice>[
  (
    engine: 'tiny',
    pack: 'tiny',
    frontend: 'tiny-v2.2',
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
    frontend: 'tiny-v2.2',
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
    frontend: 'tiny-v2.2',
    voice: Voice(
      id: 'tiny|mana',
      name: 'Mana',
      locale: 'fa-IR',
      requiresNetwork: false,
    ),
  ),
];
