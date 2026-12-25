import 'narration_player.dart';
import 'narration_player_web.dart'
    if (dart.library.io) 'narration_player_native.dart'
    as impl;

/// Creates the best narration player for the current platform: native
/// `audioplayers` on mobile/desktop, a plain `<audio>` element on web.
NarrationPlayer createNarrationPlayer() => impl.createPlatformNarrationPlayer();
