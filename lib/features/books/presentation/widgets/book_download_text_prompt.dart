import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/book_models.dart';

class BookDownloadTextPrompt extends StatelessWidget {
  const BookDownloadTextPrompt({
    super.key,
    required this.book,
    required this.downloading,
    required this.progress,
    required this.onDownload,
    required this.l10n,
  });

  final MatchedBook book;
  final bool downloading;
  final double progress;
  final VoidCallback onDownload;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.menu_book_rounded,
              size: 64,
              color: AppColors.accent,
            ),
            const SizedBox(height: 16),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                book.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(book.authorLine, textAlign: TextAlign.center),
            if (book.legal.reader.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '${l10n.booksReader}: ${book.legal.reader}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                if (book.gutenbergId != null)
                  _pill(
                    '${l10n.booksSourceGutenberg} #${book.gutenbergId}',
                    AppColors.success,
                  ),
                if (book.librivoxId != null)
                  _pill(
                    '${l10n.booksSourceLibrivox} #${book.librivoxId}',
                    AppColors.primary,
                  ),
                if (book.matchedByTextSource)
                  _pill(l10n.booksMatchedBySource, AppColors.accent),
                _pill(
                  book.legal.licenseVerificationStatus.label,
                  AppColors.gold,
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (downloading)
              LinearProgressIndicator(value: progress > 0 ? progress : null),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: downloading ? null : onDownload,
              icon: const Icon(Icons.cloud_download_rounded),
              label: Text(l10n.booksDownloadText),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color),
    ),
  );
}
