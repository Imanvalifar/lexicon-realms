enum VoiceLanguage {
  english('en', 'en-US'),
  persian('fa', 'fa-IR');

  const VoiceLanguage(this.code, this.locale);
  final String code;
  final String locale;
  bool matches(String locale) =>
      locale.toLowerCase().split(RegExp(r'[-_]')).first == code;
}

class Voice {
  const Voice({
    required this.id,
    required this.name,
    required this.locale,
    this.requiresNetwork,
  });
  final String id;
  final String name;
  final String locale;
  final bool? requiresNetwork;
}

class VoiceStyle {
  const VoiceStyle({this.id, this.rate = 1, this.pitch = 1});
  final String? id;
  final double rate;
  final double pitch;
  VoiceStyle withVoice(String? key) =>
      VoiceStyle(id: key, rate: rate, pitch: pitch);
  VoiceStyle tune({double? rate, double? pitch}) =>
      VoiceStyle(id: id, rate: rate ?? this.rate, pitch: pitch ?? this.pitch);
  Map<String, Object?> toJson() => {'id': id, 'rate': rate, 'pitch': pitch};
  factory VoiceStyle.fromJson(Map<String, dynamic> json) => VoiceStyle(
    id: json['id'] as String?,
    rate: ((json['rate'] as num?)?.toDouble() ?? 1.0).clamp(.5, 2.0),
    pitch: ((json['pitch'] as num?)?.toDouble() ?? 1.0).clamp(.5, 2.0),
  );
}

class VoiceCapabilities {
  const VoiceCapabilities({
    this.selection = false,
    this.rate = false,
    this.pitch = false,
    this.boundaries = false,
  });
  final bool selection;
  final bool rate;
  final bool pitch;
  final bool boundaries;
}

enum VoiceFailure implements Exception {
  unavailable,
  missing,
  cancelled,
  failed,

  /// This sentence has no cached clip or cannot be normalized by this engine.
  miss,

  /// Audio already started. Do not replay the sentence with a second narrator.
  interrupted,
  disabled,
}

typedef SpeechRequest = ({
  String text,
  VoiceLanguage language,
  VoiceStyle style,
});

/// One-shot acknowledgement of decoder progress or a native start event.
/// Generation and source preparation alone are not playback.
abstract interface class SpeechStart {
  void onNextStart(void Function() callback);
}

/// One phrase ahead at most. Workers only start this after current audio begins.
abstract interface class SpeechLookahead {
  void nextPhrase(SpeechRequest? request);
}

typedef WordBoundary = void Function(int start, int end);

/// One utterance per provider. Progress uses UTF-16 offsets into the exact
/// input. Implementations complete speak on finish, failure or cancellation.
abstract interface class VoiceProvider {
  String get id;
  VoiceCapabilities get capabilities;
  Future<List<Voice>> voices({bool refresh = false});
  Future<bool> supports(VoiceLanguage language);
  Future<void> speak({
    required String text,
    required VoiceLanguage language,
    required VoiceStyle style,
    WordBoundary? onWord,
  });
  Future<void> stop();
  Future<void> dispose();
}
