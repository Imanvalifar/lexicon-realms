import 'package:lexicon_realms/features/library/domain/library_item.dart';
import 'package:lexicon_realms/features/library/presentation/library_actions.dart';
import 'package:lexicon_realms/features/library/presentation/pages/details_page.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class StoryAttributionFooter extends StatelessWidget {
  const StoryAttributionFooter(this.item, {super.key});
  final LibraryItem item;
  @override
  Widget build(BuildContext context) => TextButton.icon(
    icon: const Icon(Icons.info_outline_rounded),
    label: Text(context.l10n.libraryCredits),
    onPressed: () => showReadingRoute(context, EditionCredits(item)),
  );
}
