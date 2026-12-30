import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/environment/environment_image.dart';
import 'package:lexicon_realms/core/environment/sanctuary_art.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/wardrobe_set.dart';
import '../../catalog/wardrobe_artwork.g.dart';
import '../companion_figure.dart';

/// Use a small still in the grid. Only the open fitting room needs a live scene.
class LookBackdrop extends StatelessWidget {
  const LookBackdrop({super.key, required this.look, this.live = false});
  final WardrobeSet look;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final sanctuary = SanctuaryArt.forWorld(look.world)
        .where((s) => s.id == look.setting)
        .firstOrNull;
    if (!live) {
      final asset =
          sanctuary?.art(false).source ??
          RealmArt.path(look.setting, children: look.world.isChildren);
      return Image(
        image: AvifAsset(
          asset,
          thumbnailWidth: View.of(context).devicePixelRatio > 1.5 ? 360 : 192,
        ),
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      );
    }
    if (sanctuary == null) {
      return RealmScene(
        location: look.setting,
        children: look.world.isChildren,
        shade: const Color(0x20041022),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= box.maxHeight;
        return EnvironmentImage(
          art: sanctuary.art(wide),
          profile: sanctuary.profile(wide),
          seed: look.key.codeUnits.fold(0, (sum, b) => sum + b),
          fallback: const Color(0xff212345),
        );
      },
    );
  }
}

class LookCard extends StatelessWidget {
  const LookCard({
    super.key,
    required this.look,
    required this.hero,
    required this.level,
    required this.owned,
    required this.onTry,
  });
  final WardrobeSet look;
  final String hero;
  final int level, owned;
  final VoidCallback onTry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final title = wardrobeName(l, look.key) ?? look.name;
    final palette = context.worldPalette;
    return Semantics(
      button: true,
      label: '$title · ${l.armoryOwned(owned)} · ${l.armoryTry}',
      child: Material(
        color: palette.bgElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.borderBright),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTry,
          child: ExcludeSemantics(
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      LookBackdrop(look: look),
                      const ColoredBox(color: Color(0x31090926)),
                      FittedBox(
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomCenter,
                        child: CompanionFigure.preview(
                          companionId: hero,
                          level: level,
                          equippedItems: look.equipment,
                          size: 184,
                          animate: false,
                        ),
                      ),
                      PositionedDirectional(
                        top: 6,
                        end: 6,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xdc161531),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            child: Text(
                              '$owned/5',
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Text(
                        title,
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          height: 1.17,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: palette.primary.withValues(alpha: .14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        l.armoryTry,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
