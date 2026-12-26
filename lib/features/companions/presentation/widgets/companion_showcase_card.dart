import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:material_ui/material_ui.dart';

import 'companion_armory_sheet.dart';
import 'companion_figure.dart';

/// Prominent Home Hub card showcasing the user's active Knight (Adult) or
/// Animal (Children), their tier evolution, passive bonuses, Upgrade button,
/// and Armory / Treasure Chest modal launcher.
class CompanionShowcaseCard extends StatelessWidget {
  const CompanionShowcaseCard({super.key, required this.profile});

  final PlayerProfile profile;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final compId = profile.activeCompanionIdFor(palette.mode);
    final spec = CompanionCatalog.byId(compId);
    final level = profile.companionLevel(compId);
    final equipped = profile.equippedItemsFor(compId);
    final tierTitle = CompanionSpec.tierTitle(level, palette.mode);
    final tier = CompanionSpec.tierForLevel(level);
    final isMax = level >= 10;
    final upgradeCost = CompanionSpec.upgradeCostCoins(level);
    final canAfford = profile.coins >= upgradeCost;

    final xpBonus = profile.totalXpBonusPercent(palette.mode);
    final coinBonus = profile.totalCoinBonusPercent(palette.mode);

    return GlassCard(
      gradient: LinearGradient(
        colors: palette.isDark
            ? [
                spec.primaryColor.withValues(alpha: 0.28),
                palette.bgElevated,
              ]
            : [
                Colors.white,
                spec.primaryColor.withValues(alpha: 0.10),
              ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderColor: spec.primaryColor.withValues(alpha: 0.55),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Animated Knight or Animal Figure
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: spec.primaryColor.withValues(alpha: palette.isDark ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: spec.secondaryColor.withValues(alpha: 0.4)),
                ),
                child: CompanionFigure(
                  companionId: spec.id,
                  level: level,
                  equippedItems: equipped,
                  size: 118,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: spec.secondaryColor.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'TIER $tier • $tierTitle • LV.$level',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: palette.isDark ? spec.secondaryColor : spec.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      profile.name,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      spec.title,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _BonusChip(
                          icon: Icons.bolt_rounded,
                          label: '+$xpBonus% XP',
                          color: palette.accent,
                        ),
                        _BonusChip(
                          icon: Icons.monetization_on_rounded,
                          label: '+$coinBonus% Coins',
                          color: palette.gold,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: JuicyButton(
                  label: isMax ? 'Max Level' : 'Upgrade ($upgradeCost🪙)',
                  icon: Icons.upgrade_rounded,
                  height: 46,
                  color: canAfford && !isMax ? palette.gold : palette.textMuted,
                  shadowColor: canAfford && !isMax ? const Color(0xFFB45309) : const Color(0xFF475569),
                  onPressed: canAfford && !isMax
                      ? () => context.read<ProgressionBloc>().add(CompanionUpgraded(spec.id))
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: JuicyButton(
                  label: palette.mode.isAdult ? 'Armory & Knights' : 'Chest & Friends',
                  icon: palette.mode.isAdult ? Icons.shield_rounded : Icons.pets_rounded,
                  height: 46,
                  color: spec.primaryColor,
                  shadowColor: palette.primaryDark,
                  onPressed: () => showCompanionArmorySheet(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BonusChip extends StatelessWidget {
  const _BonusChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
