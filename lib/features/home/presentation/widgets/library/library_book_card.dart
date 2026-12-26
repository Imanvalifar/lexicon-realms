import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/features/books/domain/entities/book_models.dart';
import 'package:material_ui/material_ui.dart';

class LibraryBookCard extends StatelessWidget {
  const LibraryBookCard({
    super.key,
    required this.book,
    required this.isBusy,
    required this.progress,
    required this.onOpen,
    required this.onDownload,
  });

  final MatchedBook book;
  final bool isBusy;
  final double? progress;
  final VoidCallback onOpen;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final downloaded = book.textDownloaded;
    final hasAudio = book.librivoxId != null || book.chapters.isNotEmpty;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      borderColor: downloaded ? palette.gold.withValues(alpha: 0.45) : palette.borderSubtle,
      onTap: downloaded ? onOpen : onDownload,
      child: Row(
        children: [
          Container(
            width: 58,
            height: 74,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [palette.gold, const Color(0xFFD97706)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.menu_book_rounded, color: Colors.white, size: 28),
                SizedBox(height: 4),
                Text(
                  'CLASSIC',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: palette.gold.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'CLASSIC BOOK',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: palette.gold,
                        ),
                      ),
                    ),
                    if (hasAudio) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.headphones_rounded, size: 15, color: palette.accent),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                Text(
                  book.authorLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: palette.textSecondary,
                  ),
                ),
                if (isBusy && progress != null) ...[
                  const SizedBox(height: 6),
                  LinearProgressIndicator(value: progress),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: isBusy ? null : (downloaded ? onOpen : onDownload),
            icon: isBusy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                : Icon(
                    downloaded
                        ? Icons.play_circle_fill_rounded
                        : Icons.cloud_download_rounded,
                    color: downloaded ? palette.success : palette.gold,
                    size: 30,
                  ),
          ),
        ],
      ),
    );
  }
}
