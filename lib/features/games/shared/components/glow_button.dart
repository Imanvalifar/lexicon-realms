import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:lexicon_realms/core/utils/persian_text.dart';
import 'package:material_ui/material_ui.dart';

/// Rounded, glowing tappable Flame component with cached TextPainter rendering,
/// 3D bottom lip, state highlighting and shake animation.
class GlowButton extends PositionComponent with TapCallbacks {
  GlowButton({
    required Vector2 position,
    required Vector2 size,
    required String label,
    required this.onPressed,
    this.subLabel,
    Color? color,
    this.fontSize = 30,
    this.textColor = Colors.white,
    this.borderRadius = 24,
    this.fontFamily = 'Fredoka',
  }) : label = label,
       color = color ?? const Color(0xFF312E81),
       super(
         position: position,
         size: size,
         anchor: Anchor.topLeft,
         priority: 50,
       );

  String label;
  String? subLabel;
  Color color;
  final VoidCallback onPressed;
  double fontSize;
  final Color textColor;
  final double borderRadius;
  final String fontFamily;

  bool enabled = true;
  bool highlightCorrect = false;
  bool highlightWrong = false;

  double _shakeTimer = 0;
  double _pressScale = 1.0;
  TextPainter? _labelPainter;
  TextPainter? _subPainter;
  String? _cachedLabel;
  String? _cachedSub;
  double? _cachedFontSize;

  void shake() => _shakeTimer = 0.38;

  void pulse() => _pressScale = 1.1;

  void _rebuildText() {
    if (_cachedLabel == label &&
        _cachedSub == subLabel &&
        _cachedFontSize == fontSize) {
      return;
    }
    _cachedLabel = label;
    _cachedSub = subLabel;
    _cachedFontSize = fontSize;

    _labelPainter?.dispose();
    _subPainter?.dispose();
    final width = math.max(1.0, size.x - 20);
    // A translation round can switch scripts independently of the UI locale.
    // Flame paints outside the app's inherited TextTheme.
    final direction = directionForText(label);
    _labelPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: textColor,
          fontSize: subLabel != null ? fontSize * 0.92 : fontSize,
          fontWeight: FontWeight.w700,
          fontFamily: fontFamily,
          fontFamilyFallback: const ['NotoSansArabic'],
          height: direction == TextDirection.rtl ? 1.3 : 1.1,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: direction,
      maxLines: subLabel != null ? 2 : null,
    )..layout(maxWidth: width);

    if (subLabel != null && subLabel!.isNotEmpty) {
      _subPainter = TextPainter(
        text: TextSpan(
          text: subLabel,
          style: TextStyle(
            color: textColor.withValues(alpha: 0.82),
            fontSize: fontSize * 0.58,
            fontWeight: FontWeight.w600,
            fontFamily: 'Nunito',
            fontFamilyFallback: const ['NotoSansArabic'],
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: directionForText(subLabel!),
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: width);
    } else {
      _subPainter = null;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_shakeTimer > 0) _shakeTimer = (_shakeTimer - dt).clamp(0.0, 1.0);
    _pressScale += (1.0 - _pressScale) * (dt * 14).clamp(0.0, 1.0);
  }

  @override
  void render(Canvas canvas) {
    _rebuildText();
    final actualShake = _shakeTimer > 0
        ? math.sin(_shakeTimer * 60) * 22 * _shakeTimer
        : 0.0;

    canvas.save();
    canvas.translate(size.x / 2 + actualShake, size.y / 2);
    canvas.scale(_pressScale);
    canvas.translate(-size.x / 2, -size.y / 2);

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Radius.circular(borderRadius),
    );
    final lipRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 6, size.x, size.y),
      Radius.circular(borderRadius),
    );

    final baseColor = highlightCorrect
        ? const Color(0xFF10B981)
        : highlightWrong
        ? const Color(0xFFEF4444)
        : color;

    // Drop lip / 3D base
    canvas.drawRRect(
      lipRect,
      Paint()..color = baseColor.withValues(alpha: 0.35),
    );
    // Outer glow
    canvas.drawRRect(
      rrect.inflate(4),
      Paint()..color = baseColor.withValues(alpha: enabled ? 0.22 : 0.08),
    );

    final isHighlighted = highlightCorrect || highlightWrong;
    final effectiveEnabled = enabled || isHighlighted;
    // Body gradient
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        colors: effectiveEnabled
            ? [Color.lerp(baseColor, Colors.white, 0.14)!, baseColor]
            : [
                baseColor.withValues(alpha: 0.45),
                baseColor.withValues(alpha: 0.45),
              ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rrect.outerRect);
    canvas.drawRRect(rrect, bodyPaint);

    // Crisp border
    canvas.drawRRect(
      rrect.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = highlightCorrect || highlightWrong ? 3.5 : 2.0
        ..color = Colors.white.withValues(alpha: enabled ? 0.28 : 0.12),
    );

    // Text layout centered
    final lp = _labelPainter!;
    final sp = _subPainter;
    final totalHeight = lp.height + (sp != null ? sp.height + 4 : 0);
    final fit = math.min(1.0, (size.y - 10) / math.max(1.0, totalHeight));
    canvas.translate(size.x / 2, size.y / 2);
    canvas.scale(fit);
    canvas.translate(-size.x / 2, -size.y / 2);
    var top = (size.y - totalHeight) / 2;
    lp.paint(canvas, Offset((size.x - lp.width) / 2, top));
    if (sp != null) {
      top += lp.height + 4;
      sp.paint(canvas, Offset((size.x - sp.width) / 2, top));
    }

    canvas.restore();
  }

  @override
  void onRemove() {
    _labelPainter?.dispose();
    _subPainter?.dispose();
    _labelPainter = null;
    _subPainter = null;
    _cachedLabel = null;
    super.onRemove();
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (!enabled) return;
    _pressScale = 0.94;
    onPressed();
  }
}
