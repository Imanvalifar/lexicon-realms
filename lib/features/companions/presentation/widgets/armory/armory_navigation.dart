import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/companion.dart';

enum ArmoryTab {
  heroes(null),
  looks(null),
  outfits(CompanionItemSlot.outfit),
  weapons(CompanionItemSlot.weaponOrToy),
  headgear(CompanionItemSlot.headgear),
  offhand(CompanionItemSlot.shieldOrBadge),
  cloaks(CompanionItemSlot.cloakOrAura);

  const ArmoryTab(this.slot);
  final CompanionItemSlot? slot;

  (String, GameIcon) content(BuildContext context) {
    final kid = context.worldPalette.mode.isChildren;
    final l = context.l10n;
    return switch (this) {
      heroes =>
        kid
            ? (l.armoryBuddies, GameIcon.heart)
            : (l.armoryHeroes, GameIcon.helmet),
      looks => (l.armorySets, GameIcon.bolt),
      outfits => (l.armoryOutfits, kid ? GameIcon.cape : GameIcon.armor),
      weapons =>
        kid ? (l.armoryToys, GameIcon.star) : (l.armoryWeapons, GameIcon.sword),
      headgear => (kid ? l.armoryHats : l.armoryHeadgear, GameIcon.crown),
      offhand =>
        kid
            ? (l.armoryTreasures, GameIcon.chest)
            : (l.armoryShields, GameIcon.shield),
      cloaks =>
        kid ? (l.armoryWings, GameIcon.gem) : (l.armoryCloaks, GameIcon.cape),
    };
  }
}

class ArmoryNavigation extends StatelessWidget {
  const ArmoryNavigation({
    super.key,
    required this.current,
    required this.onChange,
    required this.short,
  });
  final ArmoryTab current;
  final ValueChanged<ArmoryTab> onChange;
  final bool short;

  @override
  Widget build(BuildContext context) {
    const tabs = ArmoryTab.values;
    final p = context.worldPalette;
    final art = GameArt.of(context);
    Widget button(ArmoryTab tab, bool icon) {
      final selected = current == tab;
      final (title, image) = tab.content(context);
      return Semantics(
        selected: selected,
        button: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: Material(
            color: selected ? p.primary.withValues(alpha: .22) : p.bgElevated,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: selected ? p.primary : p.borderSubtle),
            ),
            child: InkWell(
              key: ValueKey(tab),
              borderRadius: BorderRadius.circular(14),
              onTap: () => onChange(tab),
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon) ...[
                        SvgAsset(art.icon(image), width: 19, height: 19),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          color: p.textPrimary,
                          fontWeight: FontWeight.w800,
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

    return LayoutBuilder(
      builder: (context, b) {
        if (short && b.maxWidth < 592) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [for (final tab in tabs) button(tab, true)]),
          );
        }
        final columns = b.maxWidth >= 592 ? 7 : 4;
        Widget row(Iterable<ArmoryTab> group) => Row(
          children: [
            for (final tab in group)
              Expanded(child: button(tab, b.maxWidth / columns >= 94)),
          ],
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            row(tabs.take(columns)),
            if (columns < 7) row(tabs.skip(columns)),
          ],
        );
      },
    );
  }
}
