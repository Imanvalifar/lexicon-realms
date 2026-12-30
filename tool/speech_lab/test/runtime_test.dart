import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/core/services/tts/voice_provider.dart';
import 'package:lexicon_realms/core/services/tts/voice_storage.dart';
import 'package:lexicon_realms/features/library/data/speech/local_speech.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:local_speech/catalog.dart';
import 'package:local_speech/cpu_worker.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Timed, local software output. This machine has no physical audio sink.
class SoftwareOutput implements ClipOutput {
  SoftwareOutput(this.root);
  final Directory root;
  final clock = Stopwatch();
  final timings = <int>[];
  Process? current;
  @override
  Future<void> play(Uint8List wav, void Function() started) async {
    final time = clock.elapsedMilliseconds;
    final data = ByteData.sublistView(wav);
    final hz = data.getUint32(24, Endian.little);
    final duration = (wav.length - 44) / 2 / hz;
    final file = File('${root.path}/sample.wav');
    await file.writeAsBytes(wav);
    final instance = current = await Process.start(
      'ffplay',
      ['-nostats', '-loglevel', 'error', '-autoexit', '-nodisp', file.path],
      environment: {'SDL_AUDIODRIVER': 'dummy'},
    );
    started();
    final elapsed = Stopwatch()..start();
    final code = await instance.exitCode;
    if (current != instance) throw VoiceFailure.cancelled;
    current = null;
    if (code != 0 ||
        duration <= 0 ||
        elapsed.elapsedMilliseconds < duration * 900) {
      throw VoiceFailure.failed;
    }
    timings.add(time);
    stdout.writeln(
      'WAV ready ${time}ms • $hz Hz • ${duration.toStringAsFixed(3)}s • software playback ${elapsed.elapsedMilliseconds}ms',
    );
  }

  @override
  Future<void> stop() async {
    current?.kill();
    current = null;
  }

  @override
  Future<void> dispose() => stop();
}

class MeasuredWorker implements SpeechWorker {
  final cpu = CpuSpeechWorker();
  final requests = <RenderJob>[];
  @override
  Future<Uint8List> generate(RenderJob job) async {
    requests.add(job);
    stdout.writeln('Worker ${job.voice} · ${job.rate}');
    return cpu.generate(job);
  }

  @override
  Future<void> release() => cpu.release();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('private native runtime, both languages, installed voices and SQLite cache', () async {
    final source = Directory(Platform.environment['SPEECH_SOURCE']!);
    final root = Directory(Platform.environment['SPEECH_TEST_HOME']!);
    await root.create(recursive: true);
    final player = SoftwareOutput(root);
    final worker = MeasuredWorker();
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.memory();
    await initServiceLocator(
      databaseOverride: db,
      installSpeech: (db) =>
          installLocalSpeech(db, root, source, output: player, worker: worker),
    );
    final provider = sl<VoiceProvider>();
    final storage = sl<VoiceStorage>();
    addTearDown(() async {
      await sl.reset();
      await db.close();
    });
    await storage.refresh();
    for (final v in storage.packs) {
      final clock = Stopwatch()..start();
      await storage.install(v.id);
      final saved = storage.packs.singleWhere((e) => e.id == v.id);
      stdout.writeln(
        '${saved.id} ${saved.status.name} · ${saved.installedBytes} bytes · ${clock.elapsedMilliseconds}ms',
      );
      expect(saved.status, PackStatus.installed);
    }
    final found = await provider.voices(refresh: true);
    expect(found.map((v) => v.id), containsAll(voices.map((v) => v.voice.id)));
    Future<void> say(
      VoiceLanguage language, {
      String? voice,
      double rate = 1,
    }) async {
      player.clock
        ..reset()
        ..start();
      await provider.speak(
        text: language == VoiceLanguage.english
            ? 'Open the small blue box.'
            : 'جعبهٔ آبیِ کوچک را باز کن.',
        language: language,
        style: VoiceStyle(id: voice, rate: rate),
      );
    }

    const en = VoiceLanguage.english, fa = VoiceLanguage.persian;
    (provider as SpeechLookahead).nextPhrase((
      text: 'جعبهٔ آبیِ کوچک را باز کن.',
      language: fa,
      style: const VoiceStyle(),
    ));
    await say(en);
    await say(fa);
    expect(worker.requests.map((e) => e.voice), ['tiny|maya', 'tiny|parisa']);
    await say(en);
    expect(worker.requests.length, 2);
    await say(fa, voice: 'tiny|mana');
    expect(worker.requests.last.voice, 'tiny|mana');
    await say(en, voice: 'sherpa|lj');
    await say(fa, voice: 'sherpa|amir');
    expect(worker.requests.map((r) => r.voice).toList().sublist(3), [
      'sherpa|lj',
      'sherpa|amir',
    ]);
    await say(en, rate: 1.3);
    expect(worker.requests.last.rate, 1.3);
    expect(storage.cachedBytes, greaterThan(0));
    stdout.writeln(
      'Cache ${storage.cachedBytes} bytes for ${worker.requests.length} generations and ${player.timings.length} playbacks',
    );
    // The verified Tiny frontend rejects unhandled numbers instead of
    // silently dropping a word. The real secondary should take this phrase.
    await storage.clearCache();
    expect(storage.cachedBytes, 0);
    for (final language in [en, fa]) {
      final before = worker.requests.length;
      player.clock
        ..reset()
        ..start();
      await provider.speak(
        text: language == en ? 'Open 2 boxes.' : '۲ کتاب دارم.',
        language: language,
        style: const VoiceStyle(),
      );
      expect(worker.requests.skip(before).map((r) => r.engine), [
        'tiny',
        'sherpa',
      ]);
      stdout.writeln(
        'Fallback ${language.code} Tiny-Ava → Sherpa · first WAV ${player.timings.last}ms',
      );
    }
    await say(fa);
    expect(worker.requests.last.voice, 'tiny|parisa');
    stdout.writeln('Recovered at next sentence boundary');
    await storage.clearCache();
    expect(storage.cachedBytes, 0);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
