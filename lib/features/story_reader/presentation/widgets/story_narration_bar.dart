import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/library/domain/reader_preferences.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/reader_preferences_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reading_theme.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class StoryNarrationBar extends StatelessWidget {
  const StoryNarrationBar({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Wrap(
      spacing: 5,
      children: [
        for (final pair in [
          (ReadingMode.english, l.libraryEnglish),
          (ReadingMode.persian, l.libraryPersian),
          (ReadingMode.bilingual, l.libraryBilingual),
        ])
          ReadingChoice(
            pair.$2,
            selected: context.reader.language == pair.$1,
            onTap: () {
              final prefs = sl<ReaderPreferencesCubit>();
              prefs.update(prefs.state.copyWith(language: pair.$1)).catchError((
                Object _,
              ) {
                if (context.mounted) {
                  context.notice(l.libraryStorageError);
                }
              });
            },
          ),
      ],
    );
  }
}
