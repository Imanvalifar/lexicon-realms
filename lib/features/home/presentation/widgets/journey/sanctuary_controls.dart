import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'customize_hero_button.dart';
import 'home_frame.dart';

class SanctuaryControls extends StatelessWidget {
  const SanctuaryControls({
    super.key,
    required this.frame,
    required this.name,
    required this.title,
    required this.upgradeCost,
    required this.subtitle,
    required this.onUpgrade,
    required this.onPlay,
    required this.onCustomize,
    required this.onBackdrop,
  });
  final HomeFrame frame;
  final String name, title;
  final String? subtitle;
  final int upgradeCost;
  final VoidCallback? onUpgrade, onPlay;
  final VoidCallback onCustomize, onBackdrop;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final f = frame;
    final size = f.landscape ? f.tools.height : f.tools.width;
    final compact = f.play.width < 266;
    final maxScale = compact
        ? (f.play.width / 202).clamp(1.0, 1.2)
        : ((f.play.width - 76) / 190).clamp(
            1.0,
            f.play.height < 54 ? 1.08 : 1.3,
          );
    final l = context.l10n;
    final actions = [
      _Action(
        tooltip: l.homeBackdrops,
        onTap: onBackdrop,
        color: const Color(0xf01c344c),
        rim: const Color(0xff89e6e1),
        child: const Icon(
          Icons.landscape_rounded,
          color: Color(0xffc5fff5),
          size: 27,
        ),
      ),
      if (onUpgrade != null)
        _Action(
          tooltip: l.homeUpgrade(upgradeCost),
          onTap: onUpgrade!,
          color: const Color(0xff74390b),
          rim: const Color(0xffffce62),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.keyboard_double_arrow_up_rounded,
                  size: 23,
                  color: Color(0xffffdb79),
                ),
                Text(
                  '$upgradeCost',
                  style: const TextStyle(
                    height: 1,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      CustomizeHeroButton(color: palette.primary, onTap: onCustomize),
    ];
    return Stack(
      children: [
        Positioned.fromRect(rect: f.identity, child: _Identity(name, title)),
        Positioned.fromRect(
          rect: f.tools,
          child: GuideTarget(
            GuideId.journey,
            1,
            child: Flex(
              direction: f.landscape ? Axis.horizontal : Axis.vertical,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: f.landscape ? 12 : 10,
              children: [
                for (final action in actions)
                  SizedBox.square(dimension: size, child: action),
              ],
            ),
          ),
        ),
        Positioned.fromRect(
          rect: f.play,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x6223192f),
                  offset: Offset(0, 4),
                  blurRadius: 14,
                ),
              ],
            ),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: maxScale,
              child: GuideTarget(
                GuideId.journey,
                3,
                child: JuicyButton(
                  label: l.continueAdventure,
                  subtitle: subtitle,
                  icon: compact ? null : Icons.play_arrow_rounded,
                  height: f.play.height,
                  width: f.play.width,
                  radius: 32,
                  fontSize: compact ? 14 : 18,
                  color: palette.isDark
                      ? const Color(0xffffce63)
                      : const Color(0xffffdf75),
                  textColor: const Color(0xff302039),
                  shadowColor: const Color(0xffa55d27),
                  enabled: onPlay != null,
                  onPressed: onPlay,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity(this.name, this.title);
  final String name, title;

  @override
  Widget build(BuildContext context) {
    const light = Color(0xffffe4a3);
    const shadows = [
      Shadow(color: Color(0xff141226), offset: Offset(0, 1), blurRadius: 3),
      Shadow(color: Color(0xdc101226), blurRadius: 12),
    ];
    Widget ornament(bool end) => Container(
      width: 36,
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: end ? Alignment.centerLeft : Alignment.centerRight,
          end: end ? Alignment.centerRight : Alignment.centerLeft,
          colors: const [light, Color(0x00ffe4a3)],
        ),
      ),
    );
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            textDirection: TextDirection.ltr,
            children: [
              ornament(false),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    name,
                    maxLines: 1,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w700,
                      fontSize: 32,
                      height: 1.14,
                      color: Colors.white,
                      shadows: shadows,
                    ),
                  ),
                ),
              ),
              ornament(true),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              maxLines: 1,
              style: const TextStyle(
                fontFamily: 'Nunito',
                fontSize: 16,
                height: 1.3,
                fontWeight: FontWeight.w900,
                color: light,
                shadows: shadows,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.tooltip,
    required this.onTap,
    required this.child,
    required this.color,
    required this.rim,
  });
  final String tooltip;
  final VoidCallback onTap;
  final Color color, rim;
  final Widget child;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: color,
      elevation: 4,
      shadowColor: const Color(0x77271d38),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: rim, width: 1.5),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Center(child: child),
        ),
      ),
    ),
  );
}
