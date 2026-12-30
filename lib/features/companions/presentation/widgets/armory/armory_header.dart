import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class ArmoryHeader extends StatelessWidget {
  const ArmoryHeader({
    super.key,
    required this.title,
    required this.coins,
    this.icon = GameIcon.chest,
    this.guide = GuideId.armory,
  });
  final String title;
  final int coins;
  final GameIcon icon;
  final GuideId guide;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final art = GameArt.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 14, end: 4),
      child: Row(
        children: [
          SvgAsset(art.icon(icon), width: 28, height: 28),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 104),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.gold.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgAsset(art.coin, width: 21, height: 21),
                      const SizedBox(width: 4),
                      Text(
                        '$coins',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: palette.isDark
                              ? palette.gold
                              : const Color(0xff83410c),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          GuideButton(guide),
          IconButton(
            tooltip: context.l10n.armoryClose,
            icon: Icon(Icons.close_rounded, color: palette.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
