import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/catalog_record.dart';
import 'reading_theme.dart';

class CatalogResults extends StatelessWidget {
  const CatalogResults(this.entries, {super.key});
  final List<CatalogRecord> entries;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text(l.libraryOtherEditions, style: context.heading(18)),
        const SizedBox(height: 4),
        Text(l.libraryCatalogOnly, style: context.bodyCopy(14)),
        for (final hit in entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.library_books_outlined, color: context.muted),
            title: Text(
              hit.title,
              textDirection: TextDirection.ltr,
              style: context.heading(16),
            ),
            subtitle: Text(
              hit.author,
              textDirection: TextDirection.ltr,
              style: context.bodyCopy(14),
            ),
            trailing: IconButton(
              tooltip: l.libraryCredits,
              icon: Icon(Icons.info_outline_rounded, color: context.muted),
              onPressed: () => showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: Text(l.libraryCredits),
                  scrollable: true,
                  content: SelectableText(
                    '${hit.title}\n${hit.author}\n\nLibriVox · Internet Archive\nhttps://archive.org/details/${hit.archiveId}\n${hit.notice}',
                    textDirection: TextDirection.ltr,
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: Text(l.libraryClose),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
