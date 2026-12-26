import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter/services.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/games/shared/game_layout.dart';
import 'package:material_ui/material_ui.dart';

enum BackdropStyle { woods, crystal, sky, citadel }

/// Bespoke procedural parallax backdrop for each realm.
///
/// All procedural art is authored in a canonical 1280x720 space and scaled to
/// the actual [GameLayout] via a canvas transform, so it fills the entire
/// viewport in both portrait and landscape without letterboxing.
class WorldBackdrop extends Component {
  WorldBackdrop({
    this.stageId,
    required this.style,
    required this.layout,
    required super.priority,
    this.worldMode = WorldMode.adult,
  });

  final String? stageId;
  ui.Image? _scene;
  bool _removed = false;
  final _shade = Paint()..color = const Color(0x73100F29);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    if (stageId == null && worldMode.isAdult) return;
    // The first input must never wait for disk I/O or a platform codec.
    unawaited(_loadScene());
  }

  Future<void> _loadScene() async {
    try {
      final data = await rootBundle.load(RealmArt.path(stageId, children: worldMode.isChildren));
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      try {
        final image = (await codec.getNextFrame()).image;
        if (_removed) {
          image.dispose();
        } else {
          _scene = image;
        }
      } finally {
        codec.dispose();
      }
    } catch (error) {
      debugPrint('Using procedural background for $stageId: $error');
    }
  }

  @override
  void onRemove() {
    _removed = true;
    _scene?.dispose();
    _scene = null;
    super.onRemove();
  }

  final BackdropStyle style;
  final GameLayout layout;
  final WorldMode worldMode;

  static const double _designWidth = 1280;
  static const double _designHeight = 720;

  double _time = 0;
  late final List<_StarDot> _stars = List.generate(
    90,
    (i) {
      final rng = math.Random(i * 31 + 7);
      return _StarDot(
        x: rng.nextDouble() * 1280,
        y: rng.nextDouble() * 520,
        r: 0.8 + rng.nextDouble() * 1.9,
        phase: rng.nextDouble() * 6.28,
      );
    },
  );

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    // Draw full-bleed sky gradient in actual layout coordinates first so there
    // is never any edge gap, then scale the parallax art uniformly (cover)
    // centered horizontally so moons, stars, and clouds stay circular.
    final fullRect = Rect.fromLTWH(0, 0, layout.width, layout.height);
    final scene = _scene;
    if (scene != null) {
      paintImage(
        canvas: canvas,
        rect: fullRect,
        image: scene,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.low,
      );
      _shade.color = worldMode.isChildren
          ? const Color(0x33100F29)
          : const Color(0x73100F29);
      canvas.drawRect(fullRect, _shade);
      return;
    }
    final skyColors = worldMode.isChildren
        ? switch (style) {
            BackdropStyle.woods => [const Color(0xFF0284C7), const Color(0xFF0EA5E9), const Color(0xFF10B981)],
            BackdropStyle.crystal => [const Color(0xFF4F46E5), const Color(0xFF7C3AED), const Color(0xFF0EA5E9)],
            BackdropStyle.sky => [const Color(0xFF0284C7), const Color(0xFF38BDF8), const Color(0xFF7DD3FC)],
            BackdropStyle.citadel => [const Color(0xFF6D28D9), const Color(0xFF9333EA), const Color(0xFF1D4ED8)],
          }
        : switch (style) {
            BackdropStyle.woods => [const Color(0xFF071F2E), const Color(0xFF0B3D3B), const Color(0xFF052326)],
            BackdropStyle.crystal => [const Color(0xFF140B2E), const Color(0xFF2E1663), const Color(0xFF180A33)],
            BackdropStyle.sky => [const Color(0xFF091E3E), const Color(0xFF134E8A), const Color(0xFF1B2A52)],
            BackdropStyle.citadel => [const Color(0xFF1A0824), const Color(0xFF3B1030), const Color(0xFF170720)],
          };
    canvas.drawRect(
      fullRect,
      Paint()
        ..shader = LinearGradient(
          colors: skyColors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(fullRect),
    );

    final uniformScale = math.max(
      layout.width / _designWidth,
      layout.height / _designHeight,
    );
    final dx = (layout.width - _designWidth * uniformScale) / 2;
    final dy = layout.height - _designHeight * uniformScale;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(uniformScale, uniformScale);
    _renderDesign(canvas);
    canvas.restore();
  }

  void _renderDesign(Canvas canvas) {

    // 2. Nebula glow blobs
    _drawNebula(canvas, const Offset(960, 150), 340, _nebulaColor(style, 0).withValues(alpha: 0.22));
    _drawNebula(canvas, const Offset(250, 260), 290, _nebulaColor(style, 1).withValues(alpha: 0.18));

    // 3. Stars / embers
    for (final s in _stars) {
      final twinkle = (math.sin(_time * 2.2 + s.phase) + 1) / 2;
      canvas.drawCircle(
        Offset(s.x + math.sin(_time * 0.3 + s.phase) * 6, s.y),
        s.r,
        Paint()..color = Colors.white.withValues(alpha: 0.18 + twinkle * 0.5),
      );
    }

    // 4. Moon / glowing orb
    final moonX = style == BackdropStyle.citadel ? 1060.0 : 1020.0;
    final moonY = style == BackdropStyle.citadel ? 120.0 : 130.0;
    final moonColor = switch (style) {
      BackdropStyle.woods => const Color(0xFF6EE7B7),
      BackdropStyle.crystal => const Color(0xFFE879F9),
      BackdropStyle.sky => const Color(0xFF7DD3FC),
      BackdropStyle.citadel => const Color(0xFFF87171),
    };
    _drawNebula(canvas, Offset(moonX, moonY), 150, moonColor.withValues(alpha: 0.25));
    canvas.drawCircle(Offset(moonX, moonY), 52, Paint()..color = moonColor.withValues(alpha: 0.85));
    canvas.drawCircle(
      Offset(moonX - 14, moonY - 10),
      44,
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );

    // 5. Far and near parallax silhouettes
    switch (style) {
      case BackdropStyle.woods:
        _drawHills(canvas, baseY: 530, amplitude: 70, speed: 6, color: const Color(0xFF0B2E35), seed: 4);
        _drawHills(canvas, baseY: 620, amplitude: 55, speed: 12, color: const Color(0xFF072026), seed: 11);
        _drawPines(canvas, yBase: 650, color: const Color(0xFF041418));
      case BackdropStyle.crystal:
        _drawCavernSpires(canvas);
      case BackdropStyle.sky:
        _drawCloudBands(canvas);
      case BackdropStyle.citadel:
        _drawCitadelSpires(canvas);
    }
  }

  Color _nebulaColor(BackdropStyle s, int idx) {
    switch (s) {
      case BackdropStyle.woods:
        return idx == 0 ? const Color(0xFF10B981) : const Color(0xFF0EA5E9);
      case BackdropStyle.crystal:
        return idx == 0 ? const Color(0xFF8B5CF6) : const Color(0xFFEC4899);
      case BackdropStyle.sky:
        return idx == 0 ? const Color(0xFF38BDF8) : const Color(0xFF818CF8);
      case BackdropStyle.citadel:
        return idx == 0 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444);
    }
  }

  void _drawNebula(Canvas canvas, Offset center, double radius, Color color) {
    final r = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
        ).createShader(r),
    );
  }

  void _drawHills(Canvas canvas, {required double baseY, required double amplitude, required double speed, required Color color, required int seed}) {
    final path = Path()..moveTo(0, 720);
    final offset = (_time * speed) % 1280;
    for (double x = -40; x <= 1320; x += 20) {
      final worldX = x + offset * 0.0 + math.sin((x + offset) * 0.004 + seed) * 40;
      final y = baseY + math.sin(worldX * 0.006 + seed) * amplitude * 0.6 + math.cos(worldX * 0.013 + seed) * amplitude * 0.4;
      path.lineTo(x, y);
    }
    path.lineTo(1280, 720);
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawPines(Canvas canvas, {required double yBase, required Color color}) {
    final paint = Paint()..color = color;
    final shift = (_time * 10) % 90;
    for (double x = -90; x < 1370; x += 90) {
      final px = x - shift;
      final h = 80 + ((px * 13) % 70 + 70) % 70;
      final path = Path()
        ..moveTo(px, yBase - h)
        ..lineTo(px - 34, yBase)
        ..lineTo(px + 34, yBase)
        ..close();
      canvas.drawPath(path, paint);
      canvas.drawPath(
        Path()
          ..moveTo(px, yBase - h * 0.72)
          ..lineTo(px - 44, yBase - h * 0.2)
          ..lineTo(px + 44, yBase - h * 0.2)
          ..close(),
        paint,
      );
    }
    canvas.drawRect(Rect.fromLTWH(0, yBase - 4, 1280, 80), paint);
  }

  void _drawCavernSpires(Canvas canvas) {
    // Hanging stalactites and rising crystals
    final topPaint = Paint()..color = const Color(0xFF1B0D3C);
    for (var i = 0; i < 26; i++) {
      final x = i * 54.0 - ((_time * 5) % 54);
      final h = 60.0 + (i * 37 % 110);
      canvas.drawPath(
        Path()
          ..moveTo(x - 24, 0)
          ..lineTo(x + 24, 0)
          ..lineTo(x, h)
          ..close(),
        topPaint,
      );
    }
    final bottomPaint = Paint()..color = const Color(0xFF1F0D45);
    for (var i = 0; i < 22; i++) {
      final x = i * 64.0 - ((_time * 8) % 64);
      final h = 45.0 + (i * 53 % 95);
      canvas.drawPath(
        Path()
          ..moveTo(x - 32, 720)
          ..lineTo(x + 32, 720)
          ..lineTo(x, 720 - h)
          ..close(),
        bottomPaint,
      );
    }
  }

  void _drawCloudBands(Canvas canvas) {
    final cloudPaint = Paint()..color = const Color(0xFFBFDBFE).withValues(alpha: 0.12);
    for (var band = 0; band < 3; band++) {
      final baseY = 210.0 + band * 150;
      final speed = 14.0 + band * 10;
      for (var i = 0; i < 6; i++) {
        final x = ((i * 260.0 - _time * speed) % 1560 + 1560) % 1560 - 160;
        final cy = baseY + math.sin(i * 2.1 + band) * 24;
        canvas.drawCircle(Offset(x, cy), 46 + band * 8, cloudPaint);
        canvas.drawCircle(Offset(x + 45, cy - 14), 36 + band * 6, cloudPaint);
        canvas.drawCircle(Offset(x + 88, cy + 4), 40, cloudPaint);
      }
    }
    // Distant floating islands silhouettes
    final islandPaint = Paint()..color = const Color(0xFF1E3A8A).withValues(alpha: 0.65);
    for (var i = 0; i < 4; i++) {
      final ix = 140.0 + i * 340 - ((_time * 6) % 340);
      final iy = 480.0 + (i % 2) * 60 + math.sin(_time + i) * 6;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(ix, iy, 150, 24), const Radius.circular(12)),
        islandPaint,
      );
      canvas.drawPath(
        Path()
          ..moveTo(ix + 12, iy + 20)
          ..lineTo(ix + 138, iy + 20)
          ..lineTo(ix + 75, iy + 86)
          ..close(),
        islandPaint,
      );
    }
  }

  void _drawCitadelSpires(Canvas canvas) {
    final paint = Paint()..color = const Color(0xFF240A2E);
    final shift = (_time * 4) % 180;
    for (double x = -180; x < 1460; x += 180) {
      final px = x - shift;
      final h = 190 + ((px.abs() * 7) % 120);
      canvas.drawRect(Rect.fromLTWH(px, 720 - h, 110, h), paint);
      canvas.drawPath(
        Path()
          ..moveTo(px - 10, 720 - h)
          ..lineTo(px + 55, 720 - h - 70)
          ..lineTo(px + 120, 720 - h)
          ..close(),
        paint,
      );
    }
  }
}

class _StarDot {
  const _StarDot({required this.x, required this.y, required this.r, required this.phase});
  final double x;
  final double y;
  final double r;
  final double phase;
}
