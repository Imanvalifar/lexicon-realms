import 'package:material_ui/material_ui.dart';

import '../../app/di/service_locator.dart';
import '../../app/theme/app_colors.dart';
import '../services/audio_service.dart';

/// Tactile 3D-press game button with squash feedback and sound effect.
class JuicyButton extends StatefulWidget {
  const JuicyButton({
    super.key,
    required this.label,
    this.subtitle,
    this.onPressed,
    this.icon,
    this.color = AppColors.primary,
    this.shadowColor = AppColors.primaryDark,
    this.textColor = Colors.white,
    this.height = 58,
    this.width,
    this.fontSize = 19,
    this.radius = 20,
    this.enabled = true,
    this.loading = false,
    this.soundEffect = SoundEffect.tap,
  });

  final String label;

  /// Optional smaller second line rendered under [label] inside the button.
  final String? subtitle;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color shadowColor;
  final Color textColor;
  final double height;
  final double? width;
  final double fontSize;
  final double radius;
  final bool enabled;

  /// Shows a spinner inside the button and ignores taps while true.
  final bool loading;
  final SoundEffect soundEffect;

  @override
  State<JuicyButton> createState() => _JuicyButtonState();
}

class _JuicyButtonState extends State<JuicyButton> {
  bool _pressed = false;

  void _handleTap() {
    if (!widget.enabled || widget.loading) return;
    sl<AudioService>().playSfx(widget.soundEffect);
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isActive =
        widget.enabled && !widget.loading && widget.onPressed != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        if (!isActive) return;
        setState(() => _pressed = true);
      },
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: isActive ? _handleTap : null,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 90),
        offset: Offset(0, _pressed ? 0.12 : 0),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: widget.enabled || widget.loading ? 1.0 : 0.5,
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: widget.shadowColor,
              borderRadius: BorderRadius.circular(widget.radius),
            ),
            child: Container(
              margin: EdgeInsets.only(bottom: _pressed ? 2 : 5),
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(widget.radius),
                gradient: LinearGradient(
                  colors: [
                    Color.lerp(widget.color, Colors.white, 0.14)!,
                    widget.color,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.22), width: 1.5),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.loading) ...[
                    SizedBox(
                      width: widget.fontSize + 2,
                      height: widget.fontSize + 2,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: widget.textColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ] else if (widget.icon != null) ...[
                    Icon(widget.icon, color: widget.textColor, size: widget.fontSize + 4),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: widget.subtitle == null
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.label,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: widget.fontSize,
                            fontWeight: FontWeight.w900,
                            color: widget.textColor,
                            letterSpacing: 0.3,
                            height: 1.1,
                          ),
                        ),
                        if (widget.subtitle != null)
                          Text(
                            widget.subtitle!,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: (widget.fontSize - 8).clamp(10.0, 14.0),
                              fontWeight: FontWeight.w800,
                              color: widget.textColor.withValues(alpha: 0.92),
                              letterSpacing: 0.2,
                              height: 1.2,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
