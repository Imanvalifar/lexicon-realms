import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/story_reader/data/services/narration_player.dart';

/// The real catalog and RecordingTransport supply the approved clip. No
/// speaker or Android MediaSession is available in the Flutter test engine.
class TestClipDecoder extends Fake implements NarrationPlayer, ClipPlayback {
  final positions = StreamController<Duration>.broadcast();
  final clips = <(int, Duration)>[];
  int get starts => clips.length;
  @override
  Stream<Duration> get onPosition => positions.stream;
  @override
  Stream<bool> get onPlaying => const Stream.empty();
  @override
  Stream<void> get onComplete => const Stream.empty();
  @override
  Future<void> playClip(Uint8List bytes, Duration position, double rate) async {
    clips.add((bytes.length, position));
  }

  @override
  Future<void> pause() async {}
  @override
  Future<void> resume() async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> seek(Duration position) async {}
  @override
  Future<void> dispose() => positions.close();
}
