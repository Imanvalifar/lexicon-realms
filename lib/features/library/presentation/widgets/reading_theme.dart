import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/library_item.dart';
import '../../domain/reader_preferences.dart';
import '../cubit/reader_preferences_cubit.dart';

/// A route can be opened from the library, the mini player or Settings.
/// Keep changes to the reading experience local to these surfaces.
class ReadingTheme extends StatelessWidget {
  const ReadingTheme({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!sl.isRegistered<ReaderPreferencesCubit>()) return child;
    return BlocBuilder<ReaderPreferencesCubit, ReaderPreferences>(
      bloc: sl<ReaderPreferencesCubit>(),
      builder: (context, value) => _Style(prefs: value, child: child),
    );
  }
}

class _Style extends InheritedWidget {
  const _Style({required this.prefs, required super.child});
  final ReaderPreferences prefs;
  @override
  bool updateShouldNotify(_Style oldWidget) => prefs != oldWidget.prefs;
}

extension ReadingDesign on BuildContext {
  ReaderPreferences get reader =>
      dependOnInheritedWidgetOfExactType<_Style>()?.prefs ??
      const ReaderPreferences();
  bool get junior => switch (reader.experience) {
    ReadingExperience.world => !worldPalette.mode.isAdult,
    ReadingExperience.junior => true,
    _ => false,
  };
  bool get darkPaper => worldPalette.isDark;
  Color get paper => darkPaper
      ? const Color(0xFF101525)
      : junior
      ? const Color(0xFFFFFAED)
      : const Color(0xFFFAF8F4);
  Color get panel => darkPaper ? const Color(0xFF202A40) : Colors.white;
  Color get ink =>
      darkPaper ? const Color(0xFFF8F4EA) : const Color(0xFF18243B);
  Color get muted =>
      darkPaper ? const Color(0xFFB8C4D9) : const Color(0xFF536178);
  Color get tint => junior ? const Color(0xFF88E7D1) : const Color(0xFFFFCE82);
  Color get accent => darkPaper
      ? tint
      : junior
      ? const Color(0xFF006958)
      : const Color(0xFF8B4B0D);
  double get target => junior ? 56 : 48;
  Duration get motion => MediaQuery.disableAnimationsOf(this)
      ? Duration.zero
      : const Duration(milliseconds: 210);
  String get face => junior
      ? 'Fredoka'
      : reader.experience == ReadingExperience.teen
      ? 'Nunito'
      : 'Literata';

  TextStyle heading(double size, {Color? color}) => TextStyle(
    fontFamily: face,
    fontFamilyFallback: const ['Vazirmatn', 'Nunito'],
    height: 1.27,
    fontWeight: FontWeight.w700,
    fontSize: size + (junior ? 1 : 0),
    color: color ?? ink,
  );
  TextStyle bodyCopy([
    double size = 15,
    Color? color,
    FontWeight weight = FontWeight.w600,
  ]) => TextStyle(
    fontFamily: 'Nunito',
    fontFamilyFallback: const ['Vazirmatn'],
    height: 1.4,
    fontWeight: weight,
    fontSize: size + (junior ? 1 : 0),
    color: color ?? muted,
  );
  TextStyle prose({bool persian = false}) => TextStyle(
    fontFamily: persian ? 'Vazirmatn' : face,
    fontFamilyFallback: const ['Vazirmatn', 'Nunito'],
    fontSize: (junior ? 23 : 20) * reader.scale,
    height: reader.lineHeight,
    fontWeight: junior ? FontWeight.w500 : FontWeight.w400,
    color: ink,
  );
  void notice(String message) {
    final bus = ScaffoldMessenger.maybeOf(this);
    bus?.hideCurrentSnackBar();
    bus?.showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  String labelFor(String genre) => switch (genre) {
    'nature' => l10n.libraryNature,
    'everyday' => l10n.libraryEveryday,
    'folktales' => l10n.libraryFolktales,
    'life' => l10n.libraryLives,
    'illustrated' => l10n.libraryIllustrated,
    _ => genre,
  };
  String levelOf(LibraryItem item) {
    final level = int.tryParse(item.level.replaceFirst('Level ', ''));
    return level == null ? item.level : l10n.libraryLevel(level);
  }

  String partLabel(LibraryItem item, int number) => item.story != null
      ? l10n.librarySection(number + 1)
      : l10n.booksChapterLabel(number);
}

String clockLabel(int milliseconds) {
  final t = Duration(milliseconds: milliseconds);
  String pair(int n) => n.toString().padLeft(2, '0');
  return t.inHours == 0
      ? '${t.inMinutes}:${pair(t.inSeconds % 60)}'
      : '${t.inHours}:${pair(t.inMinutes % 60)}:${pair(t.inSeconds % 60)}';
}

String fileSize(int bytes) => bytes < 1024
    ? '$bytes B'
    : bytes < 1048576
    ? '${(bytes / 1024).toStringAsFixed(1)} KB'
    : '${(bytes / 1048576).toStringAsFixed(1)} MB';

class ReadingButton extends StatelessWidget {
  const ReadingButton(
    this.label,
    this.icon, {
    required this.onPressed,
    this.primary = false,
    super.key,
  });
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool primary;
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      visualDensity: VisualDensity.standard,
      backgroundColor: primary
          ? context.tint
          : context.ink.withValues(alpha: .08),
      foregroundColor: primary ? const Color(0xFF12203A) : context.ink,
      textStyle: context.bodyCopy(15, null, FontWeight.w800),
      minimumSize: Size(48, context.target),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.junior ? 22 : 15),
      ),
    ),
    onPressed: onPressed,
    icon: Icon(icon, size: context.junior ? 26 : 21),
    label: Text(label, textAlign: TextAlign.center),
  );
}

class ReadingChoice extends StatelessWidget {
  const ReadingChoice(
    this.label, {
    required this.selected,
    required this.onTap,
    this.icon,
    super.key,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFF162035) : context.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: context.target),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: AnimatedContainer(
              duration: context.motion,
              decoration: BoxDecoration(
                color: selected
                    ? context.tint
                    : context.ink.withValues(alpha: .07),
                borderRadius: BorderRadius.circular(22),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: color),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: context.bodyCopy(14, color, FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ReadingBar extends StatelessWidget implements PreferredSizeWidget {
  const ReadingBar(
    this.title, {
    this.actions = const [],
    this.leading,
    super.key,
  });
  final String title;
  final List<Widget> actions;
  final Widget? leading;
  @override
  Size get preferredSize => const Size.fromHeight(62);
  @override
  Widget build(BuildContext context) => AppBar(
    toolbarHeight: 62,
    leading: leading,
    foregroundColor: context.ink,
    backgroundColor: context.paper,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    actions: actions,
    title:
        (actions.length >= 3 && MediaQuery.sizeOf(context).width < 380) ||
            MediaQuery.textScalerOf(context).scale(16) > 24 &&
                MediaQuery.sizeOf(context).width < 480
        ? Semantics(label: title, header: true)
        : Text(
            title,
            style: context.bodyCopy(16, context.ink, FontWeight.w800),
            maxLines: 2,
          ),
  );
}

class ReadingProgress extends StatelessWidget {
  const ReadingProgress(this.value, this.label, {super.key});
  final double value;
  final String label;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '$label   ${(value * 100).round()}%',
        style: context.bodyCopy(13, context.accent, FontWeight.w800),
      ),
      const SizedBox(height: 5),
      LinearProgressIndicator(
        value: value,
        borderRadius: BorderRadius.circular(6),
        minHeight: 5,
        backgroundColor: context.ink.withValues(alpha: .12),
        color: context.accent,
        semanticsLabel: label,
      ),
    ],
  );
}
