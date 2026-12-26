import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/reader_word_status.dart';

/// Theme-configurable visual states for the interactive StoryReader.
///
/// Registered as a [ThemeExtension] on [AppTheme.darkTheme] so applications or
/// user reading themes can override colors via `ThemeData.copyWith(extensions:)`.
/// Colors are chosen for high contrast on dark surfaces and only use decoration
/// or text color (no font-size or padding changes) so status updates never shift
/// line metrics or scroll position.
final class StoryReaderTheme extends ThemeExtension<StoryReaderTheme> {
  const StoryReaderTheme({
    required this.knownColor,
    required this.unknownColor,
    required this.unknownBackground,
    required this.unknownUnderlineColor,
    required this.learningColor,
    required this.learningUnderlineColor,
    required this.ignoredColor,
    required this.playbackColor,
    required this.playbackBackground,
    required this.baseFontSize,
    required this.showUnknownUnderline,
  });

  const StoryReaderTheme.defaults({
    this.knownColor = AppColors.textPrimary,
    this.unknownColor = const Color(0xFF7DD3FC), // readable sky blue on navy
    this.unknownBackground = const Color(0x1A38BDF8), // subtle tint (10%)
    this.unknownUnderlineColor = const Color(0xFF38BDF8),
    this.learningColor = const Color(0xFFFDE047), // warm amber
    this.learningUnderlineColor = const Color(0xFFFBBF24),
    this.ignoredColor = const Color(0xFF94A3B8), // muted grey
    this.playbackColor = const Color(0xFF0B1026), // dark on bright gold pill
    this.playbackBackground = const Color(0xFFFBBF24),
    this.baseFontSize = 22.0,
    this.showUnknownUnderline = true,
  });

  final Color knownColor;
  final Color unknownColor;
  final Color unknownBackground;
  final Color unknownUnderlineColor;
  final Color learningColor;
  final Color learningUnderlineColor;
  final Color ignoredColor;
  final Color playbackColor;
  final Color playbackBackground;
  final double baseFontSize;
  final bool showUnknownUnderline;

  Color colorFor(ReaderWordStatus status) => switch (status) {
    ReaderWordStatus.known => knownColor,
    ReaderWordStatus.unknown => unknownColor,
    ReaderWordStatus.learning => learningColor,
    ReaderWordStatus.ignored => ignoredColor,
  };

  TextStyle styleFor(ReaderWordStatus status, {bool isPlayback = false}) {
    // Note: fontWeight and fontSize are intentionally left untouched so every
    // status transition has identical glyph metrics (no reflow, no scroll jump).
    if (isPlayback) {
      return TextStyle(
        color: playbackColor,
        backgroundColor: playbackBackground,
      );
    }
    return switch (status) {
      ReaderWordStatus.unknown => TextStyle(
        color: unknownColor,
        backgroundColor: unknownBackground,
        decoration: showUnknownUnderline
            ? TextDecoration.underline
            : TextDecoration.none,
        decorationColor: unknownUnderlineColor,
        decorationThickness: 1.4,
      ),
      ReaderWordStatus.learning => TextStyle(
        color: learningColor,
        decoration: TextDecoration.underline,
        decorationStyle: TextDecorationStyle.dotted,
        decorationColor: learningUnderlineColor,
        decorationThickness: 2.0,
      ),
      ReaderWordStatus.ignored => TextStyle(color: ignoredColor),
      ReaderWordStatus.known => TextStyle(color: knownColor),
    };
  }

  @override
  StoryReaderTheme copyWith({
    Color? knownColor,
    Color? unknownColor,
    Color? unknownBackground,
    Color? unknownUnderlineColor,
    Color? learningColor,
    Color? learningUnderlineColor,
    Color? ignoredColor,
    Color? playbackColor,
    Color? playbackBackground,
    double? baseFontSize,
    bool? showUnknownUnderline,
  }) {
    return StoryReaderTheme(
      knownColor: knownColor ?? this.knownColor,
      unknownColor: unknownColor ?? this.unknownColor,
      unknownBackground: unknownBackground ?? this.unknownBackground,
      unknownUnderlineColor:
          unknownUnderlineColor ?? this.unknownUnderlineColor,
      learningColor: learningColor ?? this.learningColor,
      learningUnderlineColor:
          learningUnderlineColor ?? this.learningUnderlineColor,
      ignoredColor: ignoredColor ?? this.ignoredColor,
      playbackColor: playbackColor ?? this.playbackColor,
      playbackBackground: playbackBackground ?? this.playbackBackground,
      baseFontSize: baseFontSize ?? this.baseFontSize,
      showUnknownUnderline: showUnknownUnderline ?? this.showUnknownUnderline,
    );
  }

  @override
  StoryReaderTheme lerp(ThemeExtension<StoryReaderTheme>? other, double t) {
    if (other is! StoryReaderTheme) return this;
    return StoryReaderTheme(
      knownColor: Color.lerp(knownColor, other.knownColor, t)!,
      unknownColor: Color.lerp(unknownColor, other.unknownColor, t)!,
      unknownBackground: Color.lerp(
        unknownBackground,
        other.unknownBackground,
        t,
      )!,
      unknownUnderlineColor: Color.lerp(
        unknownUnderlineColor,
        other.unknownUnderlineColor,
        t,
      )!,
      learningColor: Color.lerp(learningColor, other.learningColor, t)!,
      learningUnderlineColor: Color.lerp(
        learningUnderlineColor,
        other.learningUnderlineColor,
        t,
      )!,
      ignoredColor: Color.lerp(ignoredColor, other.ignoredColor, t)!,
      playbackColor: Color.lerp(playbackColor, other.playbackColor, t)!,
      playbackBackground: Color.lerp(
        playbackBackground,
        other.playbackBackground,
        t,
      )!,
      baseFontSize: baseFontSize + (other.baseFontSize - baseFontSize) * t,
      showUnknownUnderline: t < 0.5
          ? showUnknownUnderline
          : other.showUnknownUnderline,
    );
  }
}
