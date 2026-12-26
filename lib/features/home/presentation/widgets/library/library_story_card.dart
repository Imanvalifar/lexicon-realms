import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/features/story_reader/domain/entities/story_models.dart';
import 'package:material_ui/material_ui.dart';

class LibraryStoryCard extends StatelessWidget {
  const LibraryStoryCard({
    super.key,
    required this.story,
    required this.isDownloaded,
    required this.isBusy,
    required this.progress,
    required this.onOpen,
    required this.onDownload,
  });

  final StorySummary story;
  final bool isDownloaded;
  final bool isBusy;
  final double? progress;
  final VoidCallback onOpen;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final accent = story.level == 'A1' || story.level == 'A2'
        ? palette.success
        : palette.primary;
    final hasAudio = story.sectionAudioBundled || story.audioDownloaded;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      borderColor: isDownloaded ? accent.withValues(alpha: 0.45) : palette.borderSubtle,
      onTap: isDownloaded ? onOpen : onDownload,
      child: Row(
        children: [
          Container(
            width: 58,
            height: 74,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent, palette.accent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 26),
                const SizedBox(height: 4),
                Text(
                  story.level,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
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
                        color: accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'ILLUSTRATED STORY',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: accent,
                        ),
                      ),
                    ),
                    if (hasAudio) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.headphones_rounded, size: 15, color: palette.gold),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  story.title,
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
                  '${story.author} • ${story.sectionCount} pages',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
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
            onPressed: isBusy ? null : (isDownloaded ? onOpen : onDownload),
            icon: isBusy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                : Icon(
                    isDownloaded
                        ? Icons.play_circle_fill_rounded
                        : Icons.cloud_download_rounded,
                    color: isDownloaded ? palette.success : palette.accent,
                    size: 30,
                  ),
          ),
        ],
      ),
    );
  }
}
