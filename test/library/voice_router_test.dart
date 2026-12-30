import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/services/tts/voice_provider.dart';
import 'package:lexicon_realms/core/services/tts/voice_router.dart';

class _Engine extends Fake implements VoiceProvider {
  int probes = 0;
  int stops = 0;
  final texts = <String>[];
  bool available = true;
  bool reportWord = false;
  VoiceLanguage? failure;
  Completer<void>? pending;
  @override
  Future<bool> supports(VoiceLanguage language) async {
    probes++;
    return available;
  }

  @override
  Future<void> speak({
    required String text,
    required VoiceLanguage language,
    required VoiceStyle style,
    WordBoundary? onWord,
  }) async {
    texts.add(text);
    if (reportWord) onWord?.call(0, 4);
    if (failure == language) throw VoiceFailure.failed;
    await pending?.future;
  }

  @override
  Future<void> stop() async {
    stops++;
    if (pending?.isCompleted == false) pending!.complete();
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  const en = VoiceLanguage.english;
  const fa = VoiceLanguage.persian;
  Future<void> read(VoiceRouter router, [VoiceLanguage lang = en]) =>
      router.speak(
        text: lang == en
            ? 'Open the small blue box.'
            : 'جعبهٔ آبیِ کوچک را باز کن.',
        language: lang,
        style: const VoiceStyle(),
      );
  test(
    'every availability combination picks only the first functional provider',
    () async {
      for (var mask = 0; mask < 16; mask++) {
        final engines = List.generate(
          4,
          (i) => _Engine()..available = (mask & (1 << i)) != 0,
        );
        final router = VoiceRouter(
          cached: engines[0],
          primary: engines[1],
          secondary: engines[2],
          native: engines[3],
        );
        if (mask == 0) {
          await expectLater(read(router), throwsA(VoiceFailure.unavailable));
        } else {
          await read(router);
          expect(
            engines.where((e) => e.texts.isNotEmpty).single,
            engines.firstWhere((e) => e.available),
          );
        }
        await router.dispose();
      }
    },
  );
  test(
    'bounded failure is language specific and recovery waits for a boundary',
    () async {
      var now = DateTime.utc(2026);
      final primary = _Engine()..failure = fa;
      final backup = _Engine();
      final router = VoiceRouter(
        primary: primary,
        native: backup,
        now: () => now,
      );
      addTearDown(router.dispose);
      await read(router, fa);
      await read(router, fa);
      await read(router);
      expect(backup.texts, hasLength(2));
      expect(primary.texts, hasLength(2));
      primary.failure = null;
      now = now.add(const Duration(minutes: 1));
      await read(router, fa);
      expect(primary.texts.last, 'جعبهٔ آبیِ کوچک را باز کن.');
    },
  );
  test(
    'a voice that already started a sentence cannot cause duplicate narration',
    () async {
      final first = _Engine()
        ..reportWord = true
        ..failure = en;
      final last = _Engine();
      final router = VoiceRouter(primary: first, native: last);
      addTearDown(router.dispose);
      await expectLater(read(router), throwsA(VoiceFailure.interrupted));
      expect(last.texts, isEmpty);
      expect(first.stops, 1);
    },
  );
  test(
    'install finishes after leaving settings without a stale no-voice cooldown',
    () async {
      final primary = _Engine()..available = false;
      final native = _Engine()..available = false;
      final router = VoiceRouter(primary: primary, native: native);
      addTearDown(router.dispose);
      expect(await router.supports(fa), isFalse);
      primary.available = true;
      expect(await router.supports(fa), isTrue);
      await read(router, fa);
      expect(primary.texts, hasLength(1));
    },
  );
  test('unsupported phrase is not a missing installed language', () async {
    final primary = _Engine()..failure = en;
    final router = VoiceRouter(
      primary: primary,
      native: _Engine()..available = false,
    );
    addTearDown(router.dispose);
    await expectLater(read(router), throwsA(VoiceFailure.failed));
  });
  test('a superseded request is stopped before changing languages', () async {
    final engine = _Engine()..pending = Completer<void>();
    final router = VoiceRouter(native: engine);
    addTearDown(router.dispose);
    final cancelled = expectLater(
      read(router),
      throwsA(VoiceFailure.cancelled),
    );
    await Future<void>.delayed(Duration.zero);
    await read(router, fa);
    await cancelled;
    expect(engine.stops, 1);
    expect(engine.texts, [
      'Open the small blue box.',
      'جعبهٔ آبیِ کوچک را باز کن.',
    ]);
  });
}
