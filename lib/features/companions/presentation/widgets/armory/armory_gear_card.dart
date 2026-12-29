import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../catalog/hero_visual_catalog.dart';
import '../../catalog/wardrobe_artwork.g.dart';
import '../companion_figure.dart';
import '../hero_part_views.dart';

class ArmoryGearCard extends StatelessWidget {
  const ArmoryGearCard({
    super.key,
    required this.item,
    required this.palette,
    required this.isOwned,
    required this.isEquipped,
    required this.canAfford,
    required this.activeCompanionId,
    required this.companionLevel,
    required this.onTap,
  });

  final CompanionShopItem item;
  final WorldPalette palette;
  final bool isOwned;
  final bool isEquipped;
  final bool canAfford;
  final String activeCompanionId;
  final int companionLevel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final svgPath = HeroVisualCatalog.itemAssetPath(item.id);
    final showsOnHero =
        item.slot == CompanionItemSlot.outfit ||
        item.slot == CompanionItemSlot.headgear ||
        svgPath == null;

    return Material(
      color: palette.bgElevated,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: isOwned || canAfford ? onTap : null,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [
                item.primaryColor.withValues(alpha: isEquipped ? 0.22 : 0.10),
                palette.bgElevated,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            border: Border.all(
              color: isEquipped
                  ? item.primaryColor
                  : item.primaryColor.withValues(alpha: 0.22),
              width: isEquipped ? 2.2 : 1,
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: showsOnHero
                        ? CompanionFigure(
                            companionId: activeCompanionId,
                            level: companionLevel,
                            equippedItems: {item.slot.storageKey: item.id},
                            size: 118,
                            animate: false,
                          )
                        : HeroGearIcon(
                            itemId: item.id,
                            size: 104,
                            width: 118,
                            height: 102,
                          ),
                  ),
                ),
              ),
              Text(
                wardrobeName(context.l10n, item.id) ?? item.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.bonusLabel.replaceAll(' • ', ' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: item.accentColor == const Color(0xFF450A0A)
                      ? palette.gold
                      : (palette.isDark
                            ? item.primaryColor
                            : Color.lerp(
                                item.primaryColor,
                                Colors.black,
                                0.25,
                              )),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 34,
                child: FilledButton(
                  onPressed: (isOwned || canAfford) ? onTap : null,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    backgroundColor: isEquipped
                        ? palette.success
                        : isOwned
                        ? item.primaryColor
                        : palette.gold,
                    disabledBackgroundColor: palette.textMuted.withValues(
                      alpha: 0.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: isEquipped
                      ? const Text(
                          'Equipped',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : isOwned
                      ? const Text(
                          'Equip',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.monetization_on_rounded,
                              size: 14,
                              color: Color(0xFF451A03),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${item.costCoins}',
                              style: const TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF451A03),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
