import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/profile/presentation/widgets/profile_sheet.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class SanctuaryHeader extends StatelessWidget {
  const SanctuaryHeader({
    super.key,
    required this.profile,
    required this.guideReady,
    required this.onStore,
    required this.onSettings,
  });
  final PlayerProfile profile;
  final bool guideReady;
  final VoidCallback onStore, onSettings;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final panel = BoxDecoration(
      color: palette.isDark ? const Color(0xdf14192e) : const Color(0xf2fffdf6),
      borderRadius: BorderRadius.circular(26),
      border: Border.all(color: palette.borderSubtle),
      boxShadow: const [
        BoxShadow(
          color: Color(0x24251827),
          blurRadius: 8,
          offset: Offset(0, 3),
        ),
      ],
    );
    final rank = context.l10n.rankTitle(profile.level);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 5, 8, 3),
      child: LayoutBuilder(
        builder: (context, box) {
          final compact = box.maxWidth < 410;
          final level = GuideTarget(
            GuideId.journey,
            0,
            child: Tooltip(
              message: rank,
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [palette.accent, palette.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${profile.level}',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          );
          return Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    decoration: panel,
                    padding: EdgeInsets.all(box.maxWidth < 335 ? 2 : 5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (compact)
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  level,
                                  CircularProgressIndicator(
                                    value: profile.levelProgress,
                                    strokeWidth: 2,
                                    color: palette.gold,
                                  ),
                                ],
                              ),
                            ),
                          )
                        else ...[
                          level,
                          const SizedBox(width: 8),
                          Flexible(
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(end: 6),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        rank,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'Fredoka',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: palette.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  SizedBox(
                                    width: 90,
                                    height: 5,
                                    child: LinearProgressIndicator(
                                      value: profile.levelProgress,
                                      backgroundColor: palette.borderSubtle,
                                      color: palette.primary,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              GuideButton(GuideId.journey, ready: guideReady),
              Container(
                decoration: panel,
                padding: EdgeInsets.symmetric(
                  horizontal: box.maxWidth < 335 ? 3 : 8,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgAsset(
                      GameArt.of(context).icon(GameIcon.coin),
                      width: 21,
                      height: 21,
                    ),
                    const SizedBox(width: 4),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: compact
                            ? (box.maxWidth - 296).clamp(25, 54)
                            : 66,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${profile.coins}',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: palette.isDark
                                ? palette.gold
                                : const Color(0xff854509),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              DecoratedBox(
                decoration: panel,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: context.l10n.storeOpen,
                      onPressed: onStore,
                      icon: Icon(
                        Icons.shopping_bag_outlined,
                        color: palette.isDark
                            ? palette.gold
                            : const Color(0xff935212),
                      ),
                    ),
                    IconButton(
                      tooltip: context.l10n.settings,
                      onPressed: onSettings,
                      icon: Icon(
                        Icons.settings_rounded,
                        color: palette.textSecondary,
                      ),
                    ),
                    const ProfileAvatarButton(size: 44),
                    const SizedBox(width: 3),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
