import 'url_audio_player_web.dart' if (dart.library.io) 'url_audio_player_io.dart'
    as impl;

/// Streams an MP3 URL directly without requiring CORS headers. Returns false
/// if playback could not start (caller falls back to speech synthesis).
Future<bool> playUrlAudioDirect(String url) => impl.playUrlAudioDirect(url);
