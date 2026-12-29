import 'dart:math' as math;

import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Keep the character, caption and actions inside the usable area after
/// navigation and system insets. Only exceptional window sizes and large
/// accessibility text need the vertical scroll fallback.
class ResponsiveSanctuary extends StatelessWidget {
  const ResponsiveSanctuary({
    super.key,
    required this.header,
    required this.stage,
    required this.controls,
  });

  final Widget header;
  final Widget stage;
  final Widget controls;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final extra = (MediaQuery.textScalerOf(context).scale(16) - 16).clamp(
      0,
      32,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final split = w >= 550 && (w > h * 1.12 || h < 440);
        final minimum = (split ? 245.0 : 442.0) + extra * 10;
        final panel = Container(
          key: const ValueKey('sanctuary_controls'),
          constraints: BoxConstraints(
            maxWidth: split ? (w * .43).clamp(300, 434) : 504,
          ),
          margin: EdgeInsets.symmetric(
            horizontal: w < 360 ? 6 : 12,
            vertical: h < 360 ? 4 : 10,
          ),
          padding: EdgeInsets.fromLTRB(
            w < 360 ? 10 : 14,
            h < 360 ? 7 : 12,
            w < 360 ? 10 : 14,
            12,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            color: palette.isDark
                ? const Color(0xf2191d39)
                : const Color(0xfafffbef),
            border: Border.all(
              color: palette.isDark ? const Color(0x55ffe5b9) : Colors.white,
              width: 1.5,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x42221730),
                blurRadius: 20,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: controls,
        );
        final layout = Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1390),
            child: Column(
              children: [
                header,
                if (split)
                  Expanded(
                    child: Row(
                      textDirection: TextDirection.ltr,
                      children: [
                        Expanded(child: stage),
                        panel,
                        SizedBox(
                          width: math.max(
                            0.0,
                            (math.min(w, 1390.0) - 900) * .1,
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Expanded(child: stage),
                  panel,
                ],
              ],
            ),
          ),
        );
        if (h >= minimum) return layout;
        return SingleChildScrollView(
          child: SizedBox(height: minimum, child: layout),
        );
      },
    );
  }
}

/// Reserve the left rail in both reading directions. Constrain the actual
/// square passed to CompanionFigure so its hit box follows its painted size.
class SanctuaryStage extends StatelessWidget {
  const SanctuaryStage({
    super.key,
    required this.bonuses,
    required this.message,
    required this.figure,
  });
  final Widget bonuses, message;
  final Widget Function(double size) figure;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = constraints.maxHeight;
      final rail = (height * .23).clamp(44.0, 76.0);
      final compact = height < 285;
      final hint = compact ? 32.0 : 43.0;
      final side = math.max(
        0.0,
        math.min(620.0, math.min(width - rail - 10, height - hint)),
      );
      final offset = math.min(
        rail / 2,
        math.max(0.0, rail + 10 - (width - side * .82) / 2),
      );
      return Stack(
        children: [
          Positioned(
            left: (width - side) / 2 + offset,
            top: hint + (height - hint - side) * .72,
            child: figure(side),
          ),
          Positioned(
            top: hint,
            bottom: compact ? 4 : 14,
            left: math.max(8.0, (width - side) / 2 - rail - 32),
            width: rail,
            child: IgnorePointer(
              child: FittedBox(fit: BoxFit.contain, child: bonuses),
            ),
          ),
          Positioned(top: 2, left: 8, right: 8, child: message),
        ],
      );
    },
  );
}
