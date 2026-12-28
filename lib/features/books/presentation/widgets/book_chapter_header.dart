import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/book_models.dart';

class BookChapterHeader extends StatelessWidget {
  const BookChapterHeader({
    super.key,
    required this.book,
    required this.chapterNumber,
    required this.l10n,
  });

  final MatchedBook book;
  final int chapterNumber;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final ch = book.chapters
        .where((c) => c.number == chapterNumber)
        .firstOrNull;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.booksChapterLabel(chapterNumber),
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          if (ch != null && ch.title.isNotEmpty)
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                ch.title,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          if (ch?.readerLine.isNotEmpty ?? false)
            Text(
              '${l10n.booksReader}: ${ch!.readerLine}',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          if (book.editionWarning != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${l10n.booksEditionWarning}: ${book.editionWarning}',
                style: const TextStyle(fontSize: 11.5, color: AppColors.gold),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
