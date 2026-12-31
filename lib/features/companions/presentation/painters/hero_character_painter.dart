import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:lexicon_realms/core/services/svg_picture_cache.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/presentation/models/hero_reaction.dart';
import 'package:material_ui/material_ui.dart';

import '../catalog/hero_visual_catalog.dart';
import 'foot_contact.dart';
import 'gear_painter.dart';

/// In-memory synchronous lookup for already-decoded [ParsedSvg] layers so
/// 60fps [CustomPainter] ticks never perform async work or rebuild widgets.
class HeroPartCache {
  HeroPartCache._();

  static final Map<String, ParsedSvg> _ready = {};

  // Only live rigs record pictures. Shop thumbnails stay on the normal
  // color-filterable path renderer. Keep enough layers for several actors.
  static const _pictureLimit = 24;
  static final _pictures = <ParsedSvg, ui.Picture>{};

  // CanvasKit replays every path in a Picture, even when only a layer's
  // transform changes. Rasterize the painted bounds once for small web rigs.
  // Keep the original SVG for zoomed views, filtered gear and native clients.
  static final _textures = <ParsedSvg, (ui.Image, Offset)>{};
  static final _pending = <ParsedSvg, Future<void>>{};
  static final _sampling = Paint()..filterQuality = FilterQuality.low;

  // The shop and CanvasKit share the same measured bounds. A short charm
  // should fill its thumbnail just as well as a full-length staff.
  static final _ink = Expando<Rect>();

  static Rect inkBounds(ParsedSvg svg) {
    final cached = _ink[svg];
    if (cached != null) return cached;
    Rect? bounds;
    for (final part in svg.paths) {
      final rect = part.path.getBounds().inflate(part.strokeWidth + 2);
      bounds = bounds == null ? rect : bounds.expandToInclude(rect);
    }
    final result = bounds ?? svg.viewBox;
    _ink[svg] = result;
    return result;
  }

  static Future<void> _prepareTexture(ParsedSvg svg) async {
    if (_textures.containsKey(svg) || svg.paths.isEmpty) return;
    await _pending
        .putIfAbsent(svg, () async {
          final box = inkBounds(svg);
          final origin = Offset(
            box.left.floorToDouble(),
            box.top.floorToDouble(),
          );
          final width = (box.right - origin.dx).ceil();
          final height = (box.bottom - origin.dy).ceil();
          if (width <= 0 || height <= 0 || width * height > 360 * 460) return;
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder)..translate(-origin.dx, -origin.dy);
          SvgPictureCache.paintInto(canvas, svg, svg.viewBox);
          final picture = recorder.endRecording();
          try {
            final image = await picture.toImage(width, height);
            if (_textures.length >= _pictureLimit) {
              _textures.remove(_textures.keys.first)?.$1.dispose();
            }
            _textures[svg] = (image, origin);
          } catch (error) {
            debugPrint('Keeping vector rig layer: $error');
          } finally {
            picture.dispose();
          }
        })
        .whenComplete(() {
          _pending.remove(svg);
        });
  }

  /// Called in the character's original coordinate space, after rig transforms.
  static void drawLayer(Canvas canvas, ParsedSvg svg, double scale) {
    final hit = kIsWeb && scale <= 1 ? _textures.remove(svg) : null;
    if (hit != null) {
      _textures[svg] = hit;
      canvas.drawImage(hit.$1, hit.$2, _sampling);
    } else {
      canvas.drawPicture(_pictureFor(svg));
    }
  }

  static ui.Picture _pictureFor(ParsedSvg svg) {
    final hit = _pictures.remove(svg);
    if (hit != null) {
      _pictures[svg] = hit;
      return hit;
    }
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    SvgPictureCache.paintInto(canvas, svg, svg.viewBox);
    final picture = recorder.endRecording();
    if (_pictures.length >= _pictureLimit) {
      _pictures.remove(_pictures.keys.first)?.dispose();
    }
    _pictures[svg] = picture;
    return picture;
  }

  static Map<String, ParsedSvg> peek(Iterable<String> paths) {
    final result = <String, ParsedSvg>{};
    for (final p in paths) {
      final svg = _ready[p];
      if (svg != null) result[p] = svg;
    }
    return result;
  }

  static Future<Map<String, ParsedSvg>> preload(Iterable<String> paths) async {
    final unique = paths.toSet().toList(growable: false);
    await Future.wait(
      unique.map((p) async {
        final svg = await SvgPictureCache.load(p);
        if (kIsWeb && unique.length > 1) await _prepareTexture(svg);
        _ready[p] = svg;
        return svg;
      }),
    );
    return Map<String, ParsedSvg>.unmodifiable(peek(paths));
  }
}

/// Rigged layered SVG character renderer.
///
/// All parts share a 360x460 coordinate space. Independent transform pivots
/// animate the cape/wings/halo, weapon arm, torso breathing, floating offhand,
/// head tilt, eye gaze and blinking without re-generating artwork.
class HeroCharacterPainter extends CustomPainter {
  const HeroCharacterPainter({
    required this.parts,
    required this.layer,
    required this.timeSec,
    required this.level,
    required this.primaryColor,
    required this.secondaryColor,
    this.reactionProgress = 0,
    this.reactionKind = HeroReaction.flourish,
    this.gaze = Offset.zero,
    this.showPedestal = true,
    this.contact,
    this.quality = 1,
    this.reserveReactionSpace = false,
    this.clock,
    this.reaction,
    super.repaint,
  });

  final Map<String, ParsedSvg> parts;
  final HeroLayerSpec layer;
  final double timeSec;
  final double quality;
  final bool reserveReactionSpace;
  final Stopwatch? clock;
  final Animation<double>? reaction;
  final int level;
  final Color primaryColor;
  final Color secondaryColor;

  /// 0 -> 1 progress of a one-shot tap reaction (0 means idle).
  final double reactionProgress;

  /// 0 = weapon flourish, 1 = joyful hop & hearts, 2 = spellcast burst.
  final HeroReaction reactionKind;
  final Offset gaze;
  final bool showPedestal;
  final FootContact? contact;

  static const Size _vbSize = Size(360, 460);

  @override
  void paint(Canvas canvas, Size size) {
    final floor = contact;
    final grounded = floor != null;
    final body = parts[layer.bodyPath];
    if (grounded && body == null) return;
    final sole = grounded ? FootContact.sole(body!, layer.isAnimal) : 406.0;
    final s = grounded
        ? math.min(size.height, size.width / FootContact.aspect) / 460
        : math.min(
            size.width / (_vbSize.width + (reserveReactionSpace ? 48 : 0)),
            size.height / (_vbSize.height + (reserveReactionSpace ? 46 : 0)),
          );
    final ox = (size.width - _vbSize.width * s) / 2;
    final oy = grounded
        ? size.height * FootContact.baseline - sole * s
        : size.height - _vbSize.height * s;
    final fitRect = Rect.fromLTWH(
      ox,
      oy,
      _vbSize.width * s,
      _vbSize.height * s,
    );

    final rp = (reaction?.value ?? reactionProgress).clamp(0.0, 1.0).toDouble();
    final active = rp > 0 && rp < 1;
    final pulse = active ? math.sin(math.pi * rp) : 0.0;
    final hop = reactionKind == HeroReaction.hop
        ? pulse * 34 * s
        : pulse * 10 * s;

    final elapsed = clock?.elapsedMicroseconds;
    final t = elapsed == null ? timeSec : elapsed / 1e6;
    final tier = CompanionSpec.tierForLevel(level);

    if (grounded) {
      floor.paint(
        canvas,
        Offset(size.width / 2, oy + sole * s),
        s,
        layer.isAnimal,
      );
    } else {
      _paintStand(canvas, ox, oy, s, t, pulse, hop, tier);
    }

    // Whole-body reaction hop + subtle rotation
    final rootTilt = active
        ? (reactionKind == HeroReaction.hop
              ? math.sin(rp * math.pi * 4) * 0.08
              : math.sin(rp * math.pi * 2) * 0.05)
        : math.sin(t * 0.9) * 0.008;

    void withRoot(VoidCallback body) {
      canvas.save();
      canvas.translate(ox + 180 * s, oy + sole * s);
      if (grounded) {
        // Lean and spring from the planted feet. Never rotate the soles
        // through the pavement or lift the shadow along with the body.
        canvas.skew(-rootTilt * .55, 0);
        if (active && reactionKind == HeroReaction.hop) {
          canvas.scale(1, 1 - .05 * math.sin(rp * math.pi * 2) * pulse);
        }
      } else {
        canvas.rotate(rootTilt);
        canvas.translate(0, -hop);
      }
      canvas.translate(-(ox + 180 * s), -(oy + sole * s));
      body();
      canvas.restore();
    }

    withRoot(() {
      // ── 2. Back layer (cape / wings / rotating arcane halo) ──────────
      if (layer.backPath != null) {
        final backPath = layer.backPath!;
        if (layer.isHalo) {
          _paintPart(
            canvas,
            backPath,
            fitRect,
            s,
            ox,
            oy,
            pivot: const Offset(180, 224),
            angle: t * 0.45,
          );
        } else if (layer.isWings) {
          _paintPart(
            canvas,
            backPath,
            fitRect,
            s,
            ox,
            oy,
            pivot: const Offset(180, 222),
            angle: math.sin(t * 1.6) * 0.03,
            scaleX: 1 + math.sin(t * 2.5) * 0.045,
            scaleY: 1 + math.cos(t * 2.5) * 0.02,
          );
        } else {
          _paintPart(
            canvas,
            backPath,
            fitRect,
            s,
            ox,
            oy,
            pivot: const Offset(180, 212),
            angle: math.sin(t * 1.5) * 0.032,
            scaleX: 1 + math.sin(t * 1.9 + 1) * 0.012,
            dy: 1.2 + math.sin(t * 2.5) * 1.4,
          );
        }
      }

      // ── 3. Torso, legs & boots (breathing) ───────────────────────────
      final breath = math.sin(t * 2.5);
      final bodyPivot = Offset(180, grounded ? sole : 396);
      final bodyStretch = breath * .011;
      final bodyDy = grounded ? 0.0 : breath * 1.5;
      _paintPart(
        canvas,
        layer.bodyPath,
        fitRect,
        s,
        ox,
        oy,
        pivot: bodyPivot,
        scaleY: 1 + bodyStretch,
        dy: bodyDy,
      );

      final costume = layer.costumePath;
      if (costume != null) {
        _paintPart(
          canvas,
          costume,
          fitRect,
          s,
          ox,
          oy,
          pivot: bodyPivot,
          scaleY: 1 + bodyStretch,
          dy: bodyDy,
        );
      }

      // ── 4. Right-hand items over the glove or paw ──────────────────
      if (layer.weaponPath != null) {
        // Follow the breathing wrist without stretching the item itself.
        const grip = Offset(264, 276);
        final swing = active
            ? (reactionKind == HeroReaction.cast
                  ? -math.sin(rp * math.pi) * 0.95
                  : -math.sin(rp * math.pi) *
                        0.62 *
                        math.cos(rp * math.pi * 1.5))
            : 0.0;
        // Keep cups, flowers and parasols visible beside the shoulder.
        final reach = layer.steadyGrip ? .12 : (grounded ? .46 : 1.0);
        _paintPart(
          canvas,
          layer.weaponPath!,
          fitRect,
          s,
          ox,
          oy,
          pivot: grip,
          angle: math.sin(t * 1.6 + 0.5) * 0.042 + swing * reach,
          dy: bodyDy + (grip.dy - bodyPivot.dy) * bodyStretch,
        );
      }

      final toy = layer.toyPath;
      if (toy != null) {
        // A plush toy bobs gently in front of the paw.
        _paintPart(
          canvas,
          toy,
          fitRect,
          s,
          ox,
          oy,
          pivot: const Offset(282, 280),
          angle: math.sin(t * 1.6) * 0.06,
          dy: breath * 2 - pulse * 8,
        );
      }

      // ── 5. Offhand (shield / grimoire / orb / lantern) ───────────────
      final offPath = layer.offhandPath;
      if (offPath != null) {
        final floats = layer.floatingOffhand;
        final offBob = floats
            ? math.sin(t * 2.2) * 5.0
            : math.sin(t * 2.5 + 1) * 2.0;
        if (floats) {
          final glowCenter = Offset(ox + 84 * s, oy + (240 + offBob) * s);
          canvas.drawCircle(
            glowCenter,
            48 * s,
            Paint()
              ..shader =
                  RadialGradient(
                    colors: [
                      secondaryColor.withValues(alpha: 0.32 + pulse * 0.2),
                      Colors.transparent,
                    ],
                  ).createShader(
                    Rect.fromCircle(center: glowCenter, radius: 48 * s),
                  ),
          );
        }
        _paintPart(
          canvas,
          offPath,
          fitRect,
          s,
          ox,
          oy,
          pivot: const Offset(96, 276),
          angle:
              (floats ? math.sin(t * 1.8) * 0.06 : -math.sin(t * 1.5) * 0.03) +
              (active && reactionKind == HeroReaction.cast ? pulse * 0.12 : 0),
          dy: offBob + breath * 1.2,
        );
      }

      // ── 6. Head, eyes & headgear sharing one head transform ──────────
      final headAngle =
          math.sin(t * 0.85) * 0.04 +
          (active ? math.sin(rp * math.pi * 4) * 0.1 : 0) +
          gaze.dx * 0.03;
      const headPivot = Offset(180, 190);
      final headDy = breath * 2.0 + math.sin(t * 1.3) * 0.8;

      void paintOnHead(String path, {Offset localShift = Offset.zero}) {
        _paintPart(
          canvas,
          path,
          fitRect,
          s,
          ox,
          oy,
          pivot: headPivot,
          angle: headAngle,
          localShift: localShift,
          dy: headDy,
        );
      }

      paintOnHead(layer.headPath);

      final blinkPhase = (t + 1.3) % 3.7;
      final doubleBlink = (t % 11.3) % 11.3;
      final isBlinking =
          blinkPhase < 0.13 || (doubleBlink > 7.86 && doubleBlink < 7.98);

      if (layer.enableBlink && isBlinking) {
        _drawClosedEye(
          canvas,
          _headToCanvas(
            layer.isAnimal ? const Offset(132, 132) : const Offset(157, 131),
            headPivot,
            headAngle,
            headDy,
            ox,
            oy,
            s,
          ),
          headAngle,
          s,
        );
        _drawClosedEye(
          canvas,
          _headToCanvas(
            layer.isAnimal ? const Offset(228, 132) : const Offset(203, 131),
            headPivot,
            headAngle,
            headDy,
            ox,
            oy,
            s,
          ),
          headAngle,
          s,
        );
      } else if (layer.eyesPath != null) {
        paintOnHead(
          layer.eyesPath!,
          localShift: Offset(gaze.dx * 3.0, gaze.dy * 2.4),
        );
      }

      if (layer.hatPath != null) paintOnHead(layer.hatPath!);
    });

    // ── 7. Reaction particle burst (stars or hearts) ────────────────────
    if (active) {
      final burstCenter = grounded
          ? Offset(ox + 267 * s, oy + 180 * s)
          : reactionKind == HeroReaction.cast
          ? Offset(ox + 248 * s, oy + 120 * s)
          : Offset(ox + 180 * s, oy + 150 * s);
      for (var i = 0; i < 14; i++) {
        final angle = -math.pi / 2 + (i - 6.5) * 0.32;
        final speed = 58.0 + (i % 4) * 18.0;
        final dist = speed * rp * s;
        final pos = Offset(
          burstCenter.dx + math.cos(angle) * dist,
          burstCenter.dy + math.sin(angle) * dist + 34 * rp * rp * s,
        );
        final alpha = ((1 - rp) * 0.95).clamp(0.0, 1.0);
        final color = i.isEven ? const Color(0xFFFDE047) : secondaryColor;
        if (reactionKind == HeroReaction.hop && i % 3 == 0) {
          _drawHeart(
            canvas,
            pos,
            8 * s * (0.7 + (i % 3) * 0.2),
            const Color(0xFFFB7185).withValues(alpha: alpha),
          );
        } else {
          _drawStar(
            canvas,
            pos,
            (5.5 + (i % 3) * 2) * s * (1 - rp * 0.4),
            color.withValues(alpha: alpha),
          );
        }
      }
    }
  }

  void _paintStand(
    Canvas canvas,
    double ox,
    double oy,
    double s,
    double t,
    double pulse,
    double hop,
    int tier,
  ) {
    // ── 1. Optional stone dais, contact shadow & arcane sigil ────────
    final groundCenter = Offset(ox + 180 * s, oy + 412 * s);
    if (showPedestal) {
      final daisW = 140 * s;
      final daisH = 36 * s;
      final daisDepth = 11 * s;
      canvas.drawOval(
        Rect.fromCenter(
          center: groundCenter.translate(0, daisDepth),
          width: daisW * 2.16,
          height: daisH * 2.2,
        ),
        Paint()..color = const Color(0xFF0B1124),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: groundCenter.translate(0, daisDepth * 0.55),
          width: daisW * 2.08,
          height: daisH * 2.08,
        ),
        Paint()..color = const Color(0xFF16203C),
      );
      final topRect = Rect.fromCenter(
        center: groundCenter,
        width: daisW * 2,
        height: daisH * 2,
      );
      canvas.drawOval(
        topRect,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF34426B), Color(0xFF1D2849)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(topRect),
      );
      canvas.drawOval(
        topRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * s
          ..color = secondaryColor.withValues(alpha: 0.38),
      );
    }
    final shadowW = (90 - 18 * (hop / (34 * s).clamp(1, 100))) * s;
    final shadowPaint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              Colors.black.withValues(alpha: 0.5),
              Colors.black.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCenter(
              center: groundCenter,
              width: shadowW * 2,
              height: 28 * s,
            ),
          );
    canvas.drawOval(
      Rect.fromCenter(center: groundCenter, width: shadowW * 2, height: 28 * s),
      shadowPaint,
    );

    final ringColor = layer.isHalo || layer.isWings
        ? const Color(0xFF67E8F9)
        : (tier >= 2 ? secondaryColor : primaryColor);
    final ringAlpha = (0.26 + tier * 0.05 + pulse * 0.35).clamp(0.0, 0.9);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 * s
      ..color = ringColor.withValues(alpha: ringAlpha);
    canvas.drawOval(
      Rect.fromCenter(center: groundCenter, width: 142 * s, height: 34 * s),
      ringPaint,
    );

    // Rotating rune ticks along the ground ellipse
    canvas.save();
    canvas.translate(groundCenter.dx, groundCenter.dy);
    canvas.scale(1, 0.24);
    for (var i = 0; i < 12; i++) {
      final a = (i / 12) * math.pi * 2 + t * 0.55;
      final r1 = 64 * s;
      final r2 = (i.isEven ? 73 : 69) * s;
      canvas.drawLine(
        Offset(math.cos(a) * r1, math.sin(a) * r1),
        Offset(math.cos(a) * r2, math.sin(a) * r2),
        ringPaint..strokeWidth = 2.6 * s,
      );
    }
    canvas.restore();

    // Soft ambient aura behind the hero, synced to class & gear
    final auraCenter = Offset(ox + 180 * s, oy + 245 * s);
    canvas.drawRect(
      Rect.fromCenter(center: auraCenter, width: 320 * s, height: 360 * s),
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                (layer.isWings ? const Color(0xFF38BDF8) : primaryColor)
                    .withValues(alpha: 0.16 + tier * 0.03 + pulse * 0.18),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCenter(
                center: auraCenter,
                width: 320 * s,
                height: 360 * s,
              ),
            ),
    );
  }

  void _paintPart(
    Canvas canvas,
    String path,
    Rect fitRect,
    double s,
    double ox,
    double oy, {
    required Offset pivot,
    double angle = 0,
    double scaleX = 1,
    double scaleY = 1,
    double dy = 0,
    Offset localShift = Offset.zero,
  }) {
    final svg = parts[path];
    if (svg == null) return;

    final px = ox + pivot.dx * s;
    final py = oy + pivot.dy * s;

    canvas.save();
    canvas.translate(px, py + dy * s);
    if (angle != 0) canvas.rotate(angle);
    if (localShift != Offset.zero) {
      canvas.translate(localShift.dx * s, localShift.dy * s);
    }
    canvas.scale(scaleX, scaleY);
    canvas.translate(-px, -py);

    // Each independently transformed layer uses the same 360x460 viewBox.
    canvas.translate(fitRect.left, fitRect.top);
    canvas.scale(s);
    HeroPartCache.drawLayer(canvas, svg, s);
    final accent = layer.accents[path];
    if (accent != null) {
      final seconds = clock == null
          ? timeSec
          : clock!.elapsedMicroseconds / 1e6;
      GearPainter.paint(canvas, accent, seconds, quality);
    }
    canvas.restore();
  }

  Offset _headToCanvas(
    Offset pt,
    Offset pivot,
    double angle,
    double dy,
    double ox,
    double oy,
    double s,
  ) {
    final dx = (pt.dx - pivot.dx) * s;
    final dyy = (pt.dy - pivot.dy) * s;
    final cosA = math.cos(angle);
    final sinA = math.sin(angle);
    return Offset(
      ox + pivot.dx * s + dx * cosA - dyy * sinA,
      oy + pivot.dy * s + dy * s + dx * sinA + dyy * cosA,
    );
  }

  void _drawClosedEye(Canvas canvas, Offset c, double angle, double s) {
    final path = Path()
      ..moveTo(-10 * s, -1 * s)
      ..quadraticBezierTo(0, 6 * s, 10 * s, -1 * s);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6 * s
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF2B1826),
    );
    canvas.restore();
  }

  void _drawStar(Canvas canvas, Offset center, double r, Color color) {
    if (r <= 0 || color.a <= 0) return;
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final rad = i.isEven ? r : r * 0.38;
      final a = i * math.pi / 4 - math.pi / 2;
      final x = center.dx + math.cos(a) * rad;
      final y = center.dy + math.sin(a) * rad;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawHeart(Canvas canvas, Offset c, double r, Color color) {
    if (color.a <= 0) return;
    final path = Path()
      ..moveTo(c.dx, c.dy + r * 0.9)
      ..cubicTo(
        c.dx - r * 1.5,
        c.dy - r * 0.1,
        c.dx - r * 0.7,
        c.dy - r * 1.2,
        c.dx,
        c.dy - r * 0.4,
      )
      ..cubicTo(
        c.dx + r * 0.7,
        c.dy - r * 1.2,
        c.dx + r * 1.5,
        c.dy - r * 0.1,
        c.dx,
        c.dy + r * 0.9,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant HeroCharacterPainter old) {
    return old.contact?.cast != contact?.cast ||
        old.quality != quality ||
        old.reserveReactionSpace != reserveReactionSpace ||
        old.timeSec != timeSec ||
        old.clock != clock ||
        old.reaction != reaction ||
        old.parts.length != parts.length ||
        old.layer != layer ||
        old.level != level ||
        old.reactionProgress != reactionProgress ||
        old.reactionKind != reactionKind ||
        old.gaze != gaze ||
        old.showPedestal != showPedestal;
  }
}
