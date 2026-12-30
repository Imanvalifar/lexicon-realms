import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/services/ambient_music.dart';

class _Loop extends Fake implements AudioPlayer {
  final events = <String>[];
  final preparing = Completer<void>();
  Completer<void>? loading;
  @override
  Future<void> setSource(Source source) async {
    events.add('prepare');
    preparing.complete();
    await loading?.future;
  }

  @override
  Future<void> setVolume(double volume) async {}
  @override
  Future<void> setReleaseMode(ReleaseMode mode) async {
    expect(mode, ReleaseMode.loop);
  }

  @override
  Future<void> resume() async => events.add('play');
  @override
  Future<void> stop() async => events.add('stop');
  @override
  Future<void> dispose() async => events.add('dispose');
}

void main() {
  testWidgets(
    'shade, background, game pause, book and preference gates compose',
    (tester) async {
      final loop = _Loop();
      final music = AmbientMusic(loop);
      void lifecycle(AppLifecycleState state) =>
          tester.binding.handleAppLifecycleStateChanged(state);
      lifecycle(AppLifecycleState.resumed);
      await music.request(true);
      lifecycle(AppLifecycleState.inactive);
      await tester.pump();
      expect(loop.events, ['prepare', 'play', 'stop']);
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.paused);
      await music.block(MusicBlock.gamePaused, blocked: true);
      lifecycle(AppLifecycleState.resumed);
      await music.block(MusicBlock.narration, blocked: true);
      await music.block(MusicBlock.gamePaused, blocked: false);
      expect(loop.events.last, 'stop');
      await music.block(MusicBlock.narration, blocked: false);
      lifecycle(AppLifecycleState.resumed);
      await tester.pump();
      expect(loop.events, ['prepare', 'play', 'stop', 'play']);
      lifecycle(AppLifecycleState.detached);
      await tester.pump();
      expect(loop.events.last, 'stop');
      await music.request(false);
      lifecycle(AppLifecycleState.resumed);
      await music.block(MusicBlock.narration, blocked: false);
      await tester.pump();
      expect(loop.events.last, 'stop');
      await music.dispose();
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.resumed);
      await tester.pump();
      expect(loop.events.last, 'dispose');
    },
  );

  testWidgets(
    'late source, rapid foreground changes and stop cannot restart a loop',
    (tester) async {
      final loop = _Loop()..loading = Completer<void>();
      final music = AmbientMusic(loop);
      void lifecycle(AppLifecycleState state) =>
          tester.binding.handleAppLifecycleStateChanged(state);
      lifecycle(AppLifecycleState.resumed);
      final preparing = music.request(true);
      await loop.preparing.future;
      lifecycle(AppLifecycleState.inactive);
      loop.loading!.complete();
      await preparing;
      expect(loop.events, ['prepare']);
      lifecycle(AppLifecycleState.resumed);
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.resumed);
      await tester.pump();
      expect(loop.events, ['prepare', 'play']);
      await music.request(false);
      await music.block(MusicBlock.narration, blocked: true);
      await music.block(MusicBlock.narration, blocked: false);
      lifecycle(AppLifecycleState.paused);
      lifecycle(AppLifecycleState.resumed);
      await tester.pump();
      expect(loop.events, ['prepare', 'play', 'stop']);
      await music.dispose();
    },
  );
}
