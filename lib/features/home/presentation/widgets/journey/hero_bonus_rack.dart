import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:material_ui/material_ui.dart';

/// Vertical rack of level, XP & coin emblems floating beside the hero.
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
  final int level;
  final String tierTitle;
  final int xpBonus;
  final int coinBonus;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HeroStatBadge(
          palette: palette,
          iconAsset: GameArt.of(context).icon(GameIcon.crown),
          value: 'Lv.$level',
          label: tierTitle.toUpperCase(),
          accent: const Color(0xFFA78BFA),
        ),
        const SizedBox(height: 10),
        _HeroStatBadge(
          palette: palette,
          iconAsset: GameArt.of(context).icon(GameIcon.bolt),
          value: '+$xpBonus%',
          label: 'XP',
          accent: const Color(0xFF38BDF8),
        ),
        const SizedBox(height: 10),
        _HeroStatBadge(
          palette: palette,
          iconAsset: GameArt.of(context).icon(GameIcon.coin),
          value: '+$coinBonus%',
          label: 'COINS',
          accent: const Color(0xFFF59E0B),
        ),
      ],
    );
  }
}

/// Ornate stacked stat emblem: glowing icon medallion, bold value and a
/// letter-spaced caption — deliberately not a pill chip.
class _HeroStatBadge extends StatelessWidget {
  const _HeroStatBadge({
    required this.palette,
    required this.iconAsset,
    required this.value,
    required this.label,
    required this.accent,
  });

  final WorldPalette palette;
  final String iconAsset;
  final String value;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final captionColor = palette.isDark
        ? Color.lerp(accent, Colors.white, 0.25)!
        : Color.lerp(accent, Colors.black, 0.32)!;
    return Container(
      width: 76,
      padding: const EdgeInsets.fromLTRB(6, 9, 6, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: palette.isDark
              ? [
                  Color.lerp(palette.bgElevated, accent, 0.30)!,
                  Color.lerp(palette.bgElevated, Colors.black, 0.25)!,
                ]
              : [Colors.white, Color.lerp(Colors.white, accent, 0.16)!],
        ),
        border: Border.all(
          color: accent.withValues(alpha: palette.isDark ? 0.55 : 0.45),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: palette.isDark ? 0.32 : 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: palette.isDark ? 0.38 : 0.12),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(
                    accent,
                    Colors.white,
                    palette.isDark ? 0.45 : 0.65,
                  )!,
                  accent.withValues(alpha: 0.85),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.6),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.55),
                  blurRadius: 10,
                  spreadRadius: 0.5,
                ),
              ],
            ),
            child: SvgAsset(iconAsset, width: 20, height: 20),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              height: 1.0,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 9.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
                height: 1.0,
                color: captionColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
