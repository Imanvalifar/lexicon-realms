import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class HeroBonusRack extends StatelessWidget {
  const HeroBonusRack({
    super.key,
    required this.palette,
    required this.level,
    required this.tierTitle,
    required this.xpBonus,
    required this.coinBonus,
  });

  final WorldPalette palette;
  final int level, xpBonus, coinBonus;
  final String tierTitle;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final art = GameArt.of(context);
    Widget badge(GameIcon icon, String value, String caption, Color tint) {
      return Expanded(
        child: Tooltip(
          message: '$caption · $value',
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.isDark
                  ? const Color(0xde121b35)
                  : const Color(0xedfffaf0),
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: tint.withValues(alpha: .72)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x42140f26),
                  blurRadius: 7,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgAsset(art.icon(icon), width: 23, height: 23),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          color: palette.textPrimary,
                          fontFamily: 'Nunito',
                        ),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        badge(
          GameIcon.crown,
          l.isPersian ? l.armoryLevel(level) : 'Lv.$level',
          tierTitle,
          const Color(0xffc2a4ff),
        ),
        badge(GameIcon.bolt, '+$xpBonus%', 'XP', const Color(0xff76dbff)),
        badge(GameIcon.coin, '+$coinBonus%', l.coins, const Color(0xffffc868)),
      ],
    );
  }
}
