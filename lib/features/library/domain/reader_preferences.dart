import '../../../core/services/tts/voice_provider.dart';

enum ReadingMode { english, persian, bilingual }

enum ReadingExperience { world, junior, teen, classic }

class ReaderPreferences {
  const ReaderPreferences({
    this.experience = ReadingExperience.world,
    this.language = ReadingMode.english,
    this.english = const VoiceStyle(),
    this.persian = const VoiceStyle(),
    this.pauseMs = 800,
    this.sentencePauseMs = 0,
    this.persianFirst = false,
    this.scale = 1,
    this.lineHeight = 1.65,
    this.highlightWords = true,
    this.recordingRate = 1,
  });
  final ReadingExperience experience;
  final ReadingMode language;
  final VoiceStyle english;
  final VoiceStyle persian;
  final int pauseMs;
  final int sentencePauseMs;
  final bool persianFirst;
  final double scale;
  final double lineHeight;
  final bool highlightWords;
  final double recordingRate;

  VoiceStyle voice(VoiceLanguage language) =>
      language == VoiceLanguage.english ? english : persian;

  ReaderPreferences copyWith({
    ReadingExperience? experience,
    ReadingMode? language,
    VoiceStyle? english,
    VoiceStyle? persian,
    int? pauseMs,
    int? sentencePauseMs,
    bool? persianFirst,
    double? scale,
    double? lineHeight,
    bool? highlightWords,
    double? recordingRate,
  }) => ReaderPreferences(
    experience: experience ?? this.experience,
    language: language ?? this.language,
    english: english ?? this.english,
    persian: persian ?? this.persian,
    pauseMs: pauseMs ?? this.pauseMs,
    sentencePauseMs: sentencePauseMs ?? this.sentencePauseMs,
    persianFirst: persianFirst ?? this.persianFirst,
    scale: scale ?? this.scale,
    lineHeight: lineHeight ?? this.lineHeight,
    highlightWords: highlightWords ?? this.highlightWords,
    recordingRate: recordingRate ?? this.recordingRate,
  );

  Map<String, Object> toJson() => {
    'experience': experience.name,
    'language': language.name,
    'en': english.toJson(),
    'fa': persian.toJson(),
    'pauseMs': pauseMs,
    'sentencePauseMs': sentencePauseMs,
    'persianFirst': persianFirst,
    'scale': scale,
    'lineHeight': lineHeight,
    'highlight': highlightWords,
    'recordingRate': recordingRate,
  };

  factory ReaderPreferences.fromJson(Map<String, dynamic> data) {
    double number(String key, double fallback) =>
        (data[key] as num?)?.toDouble() ?? fallback;
    return ReaderPreferences(
      experience: ReadingExperience.values.firstWhere(
        (e) => e.name == data['experience'],
        orElse: () => ReadingExperience.world,
      ),
      language: ReadingMode.values.firstWhere(
        (e) => e.name == data['language'],
        orElse: () => ReadingMode.english,
      ),
      english: VoiceStyle.fromJson(data['en'] as Map<String, dynamic>? ?? {}),
      persian: VoiceStyle.fromJson(data['fa'] as Map<String, dynamic>? ?? {}),
      sentencePauseMs: number('sentencePauseMs', 0).round().clamp(0, 5000),
      persianFirst: data['persianFirst'] == true,
      pauseMs: number('pauseMs', 800).round().clamp(0, 5000),
      scale: number('scale', 1).clamp(.8, 1.6),
      lineHeight: number('lineHeight', 1.65).clamp(1.3, 2.1),
      highlightWords: data['highlight'] as bool? ?? true,
      recordingRate: number('recordingRate', 1).clamp(.5, 2.0),
    );
  }
}
