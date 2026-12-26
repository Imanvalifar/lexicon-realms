import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/xp_progress_bar.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/domain/services/progression_domain_service.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class DailyQuestsCard extends StatelessWidget {
  const DailyQuestsCard({super.key, required this.profile});

  final PlayerProfile profile;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    const domainService = ProgressionDomainService();
    final quests = domainService.dailyQuestsFor(profile);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bolt_rounded, color: palette.gold),
              const SizedBox(width: 8),
              Text(
                context.l10n.dailyQuests,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final q in quests)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(q.emoji, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.l10n.questTitle(q.id),
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: q.isCompleted ? palette.success : palette.textPrimary,
                            decoration: q.isCompleted ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                      Text(
                        '${q.progress}/${q.target}',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          color: palette.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  XpProgressBar(
                    progress: q.ratio,
                    height: 8,
                    color: q.isCompleted ? palette.success : palette.accent,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
