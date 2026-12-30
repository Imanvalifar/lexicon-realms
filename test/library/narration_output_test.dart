import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/services/narration_audio.dart';
import 'package:lexicon_realms/core/services/tts/voice_provider.dart';
import 'package:lexicon_realms/features/library/data/speech/local_speech.dart';
import 'package:lexicon_realms/features/library/data/speech/spoken_numbers.dart';
import 'package:mocktail/mocktail.dart';

class _Player extends Mock implements AudioPlayer {}

void main() {
  test(
    'Agostino quantities reach the speech frontend without losing words',
    () {
      expect(spokenNumbers('I am 51 years old.'), 'I am fifty one years old.');
      expect(
        spokenNumbers('40€ per day, 60€ if lucky.'),
        'forty euros per day, sixty euros if lucky.',
      );
      expect(spokenNumbers('a 25-year-old'), 'a twenty five year old');
      expect(spokenNumbers('۴۰ یورو و ۶۰ یورو'), 'چهل یورو و شصت یورو');
      expect(spokenNumbers('I am talking.'), 'I am talking.');
      expect(spokenNumbers('3.14 20/01 51st 007'), '3.14 20/01 51st 007');
    },
  );
  test('Android decoder and tap sounds leave focus with the session', () {
    expect(NarrationAudio.speech.audioFocus, AndroidAudioFocus.none);
    expect(NarrationAudio.effect.audioFocus, AndroidAudioFocus.none);
  });
  setUpAll(() {
    registerFallbackValue(BytesSource(Uint8List(0)));
  });
  for (final failure in [false, true]) {
    test('a prepared decoder is not playback, failure=$failure', () async {
      final p = _Player();
      final pos = StreamController<Duration>();
      final done = StreamController<void>();
      when(() => p.onPositionChanged).thenAnswer((_) => pos.stream);
      when(() => p.onPlayerComplete).thenAnswer((_) => done.stream);
      when(() => p.play(any(), ctx: any(named: 'ctx')))
          .thenAnswer((_) async {});
      final output = WavOutput(player: p);
      var started = 0;
      final pending = output.play(Uint8List(1), () => started++);
      await Future<void>.delayed(Duration.zero);
      expect(started, 0);
      if (failure) {
        final check = expectLater(pending, throwsA(VoiceFailure.failed));
        done.addError(StateError('decoder rejected source'));
        await check;
        expect(started, 0);
      } else {
        pos
          ..add(Duration.zero)
          ..add(const Duration(milliseconds: 75))
          ..add(const Duration(milliseconds: 140));
        await Future<void>.delayed(Duration.zero);
        expect(started, 1);
        done.add(null);
        await pending;
      }
      await pos.close();
      await done.close();
    });
  }
}
