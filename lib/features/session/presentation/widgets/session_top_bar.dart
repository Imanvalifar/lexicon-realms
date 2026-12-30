import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/app/theme/mode_visuals.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/xp_progress_bar.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/hero_part_views.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class SessionTopBar extends StatelessWidget {
  const SessionTopBar({
    super.key,
    required this.state,
    required this.mode,
    required this.title,
    required this.onPause,
    this.compact = false,
    this.playerProfile,
  });

  final GameSessionState state;
  final GameMode mode;
  final String title;
  final VoidCallback onPause;
  final bool compact;
  final PlayerProfile? playerProfile;

  @override
  Widget build(BuildContext context) {
    final world = context.worldPalette.mode;
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 600;
    final tiny = width < 380;
    final heroId =
        playerProfile?.activeCompanionIdFor(world) ??
        (world.isChildren
            ? CompanionCatalog.defaultChildId
            : CompanionCatalog.defaultAdultId);
    return SizedBox(
      height: compact ? 50 : 58,
      child: Row(
        children: [
          GestureDetector(
            onTap: onPause,
            child: Container(
              width: compact ? 44 : 54,
              height: compact ? 44 : 54,
              decoration: BoxDecoration(
                color: AppColors.cardGlass,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderBright),
              ),
              child: Icon(
                Icons.pause_rounded,
                color: Colors.white,
                size: compact ? 22 : 28,
              ),
            ),
          ),
          SizedBox(width: compact ? 6 : 12),
          // Hearts
          Container(
            height: compact ? 40 : 46,
            padding: EdgeInsets.symmetric(horizontal: compact ? 5 : 12),
            decoration: BoxDecoration(
              color: AppColors.cardGlass,
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              children: [
                if (narrow) ...[
                  const Icon(
                    Icons.favorite_rounded,
                    color: AppColors.danger,
                    size: 18,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${state.hearts}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ] else
                  for (var i = 0; i < state.config.maxHearts; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Icon(
                        i < state.hearts
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: i < state.hearts
                            ? AppColors.danger
                            : Colors.white24,
                        size: compact ? 18 : 23,
                      ),
                    ),
              ],
            ),
          ),
          SizedBox(width: compact ? 6 : 12),
          Expanded(
            child: Container(
              height: compact ? 40 : 48,
              padding: EdgeInsets.symmetric(
                horizontal: narrow
                    ? 5
                    : compact
                    ? 10
                    : 16,
              ),
              decoration: BoxDecoration(
                color: AppColors.cardGlass,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Row(
                children: [
                  HeroBustAvatar(
                    companionId: heroId,
                    size: compact ? 34 : 40,
                    equippedItems:
                        playerProfile?.visibleEquipmentFor(heroId) ?? const {},
                  ),
                  if (!tiny) SizedBox(width: compact ? 5 : 8),
                  if (!tiny)
                    Flexible(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontWeight: FontWeight.w600,
                              fontSize: compact ? 13 : 17,
                              height: 1.1,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            context.l10n.modeLabel(mode).toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontWeight: FontWeight.w900,
                              fontSize: compact ? 7.5 : 8.5,
                              letterSpacing: 0.8,
                              height: 1.1,
                              color: Color.lerp(
                                mode.accentColor,
                                Colors.white,
                                0.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (!compact && width >= 980) ...[
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 170,
                      child: XpProgressBar(
                        progress: state.progress,
                        height: 10,
                        color: mode.accentColor,
                      ),
                    ),
                  ],
                  SizedBox(width: compact ? 6 : 10),
                  if (tiny)
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${state.correctCount}/${state.config.goalCount}',
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    )
                  else
                    Text(
                      '${state.correctCount}/${state.config.goalCount}',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w700,
                        fontSize: compact ? 13 : 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(width: compact ? 6 : 12),
          if (!narrow && (state.multiplier > 1 || state.combo >= 2))
            Container(
              height: compact ? 40 : 46,
              margin: EdgeInsets.only(right: compact ? 4 : 10),
              padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                ),
                borderRadius: BorderRadius.circular(23),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '×${state.multiplier}',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w700,
                      fontSize: 19,
                    ),
                  ),
                ],
              ),
            ),
          Container(
            height: compact ? 40 : 46,
            padding: EdgeInsets.symmetric(
              horizontal: narrow
                  ? 7
                  : compact
                  ? 10
                  : 16,
            ),
            decoration: BoxDecoration(
              color: AppColors.cardGlass,
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.stars_rounded,
                  color: AppColors.gold,
                  size: compact ? 18 : 24,
                ),
                const SizedBox(width: 5),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: narrow ? 52 : 94),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${state.score}',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w700,
                        fontSize: compact ? 15 : 20,
                        color: Colors.white,
                      ),
                    ),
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
