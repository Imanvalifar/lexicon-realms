import 'package:lexicon_realms/features/library/domain/library_item.dart';
import 'package:lexicon_realms/features/library/domain/reader_preferences.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reading_theme.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class BookChapterHeader extends StatelessWidget {
  const BookChapterHeader({
    super.key,
    required this.item,
    required this.chapterNumber,
    required this.onChanged,
  });
  final LibraryItem item;
  final int chapterNumber;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) {
    final chapters = item.chapters;
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.title,
            style: context.heading(23),
            textDirection: TextDirection.ltr,
          ),
          DropdownButton<int>(
            isExpanded: true,
            itemHeight: null,
            value: chapterNumber,
            dropdownColor: context.panel,
            style: context.bodyCopy(16, context.accent),
            items: [
              for (final ch in chapters)
                DropdownMenuItem(
                  value: ch.number,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(ch.textTitle ?? l.booksChapterLabel(ch.number)),
                  ),
                ),
            ],
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
          Text(
            context.reader.language == ReadingMode.english
                ? l.libraryWordHint
                : l.libraryNoTranslation,
            style: context.bodyCopy(14),
          ),
        ],
      ),
    );
  }
}
