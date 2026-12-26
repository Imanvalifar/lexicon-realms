import 'package:lexicon_realms/features/curriculum/domain/entities/treasure_map.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'map_theme.dart';

/// Parchment ribbon cartouche pinned at the top of the map sheet: the map's
/// name, its vocabulary category and its position in the treasure atlas.
class MapCartouche extends StatelessWidget {
  const MapCartouche({
    super.key,
    required this.map,
    required this.theme,
    required this.totalMaps,
  });

  final TreasureMap map;
  final TreasureMapTheme theme;
  final int totalMaps;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      width: 290,
      child: CustomPaint(
        painter: _RibbonPainter(theme),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(38, 10, 38, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    map.emoji,
                    style: const TextStyle(
                      fontSize: 16,
                      fontFamilyFallback: [
                        'Segoe UI Emoji',
                        'Noto Color Emoji',
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.mapName(map.id, fallback: map.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                        letterSpacing: 0.3,
                        color: theme.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                '${l10n.categoryLabel(map.category)}  •  '
                '${l10n.mapCounter(map.order, totalMaps)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.7,
                  height: 1.1,
                  color: theme.accentDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  const _RibbonPainter(this.theme);

  final TreasureMapTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final ribbon = Path()
      ..moveTo(30, 5)
      ..lineTo(w - 30, 5)
      ..lineTo(w - 40, h / 2)
      ..lineTo(w - 30, h - 5)
      ..lineTo(30, h - 5)
      ..lineTo(40, h / 2)
      ..close();

    canvas.drawPath(
      ribbon.shift(const Offset(0, 3)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      ribbon,
      Paint()..color = theme.paperTop.withValues(alpha: 0.96),
    );
    canvas.drawPath(
      ribbon,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round
        ..color = theme.ink.withValues(alpha: 0.82),
    );

    // Inner hairline for an engraved feel.
    final inner = Path()
      ..moveTo(34, 9)
      ..lineTo(w - 34, 9)
      ..lineTo(w - 42, h / 2)
      ..lineTo(w - 34, h - 9)
      ..lineTo(34, h - 9)
      ..lineTo(42, h / 2)
      ..close();
    canvas.drawPath(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = theme.accentDark.withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(covariant _RibbonPainter old) =>
      old.theme.style != theme.style;
}
