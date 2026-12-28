import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/app_constants.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/core/widgets/xp_progress_bar.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class HeroRankCard extends StatelessWidget {
  const HeroRankCard({super.key, required this.profile});

  final PlayerProfile profile;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final req = AppConstants.xpRequiredForLevel(profile.level);

    return GlassCard(
      gradient: palette.heroCardGradient,
      borderColor: palette.primary.withValues(alpha: 0.45),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 420;
          final chips = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MiniCurrencyChip(
                svgAsset: GameArt.of(context).coin,
                value: '${profile.coins}',
                color: palette.gold,
              ),
              const SizedBox(width: 8),
              _MiniCurrencyChip(
                icon: Icons.local_fire_department_rounded,
                value: '${profile.streakDays}d',
                color: const Color(0xFFFB7185),
              ),
            ],
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: compact ? 54 : 62,
                    height: compact ? 54 : 62,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${profile.level}',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: compact ? 26 : 30,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: compact ? 12 : 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: compact ? 21 : 25,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          context.l10n.rankTitle(profile.level),
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFFDE68A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!compact) chips,
                ],
              ),
              if (compact) ...[const SizedBox(height: 12), chips],
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.heroLevelProgress(profile.level),
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  Text(
                    context.l10n.xpOf(profile.xp, req),
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              XpProgressBar(
                progress: profile.xp / req,
                height: 12,
                color: palette.gold,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _QuickStat(
                    icon: Icons.star_rounded,
                    label: '${profile.totalStars}',
                    sub: context.l10n.stars,
                    color: const Color(0xFFFDE68A),
                  ),
                  _QuickStat(
                    icon: Icons.task_alt_rounded,
                    label: '${profile.totalStagesCompleted}',
                    sub: context.l10n.stages,
                    color: const Color(0xFF6EE7B7),
                  ),
                  _QuickStat(
                    icon: Icons.bolt_rounded,
                    label: '${profile.bestCombo}x',
                    sub: context.l10n.bestCombo,
                    color: const Color(0xFF7DD3FC),
                  ),
                  _QuickStat(
                    icon: Icons.track_changes_rounded,
                    label: '${(profile.accuracy * 100).round()}%',
                    sub: context.l10n.accuracy,
                    color: Colors.white,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  const _QuickStat({
    required this.icon,
    required this.label,
    required this.sub,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String sub;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  sub,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCurrencyChip extends StatelessWidget {
  const _MiniCurrencyChip({
    this.icon,
    this.svgAsset,
    required this.value,
    required this.color,
  });

  final IconData? icon;
  final String? svgAsset;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          if (svgAsset != null)
            SvgAsset(svgAsset!, width: 18, height: 18)
          else if (icon != null)
            Icon(icon, color: color, size: 17),
          const SizedBox(width: 5),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.w700,
              color: color,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
