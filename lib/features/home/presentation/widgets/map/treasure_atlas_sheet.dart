import 'package:flutter/material.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/treasure_map.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

import 'map_theme.dart';

/// Opens the treasure atlas: every category map in campaign order with its
/// mastery state. Returns the selected map id, or null when dismissed.
Future<String?> showTreasureAtlasSheet(
  BuildContext context, {
  required List<TreasureMap> maps,
  required List<Stage> stages,
  required PlayerProfile profile,
  required String? activeMapId,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (_) => _TreasureAtlasSheet(
      maps: maps,
      stages: stages,
      profile: profile,
      activeMapId: activeMapId,
    ),
  );
}

class _TreasureAtlasSheet extends StatelessWidget {
  const _TreasureAtlasSheet({
    required this.maps,
    required this.stages,
    required this.profile,
    required this.activeMapId,
  });

  final List<TreasureMap> maps;
  final List<Stage> stages;
  final PlayerProfile profile;
  final String? activeMapId;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    const policy = StageUnlockPolicy();
    final ordered = policy.orderedMaps(maps);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.84;

    return Container(
      height: maxHeight,
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: palette.borderBright),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: palette.textMuted.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: palette.heroCardGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.explore_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.treasureAtlas,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.treasureAtlasSub,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                physics: const BouncingScrollPhysics(),
                itemCount: ordered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 9),
                itemBuilder: (context, i) {
                  final map = ordered[i];
                  final theme = TreasureMapThemes.resolve(map.theme);
                  final mapStages = policy.stagesForMap(map, stages);
                  final unlocked = policy.isMapUnlocked(
                    map,
                    maps,
                    stages,
                    profile,
                  );
                  final completed = policy.isMapCompleted(map, stages, profile);
                  final done = policy.completedStagesForMap(
                    map,
                    stages,
                    profile,
                  );
                  final stars = policy.starsForMap(map, stages, profile);
                  final isActive = map.id == activeMapId;
                  return _AtlasTile(
                    map: map,
                    theme: theme,
                    unlocked: unlocked,
                    completed: completed,
                    isActive: isActive,
                    donePlaces: done,
                    totalPlaces: mapStages.length,
                    stars: stars,
                    onTap: unlocked
                        ? () => Navigator.of(context).pop(map.id)
                        : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AtlasTile extends StatelessWidget {
  const _AtlasTile({
    required this.map,
    required this.theme,
    required this.unlocked,
    required this.completed,
    required this.isActive,
    required this.donePlaces,
    required this.totalPlaces,
    required this.stars,
    required this.onTap,
  });

  final TreasureMap map;
  final TreasureMapTheme theme;
  final bool unlocked;
  final bool completed;
  final bool isActive;
  final int donePlaces;
  final int totalPlaces;
  final int stars;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final statusColor = completed
        ? palette.success
        : isActive
        ? theme.accent
        : palette.textMuted;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Opacity(
          opacity: unlocked ? 1 : 0.55,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: palette.bgElevated.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isActive
                    ? theme.accent.withValues(alpha: 0.85)
                    : palette.borderSubtle,
                width: isActive ? 1.8 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [theme.accent, theme.accentDark],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: theme.accent.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: unlocked
                      ? Text(map.emoji, style: const TextStyle(fontSize: 22))
                      : const Icon(
                          Icons.lock_rounded,
                          color: Colors.white70,
                          size: 21,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              l10n.mapName(map.id, fallback: map.name),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          if (isActive && !completed) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: theme.accent.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                l10n.mapCurrent.toUpperCase(),
                                style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                  color: theme.accent,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${l10n.categoryLabel(map.category)}  •  '
                        '${l10n.mapPlacesProgress(donePlaces, totalPlaces)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (!unlocked)
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 18,
                        color: palette.textMuted,
                      )
                    else
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 15,
                            color: palette.gold,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '$stars',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 2),
                    Text(
                      completed
                          ? l10n.mapStatusMastered
                          : unlocked
                          ? l10n.mapStatusExploring
                          : l10n.mapStatusLocked,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
