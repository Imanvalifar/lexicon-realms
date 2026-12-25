import 'package:flutter/material.dart';
import 'package:lexicon_realms/app/theme/mode_visuals.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/realm.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/features/session/presentation/navigation/session_launcher.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

class ContinueAdventureCard extends StatelessWidget {
  const ContinueAdventureCard({
    super.key,
    required this.stages,
    required this.realms,
    required this.profile,
  });

  final List<Stage> stages;
  final List<Realm> realms;
  final PlayerProfile profile;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    const policy = StageUnlockPolicy();
    final recommended = stages.isEmpty
        ? null
        : policy.recommendedNextStage(realms, stages, profile);

    if (recommended == null) {
      return GlassCard(
        child: Text(
          context.l10n.loadingAdventure,
          style: TextStyle(fontFamily: 'Nunito', color: palette.textSecondary),
        ),
      );
    }

    final realmMatches = realms.where((r) => r.id == recommended.realmId).toList();
    final realmEmoji = realmMatches.isNotEmpty ? realmMatches.first.emoji : '🗺️';
    final realmName = realmMatches.isNotEmpty
        ? context.l10n.realmName(realmMatches.first.id, fallback: realmMatches.first.name)
        : recommended.realmId;

    return GlassCard(
      borderColor: palette.accent.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(realmEmoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      realmName.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                        color: palette.accent,
                      ),
                    ),
                    Text(
                      context.l10n.stageTitle(recommended.id, fallback: recommended.title),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                recommended.mode.icon,
                color: recommended.mode.accentColor,
                size: 30,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.stageSummary(
              context.l10n.modeLabel(recommended.mode),
              recommended.index,
              recommended.cefrLevels.join(' / '),
            ),
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              color: palette.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          JuicyButton(
            label: context.l10n.continueAdventure,
            icon: Icons.play_arrow_rounded,
            width: double.infinity,
            height: 58,
            fontSize: 19,
            color: palette.success,
            shadowColor: const Color(0xFF047857),
            onPressed: () => launchStage(context, recommended),
          ),
        ],
      ),
    );
  }
}
