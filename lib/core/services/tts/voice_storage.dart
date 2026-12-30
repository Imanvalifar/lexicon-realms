import 'package:flutter/foundation.dart';

import 'voice_provider.dart';

enum PackStatus {
  available,
  installing,
  installed,
  interrupted,
  damaged,
  lowSpace,
  failed,
}

typedef PackInfo = ({
  String id,
  String title,
  String version,
  int bytes,
  int installedBytes,
  int received,
  PackStatus status,
});

/// Only registered when this build has a verified local engine and pack source.
abstract class VoiceStorage extends ChangeNotifier {
  List<PackInfo> get packs;
  int get limitMiB;
  int get cachedBytes;
  Future<void> refresh();
  Future<void> install(String id);
  void cancel(String id);
  Future<void> remove(String id);
  Future<void> setLimit(int mebibytes);
  Future<void> clearCache();
}

/// Composition point for native-only speech builds. No native imports on web.
class OfflineSpeech {
  const OfflineSpeech({
    required this.primary,
    this.secondary,
    required this.cache,
    required this.storage,
  });
  final VoiceProvider primary;
  final VoiceProvider? secondary;
  final VoiceProvider cache;
  final VoiceStorage storage;
}
