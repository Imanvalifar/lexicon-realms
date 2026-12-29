import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class CustomizeHeroButton extends StatefulWidget {
  const CustomizeHeroButton({
    super.key,
    required this.color,
    required this.onTap,
  });

  final Color color;
  final VoidCallback onTap;

  @override
  State<CustomizeHeroButton> createState() => _CustomizeHeroButtonState();
}

class _CustomizeHeroButtonState extends State<CustomizeHeroButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final shadow = Color.lerp(widget.color, Colors.black, 0.42)!;
    return Tooltip(
      message: context.worldPalette.mode.isChildren
          ? context.l10n.openPlayBox
          : context.l10n.openArmory,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: () {
          if (sl.isRegistered<AudioService>()) {
            sl<AudioService>().playSfx(SoundEffect.tap);
          }
          widget.onTap();
        },
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 90),
          offset: Offset(0, _pressed ? 0.12 : 0),
          child: Container(
            width: 62,
            height: 58,
            decoration: BoxDecoration(
              color: shadow,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Container(
              margin: EdgeInsets.only(bottom: _pressed ? 2 : 5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.color,
                    Color.lerp(widget.color, Colors.black, 0.15)!,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
              ),
              child: Center(
                child: SvgAsset(
                  GameArt.of(context).icon(
                    context.worldPalette.mode.isChildren
                        ? GameIcon.chest
                        : GameIcon.armor,
                  ),
                  width: 34,
                  height: 34,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
