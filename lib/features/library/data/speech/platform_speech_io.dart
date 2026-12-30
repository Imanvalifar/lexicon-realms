import 'dart:ffi';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:lexicon_realms/core/services/tts/voice_storage.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

import 'cpu_worker.dart';
import 'local_speech.dart';
import 'narration_cache.dart';
import 'pack_download.dart';
import 'tiny_catalog.dart';
import 'voice_pack_store.dart';

const _channel = MethodChannel('lexicon_realms/speech_setup');

Future<OfflineSpeech?> platformSpeech(AppDatabase db) async {
  if (!Platform.isAndroid) return null;
  _registerNotices();
  if (!{Abi.androidArm64, Abi.androidX64}.contains(Abi.current())) return null;
  try {
    final root = await _channel
        .invokeMethod<String>('storage')
        .timeout(const Duration(seconds: 2));
    if (root == null || !root.startsWith('/')) return null;
    return tinySpeech(
      db,
      Directory('$root/reading'),
      open: PackDownload().open,
      freeBytes: (_) async =>
          await _channel
              .invokeMethod<int>('availableBytes')
              .timeout(const Duration(seconds: 3)) ??
          0,
    );
  } catch (_) {
    // Missing platform storage must not prevent native TTS or reading.
    return null;
  }
}

OfflineSpeech tinySpeech(
  AppDatabase db,
  Directory root, {
  required OpenPackFile open,
  required Future<int> Function(Directory) freeBytes,
  ClipOutput? output,
}) {
  final worker = CpuSpeechWorker();
  final store = VoicePackStore(
    root,
    NarrationCache(db, root),
    const [tinyPack],
    open: open,
    freeBytes: freeBytes,
    verifyRuntime: (dir, control) async {
      // Check real model and frontend compatibility before advertising voices.
      try {
        for (final (id, sample) in const [
          ('tiny|maya', 'Open the small blue box.'),
          ('tiny|parisa', 'جعبهٔ آبیِ کوچک را باز کن.'),
          ('tiny|mana', 'سلام.'),
        ]) {
          control.check();
          await worker.generate((
            engine: 'tiny',
            voice: id,
            directory: dir.path,
            text: sample,
            rate: 1.0,
          ));
        }
      } finally {
        await worker.release();
      }
    },
  );
  return LocalSpeech(
    store,
    worker,
    tinyVoices,
    output: output,
  ).routes(primary: 'tiny');
}

bool _registered = false;
void _registerNotices() {
  if (_registered) return;
  _registered = true;
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/data/speech_notices.txt');
    yield LicenseEntryWithLineBreaks(['tiny-ava v2', 'ONNX Runtime'], text);
  });
}
