import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/treasure_map.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'map_theme.dart';

/// Island title and progress. Tap the compass plaque to find the hero again.
class MapCartouche extends StatelessWidget {
  const MapCartouche({
    super.key,
    required this.map,
    required this.theme,
    required this.totalMaps,
    required this.completed,
    required this.total,
    required this.onLocate,
  });

  final TreasureMap map;
  final TreasureMapTheme theme;
  final int totalMaps;
  final int completed;
  final int total;
  final VoidCallback onLocate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kids = context.worldPalette.mode.isChildren;
    final name = l10n.mapName(map.id, fallback: map.name);
    final detail = '${l10n.categoryLabel(map.category)}  ·  '
        '${l10n.mapCounter(map.order, totalMaps)}';
    final radius = BorderRadius.circular(kids ? 28 : 15);
    const gold = Color(0xFFFFDA86);
    return Semantics(
      button: true,
      label: l10n.mapPlacesProgress(completed, total),
      child: SizedBox(
        width: 270,
        height: 60,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: kids
                  ? const [Color(0xFF1E797C), Color(0xFF153D56)]
                  : const [Color(0xFF2C4268), Color(0xFF121D35)],
            ),
            border: Border.all(color: gold, width: 1.7),
            boxShadow: const [
              BoxShadow(color: Color(0xFF653D25), spreadRadius: 1),
              BoxShadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 4)),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onLocate,
              borderRadius: radius,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                child: Row(
                  children: [
                    const Icon(Icons.my_location_rounded, color: gold, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            flex: 5,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                name,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontFamily: 'Fredoka', fontSize: 21,
                                  fontWeight: FontWeight.w700,
                                  height: 1.17, color: Color(0xFFFFF8E2),
                                ),
                              ),
                            ),
                          ),
                          Flexible(
                            flex: 3,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                detail,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontFamily: 'Nunito', fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2, color: gold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            height: 4,
                            width: 128,
                            child: Row(
                              children: [
                                for (var i = 0; i < total; i++)
                                  Expanded(
                                    child: Container(
                                      margin: const EdgeInsets.symmetric(horizontal: 1),
                                      decoration: BoxDecoration(
                                        color: i < completed
                                            ? const Color(0xFF7FF3BE)
                                            : const Color(0xFF536681),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 18,
                      height: 18,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.accentDark,
                        border: Border.all(color: gold),
                      ),
                      child: const Icon(Icons.star_rounded, size: 13, color: gold),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
