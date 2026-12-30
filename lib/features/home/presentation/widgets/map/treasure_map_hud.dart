import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/profile/presentation/widgets/profile_sheet.dart';
import 'package:lexicon_realms/features/settings/presentation/widgets/settings_drawer.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class TreasureMapHud extends StatelessWidget {
  static const _singleRowWidth = 500.0;
  static const _gutter = 12.0;
  static double height(double width) =>
      width - 2 * _gutter >= _singleRowWidth ? 68 : 120;

  const TreasureMapHud({
    super.key,
    required this.onAtlas,
    required this.totalStars,
    required this.title,
  });

  final VoidCallback onAtlas;
  final int totalStars;
  final Widget title;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gold = Color(0xFFFFDB88);
    final skin = BoxDecoration(
      borderRadius: BorderRadius.circular(26),
      color: context.worldPalette.mode.isChildren
          ? const Color(0xFA134957)
          : const Color(0xFA162640),
      border: Border.all(color: gold, width: 1.3),
      boxShadow: const [
        BoxShadow(color: Colors.black45, blurRadius: 5, offset: Offset(0, 3)),
      ],
    );
    final atlas = GuideTarget(
      GuideId.map,
      1,
      child: DecoratedBox(
        decoration: skin,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onAtlas,
            borderRadius: BorderRadius.circular(26),
            child: SizedBox(
              height: 44,
              width: 96,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.explore_rounded, size: 22, color: gold),
                      const SizedBox(width: 6),
                      Text(
                        l10n.atlasShort,
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: DecoratedBox(
            decoration: skin,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 22, color: gold),
                    const SizedBox(width: 3),
                    Text(
                      '$totalStars',
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: gold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        DecoratedBox(
          decoration: skin,
          child: Material(
            color: Colors.transparent,
            child: IconButton(
              tooltip: l10n.settings,
              onPressed: () => openAppSettingsDrawer(context),
              icon: const Icon(
                Icons.settings_rounded,
                size: 22,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        const ProfileAvatarButton(size: 36),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 6, _gutter, 2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= _singleRowWidth;
          final controls = Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: atlas,
                ),
              ),
              const GuideButton(GuideId.map),
              if (wide) Flexible(flex: 2, child: Center(child: title)),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: actions,
                ),
              ),
            ],
          );
          if (wide) return controls;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [controls, const SizedBox(height: 4), title],
          );
        },
      ),
    );
  }
}
