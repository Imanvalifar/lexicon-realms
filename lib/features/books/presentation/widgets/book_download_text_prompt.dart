import 'package:lexicon_realms/features/library/domain/library_item.dart';
import 'package:lexicon_realms/features/library/presentation/library_actions.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reading_theme.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class BookDownloadTextPrompt extends StatelessWidget {
  const BookDownloadTextPrompt(this.item, {super.key});
  final LibraryItem item;
  @override
  Widget build(BuildContext context) => Center(
    child: ReadingButton(
      context.l10n.libraryOpen,
      Icons.menu_book_rounded,
      onPressed: () => viewDetails(context, item),
    ),
  );
}
