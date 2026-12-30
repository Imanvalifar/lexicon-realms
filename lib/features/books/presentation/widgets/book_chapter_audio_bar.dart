import 'package:lexicon_realms/features/library/domain/library_item.dart';
import 'package:lexicon_realms/features/library/domain/reading_position.dart';
import 'package:lexicon_realms/features/library/presentation/library_actions.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reading_theme.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class BookChapterAudioBar extends StatelessWidget {
  const BookChapterAudioBar({
    super.key,
    required this.item,
    required this.index,
    required this.onChanged,
    required this.onFinish,
  });
  final LibraryItem item;
  final int index;
  final ValueChanged<int> onChanged;
  final VoidCallback onFinish;
  @override
  Widget build(BuildContext context) {
    final chapters = item.chapters;
    final l = context.l10n;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 9,
      children: [
        if (index > 0)
          ReadingButton(
            l.libraryPrevious,
            Icons.arrow_back_rounded,
            onPressed: () => onChanged(chapters[index - 1].number),
          ),
        ReadingButton(
          l.listen,
          Icons.headphones_rounded,
          onPressed: () => listenItem(
            context,
            item,
            part: chapters[index].number,
            expand: false,
            mode: NarrationMode.english,
          ),
        ),
        if (index + 1 < chapters.length)
          ReadingButton(
            l.libraryNext,
            Icons.arrow_forward_rounded,
            primary: true,
            onPressed: () => onChanged(chapters[index + 1].number),
          )
        else
          ReadingButton(
            l.libraryFinish,
            Icons.check_rounded,
            primary: true,
            onPressed: onFinish,
          ),
      ],
    );
  }
}
