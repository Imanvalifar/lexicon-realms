import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:xml/xml.dart';

/// Cached, offline SVG vector document parsed into paintable [SvgPathItem]s.
class ParsedSvg {
  const ParsedSvg({required this.viewBox, required this.paths});

  final Rect viewBox;
  final List<SvgPathItem> paths;
}

/// Linear or radial gradient definition resolved against a path's bounds.
class SvgGradient {
  const SvgGradient({
    required this.isRadial,
    required this.userSpaceOnUse,
    required this.colors,
    required this.stops,
    this.x1 = 0,
    this.y1 = 0,
    this.x2 = 1,
    this.y2 = 0,
    this.cx = 0.5,
    this.cy = 0.5,
    this.r = 0.5,
    this.fx = 0.5,
    this.fy = 0.5,
  });

  final bool isRadial;
  final bool userSpaceOnUse;
  final List<Color> colors;
  final List<double> stops;
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final double cx;
  final double cy;
  final double r;
  final double fx;
  final double fy;

  Shader createShader(Rect bounds) {
    if (userSpaceOnUse) {
      if (isRadial) {
        return ui.Gradient.radial(
          Offset(cx, cy),
          r <= 0 ? 0.001 : r,
          colors,
          stops,
        );
      }
      return ui.Gradient.linear(Offset(x1, y1), Offset(x2, y2), colors, stops);
    }
    if (isRadial) {
      return RadialGradient(
        center: Alignment(cx * 2 - 1, cy * 2 - 1),
        radius: r <= 0 ? 0.001 : r,
        focal: Alignment(fx * 2 - 1, fy * 2 - 1),
        colors: colors,
        stops: stops,
      ).createShader(bounds);
    }
    return LinearGradient(
      begin: Alignment(x1 * 2 - 1, y1 * 2 - 1),
      end: Alignment(x2 * 2 - 1, y2 * 2 - 1),
      colors: colors,
      stops: stops,
    ).createShader(bounds);
  }
}

class SvgPathItem {
  const SvgPathItem({
    required this.path,
    required this.color,
    required this.fillType,
    this.gradient,
    this.strokeColor,
    this.strokeWidth = 0,
    this.strokeCap = StrokeCap.round,
    this.strokeJoin = StrokeJoin.round,
    this.paintStrokeFirst = false,
    this.hasFill = true,
  });

  final Path path;
  final Color color;
  final PathFillType fillType;
  final SvgGradient? gradient;
  final Color? strokeColor;
  final double strokeWidth;
  final StrokeCap strokeCap;
  final StrokeJoin strokeJoin;
  final bool paintStrokeFirst;
  final bool hasFill;
}

/// Loads, parses, and caches SVG assets from [rootBundle] using `package:xml`
/// so crisp vector game and character assets render offline with zero extra
/// dependencies. Supports paths, basic shapes, group transforms, strokes,
/// linear/radial gradients, and opacity.
class SvgPictureCache {
  SvgPictureCache._();

  static final Map<String, Future<ParsedSvg>> _cache = {};

  static Future<ParsedSvg> load(String assetPath) {
    return _cache.putIfAbsent(assetPath, () => _parseAsset(assetPath));
  }

  static Future<ParsedSvg> _parseAsset(String assetPath) async {
    final raw = await rootBundle.loadString(assetPath);
    return parseString(raw);
  }

  static ParsedSvg parseString(String svgXml) {
    final doc = XmlDocument.parse(svgXml);
    final root = doc.rootElement;
    final viewBox = _parseViewBox(root);

    final gradients = <String, SvgGradient>{};
    for (final el in root.descendants.whereType<XmlElement>()) {
      final tag = el.name.local;
      if (tag != 'linearGradient' && tag != 'radialGradient') continue;
      final id = el.getAttribute('id');
      if (id == null || id.isEmpty) continue;
      final parsed = _parseGradient(el, isRadial: tag == 'radialGradient');
      if (parsed != null) gradients[id] = parsed;
    }

    const drawableTags = {
      'path',
      'circle',
      'ellipse',
      'rect',
      'polygon',
      'polyline',
    };
    final items = <SvgPathItem>[];

    for (final el in root.descendants.whereType<XmlElement>()) {
      if (!drawableTags.contains(el.name.local)) continue;
      // Skip shapes inside <defs> (templates only).
      if (el.ancestors.whereType<XmlElement>().any(
        (a) => a.name.local == 'defs',
      )) {
        continue;
      }

      final rawPath = _pathForElement(el);
      if (rawPath == null) continue;

      final opacity = _inheritedOpacity(el).clamp(0.0, 1.0);
      final fillAttr = _inheritedAttr(el, 'fill') ?? '#000000';
      final fillOpacity =
          (double.tryParse(_inheritedAttr(el, 'fill-opacity') ?? '1') ?? 1.0)
              .clamp(0.0, 1.0) *
          opacity;

      SvgGradient? gradient;
      var color = Colors.black.withValues(alpha: fillOpacity);
      var hasFill = true;
      if (fillAttr.trim() == 'none') {
        hasFill = false;
      } else if (fillAttr.trim().startsWith('url(')) {
        final id = RegExp(r'url\(\s*#([^\)\s]+)\s*\)')
            .firstMatch(fillAttr)
            ?.group(1);
        final base = id == null ? null : gradients[id];
        if (base != null && base.colors.length >= 2) {
          gradient = SvgGradient(
            isRadial: base.isRadial,
            userSpaceOnUse: base.userSpaceOnUse,
            x1: base.x1,
            y1: base.y1,
            x2: base.x2,
            y2: base.y2,
            cx: base.cx,
            cy: base.cy,
            r: base.r,
            fx: base.fx,
            fy: base.fy,
            colors: [
              for (final c in base.colors)
                c.withValues(alpha: c.a * fillOpacity),
            ],
            stops: base.stops,
          );
          color = Colors.white.withValues(alpha: fillOpacity);
        } else {
          hasFill = false;
        }
      } else {
        color = _parseHexColor(fillAttr).withValues(alpha: fillOpacity);
      }

      final strokeAttr = _inheritedAttr(el, 'stroke');
      final strokeWidthRaw =
          double.tryParse(_inheritedAttr(el, 'stroke-width') ?? '1') ?? 1.0;
      final strokeOpacity =
          (double.tryParse(_inheritedAttr(el, 'stroke-opacity') ?? '1') ?? 1.0)
              .clamp(0.0, 1.0) *
          opacity;
      final hasStroke =
          strokeAttr != null &&
          strokeAttr.trim() != 'none' &&
          !strokeAttr.trim().startsWith('url(') &&
          strokeWidthRaw > 0 &&
          strokeOpacity > 0;

      if (!hasFill && !hasStroke) continue;

      final fillRule = _inheritedAttr(el, 'fill-rule');
      final fillType = fillRule == 'evenodd'
          ? PathFillType.evenOdd
          : PathFillType.nonZero;
      rawPath.fillType = fillType;

      // Bake ancestor + element transforms directly into path geometry.
      final transform = _inheritedTransform(el);
      final transformScale = math.sqrt(
        (transform.a * transform.d - transform.b * transform.c).abs(),
      );
      final path = transform.isIdentity
          ? rawPath
          : rawPath.transform(transform.toMatrix4().storage);

      final strokeCapStr = _inheritedAttr(el, 'stroke-linecap');
      final strokeJoinStr = _inheritedAttr(el, 'stroke-linejoin');
      final paintOrder = _inheritedAttr(el, 'paint-order') ?? '';

      items.add(
        SvgPathItem(
          path: path,
          color: color,
          fillType: fillType,
          gradient: gradient,
          hasFill: hasFill,
          strokeColor: hasStroke
              ? _parseHexColor(strokeAttr).withValues(alpha: strokeOpacity)
              : null,
          strokeWidth: hasStroke
              ? strokeWidthRaw *
                    (transformScale.isFinite && transformScale > 0
                        ? transformScale
                        : 1.0)
              : 0,
          strokeCap: strokeCapStr == 'butt'
              ? StrokeCap.butt
              : strokeCapStr == 'square'
              ? StrokeCap.square
              : StrokeCap.round,
          strokeJoin: strokeJoinStr == 'miter'
              ? StrokeJoin.miter
              : strokeJoinStr == 'bevel'
              ? StrokeJoin.bevel
              : StrokeJoin.round,
          paintStrokeFirst: paintOrder.trimLeft().startsWith('stroke'),
        ),
      );
    }

    return ParsedSvg(viewBox: viewBox, paths: items);
  }

  static Path? _pathForElement(XmlElement el) {
    switch (el.name.local) {
      case 'path':
        final d = el.getAttribute('d');
        if (d == null || d.isEmpty) return null;
        return _parsePathData(d);
      case 'circle':
        final cx = double.tryParse(el.getAttribute('cx') ?? '0') ?? 0;
        final cy = double.tryParse(el.getAttribute('cy') ?? '0') ?? 0;
        final r = double.tryParse(el.getAttribute('r') ?? '0') ?? 0;
        if (r <= 0) return null;
        return Path()
          ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
      case 'ellipse':
        final cx = double.tryParse(el.getAttribute('cx') ?? '0') ?? 0;
        final cy = double.tryParse(el.getAttribute('cy') ?? '0') ?? 0;
        final rx = double.tryParse(el.getAttribute('rx') ?? '0') ?? 0;
        final ry = double.tryParse(el.getAttribute('ry') ?? '0') ?? 0;
        if (rx <= 0 || ry <= 0) return null;
        return Path()..addOval(
          Rect.fromCenter(
            center: Offset(cx, cy),
            width: rx * 2,
            height: ry * 2,
          ),
        );
      case 'rect':
        final x = double.tryParse(el.getAttribute('x') ?? '0') ?? 0;
        final y = double.tryParse(el.getAttribute('y') ?? '0') ?? 0;
        final w = double.tryParse(el.getAttribute('width') ?? '0') ?? 0;
        final h = double.tryParse(el.getAttribute('height') ?? '0') ?? 0;
        if (w <= 0 || h <= 0) return null;
        final rx =
            double.tryParse(
              el.getAttribute('rx') ?? el.getAttribute('ry') ?? '0',
            ) ??
            0;
        final ry =
            double.tryParse(
              el.getAttribute('ry') ?? el.getAttribute('rx') ?? '0',
            ) ??
            0;
        final rect = Rect.fromLTWH(x, y, w, h);
        return Path()..addRRect(
          RRect.fromRectAndCorners(
            rect,
            topLeft: Radius.elliptical(rx, ry),
            topRight: Radius.elliptical(rx, ry),
            bottomLeft: Radius.elliptical(rx, ry),
            bottomRight: Radius.elliptical(rx, ry),
          ),
        );
      case 'polygon':
      case 'polyline':
        final raw = el.getAttribute('points') ?? '';
        final nums = RegExp(r'-?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?')
            .allMatches(raw)
            .map((m) => double.parse(m.group(0)!))
            .toList();
        if (nums.length < 4) return null;
        final path = Path()..moveTo(nums[0], nums[1]);
        for (var i = 2; i + 1 < nums.length; i += 2) {
          path.lineTo(nums[i], nums[i + 1]);
        }
        if (el.name.local == 'polygon') path.close();
        return path;
    }
    return null;
  }

  static SvgGradient? _parseGradient(XmlElement el, {required bool isRadial}) {
    final userSpace = el.getAttribute('gradientUnits') == 'userSpaceOnUse';
    double coord(String name, double fallback) {
      final raw = el.getAttribute(name);
      if (raw == null || raw.isEmpty) return fallback;
      final v = double.tryParse(raw.replaceAll('%', '')) ?? fallback;
      return raw.endsWith('%') ? v / 100.0 : v;
    }

    final stops = <double>[];
    final colors = <Color>[];
    for (final stop in el.children.whereType<XmlElement>()) {
      if (stop.name.local != 'stop') continue;
      final rawOffset = stop.getAttribute('offset') ?? '0';
      var offset = double.tryParse(rawOffset.replaceAll('%', '')) ?? 0;
      if (rawOffset.endsWith('%')) offset /= 100;
      offset = offset.clamp(0.0, 1.0);
      final style = stop.getAttribute('style') ?? '';
      final styleColor = RegExp(r'stop-color\s*:\s*([^;]+)')
          .firstMatch(style)
          ?.group(1)
          ?.trim();
      final styleOpacity = RegExp(r'stop-opacity\s*:\s*([^;]+)')
          .firstMatch(style)
          ?.group(1)
          ?.trim();
      final colorStr =
          stop.getAttribute('stop-color') ?? styleColor ?? '#000000';
      final opacityStr =
          stop.getAttribute('stop-opacity') ?? styleOpacity ?? '1';
      final stopAlpha = (double.tryParse(opacityStr) ?? 1.0).clamp(0.0, 1.0);
      colors.add(_parseHexColor(colorStr).withValues(alpha: stopAlpha));
      stops.add(stops.isEmpty ? offset : math.max(offset, stops.last));
    }
    if (colors.length < 2) return null;

    return SvgGradient(
      isRadial: isRadial,
      userSpaceOnUse: userSpace,
      colors: colors,
      stops: stops,
      x1: coord('x1', 0),
      y1: coord('y1', 0),
      x2: coord('x2', 1),
      y2: coord('y2', 0),
      cx: coord('cx', 0.5),
      cy: coord('cy', 0.5),
      r: coord('r', 0.5),
      fx: coord('fx', coord('cx', 0.5)),
      fy: coord('fy', coord('cy', 0.5)),
    );
  }

  static String? _inheritedAttr(XmlElement el, String name) {
    XmlElement? cur = el;
    while (cur != null) {
      final value = cur.getAttribute(name);
      if (value != null) return value;
      final style = cur.getAttribute('style');
      if (style != null) {
        final match = RegExp(
          '(?:^|;)\\s*${RegExp.escape(name)}\\s*:\\s*([^;]+)',
        ).firstMatch(style);
        if (match != null) return match.group(1)!.trim();
      }
      final parent = cur.parent;
      cur = parent is XmlElement ? parent : null;
    }
    return null;
  }

  static double _inheritedOpacity(XmlElement el) {
    var result = 1.0;
    XmlElement? cur = el;
    while (cur != null) {
      final raw = cur.getAttribute('opacity');
      if (raw != null) result *= double.tryParse(raw) ?? 1.0;
      final parent = cur.parent;
      cur = parent is XmlElement ? parent : null;
    }
    return result;
  }

  static _Affine _inheritedTransform(XmlElement el) {
    final chain = <XmlElement>[];
    XmlElement? cur = el;
    while (cur != null) {
      chain.add(cur);
      final parent = cur.parent;
      cur = parent is XmlElement ? parent : null;
    }
    var result = const _Affine.identity();
    for (final element in chain.reversed) {
      final t = element.getAttribute('transform');
      if (t != null && t.isNotEmpty) {
        result = result.multiply(_parseTransformList(t));
      }
    }
    return result;
  }

  static _Affine _parseTransformList(String raw) {
    var result = const _Affine.identity();
    final re = RegExp(r'([a-zA-Z]+)\s*\(([^)]*)\)');
    for (final m in re.allMatches(raw)) {
      final type = m.group(1)!;
      final nums = RegExp(r'-?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?')
          .allMatches(m.group(2)!)
          .map((x) => double.parse(x.group(0)!))
          .toList();
      _Affine local = const _Affine.identity();
      switch (type) {
        case 'translate':
          local = _Affine(
            1,
            0,
            0,
            1,
            nums.isNotEmpty ? nums[0] : 0,
            nums.length > 1 ? nums[1] : 0,
          );
        case 'scale':
          final sx = nums.isNotEmpty ? nums[0] : 1.0;
          local = _Affine(sx, 0, 0, nums.length > 1 ? nums[1] : sx, 0, 0);
        case 'rotate':
          if (nums.isNotEmpty) {
            final rad = nums[0] * math.pi / 180;
            final cos = math.cos(rad);
            final sin = math.sin(rad);
            final rot = _Affine(cos, sin, -sin, cos, 0, 0);
            if (nums.length >= 3) {
              local = _Affine.translation(
                nums[1],
                nums[2],
              ).multiply(rot).multiply(_Affine.translation(-nums[1], -nums[2]));
            } else {
              local = rot;
            }
          }
        case 'matrix':
          if (nums.length >= 6) {
            local = _Affine(
              nums[0],
              nums[1],
              nums[2],
              nums[3],
              nums[4],
              nums[5],
            );
          }
        case 'skewX':
          if (nums.isNotEmpty) {
            local = _Affine(1, 0, math.tan(nums[0] * math.pi / 180), 1, 0, 0);
          }
        case 'skewY':
          if (nums.isNotEmpty) {
            local = _Affine(1, math.tan(nums[0] * math.pi / 180), 0, 1, 0, 0);
          }
      }
      result = result.multiply(local);
    }
    return result;
  }

  static Rect _parseViewBox(XmlElement root) {
    final vb = root.getAttribute('viewBox');
    if (vb != null) {
      final parts = vb
          .trim()
          .split(RegExp(r'[\s,]+'))
          .map(double.tryParse)
          .whereType<double>()
          .toList();
      if (parts.length == 4) {
        return Rect.fromLTWH(parts[0], parts[1], parts[2], parts[3]);
      }
    }
    final w = double.tryParse(root.getAttribute('width') ?? '') ?? 64;
    final h = double.tryParse(root.getAttribute('height') ?? '') ?? 64;
    return Rect.fromLTWH(0, 0, w, h);
  }

  static Color _parseHexColor(String hex) {
    var clean = hex.trim();
    if (clean.startsWith('rgb(')) {
      final nums = RegExp(r'\d+')
          .allMatches(clean)
          .map((m) => int.parse(m.group(0)!))
          .toList();
      if (nums.length >= 3) {
        return Color.fromARGB(
          255,
          nums[0].clamp(0, 255),
          nums[1].clamp(0, 255),
          nums[2].clamp(0, 255),
        );
      }
    }
    if (clean.startsWith('#')) clean = clean.substring(1);
    if (clean.length == 3) {
      clean = clean.split('').map((c) => '$c$c').join();
    }
    if (clean.length == 6) {
      final v = int.tryParse(clean, radix: 16) ?? 0;
      return Color(0xFF000000 | v);
    }
    if (clean.length == 8) {
      final v = int.tryParse(clean, radix: 16) ?? 0;
      return Color(v);
    }
    return Colors.black;
  }

  static final RegExp _tokenRe = RegExp(
    r'[MLHVCSQTAZmlhvcsqtaz]|-?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?',
  );
  static final RegExp _cmdRe = RegExp(r'^[MLHVCSQTAZmlhvcsqtaz]$');

  static Path _parsePathData(String d) {
    final path = Path();
    final tokens = _tokenRe.allMatches(d).map((m) => m.group(0)!).toList();
    var i = 0;
    var cmd = '';
    var cx = 0.0;
    var cy = 0.0;
    var lastCx = 0.0;
    var lastCy = 0.0;

    bool hasMore() => i < tokens.length && !_cmdRe.hasMatch(tokens[i]);
    double next() => double.parse(tokens[i++]);
    bool isRel() => cmd == cmd.toLowerCase();

    while (i < tokens.length) {
      if (_cmdRe.hasMatch(tokens[i])) {
        cmd = tokens[i++];
      }
      if (cmd.isEmpty) break;
      if (cmd == 'Z' || cmd == 'z') {
        path.close();
        cx = lastCx;
        cy = lastCy;
        continue;
      }
      if (!hasMore()) break;

      final rel = isRel();
      switch (cmd.toUpperCase()) {
        case 'M':
          final x = next() * (rel ? 1 : 1) + (rel ? cx : 0);
          final y = next() * (rel ? 1 : 1) + (rel ? cy : 0);
          cx = x;
          cy = y;
          lastCx = x;
          lastCy = y;
          path.moveTo(x, y);
          cmd = rel ? 'l' : 'L';
        case 'L':
          cx = next() + (rel ? cx : 0);
          cy = next() + (rel ? cy : 0);
          path.lineTo(cx, cy);
        case 'H':
          cx = next() + (rel ? cx : 0);
          path.lineTo(cx, cy);
        case 'V':
          cy = next() + (rel ? cy : 0);
          path.lineTo(cx, cy);
        case 'C':
          final x1 = next() + (rel ? cx : 0);
          final y1 = next() + (rel ? cy : 0);
          final x2 = next() + (rel ? cx : 0);
          final y2 = next() + (rel ? cy : 0);
          final x = next() + (rel ? cx : 0);
          final y = next() + (rel ? cy : 0);
          lastCx = x2;
          lastCy = y2;
          path.cubicTo(x1, y1, x2, y2, x, y);
          cx = x;
          cy = y;
        case 'S':
          final x1 = 2 * cx - lastCx;
          final y1 = 2 * cy - lastCy;
          final x2 = next() + (rel ? cx : 0);
          final y2 = next() + (rel ? cy : 0);
          final x = next() + (rel ? cx : 0);
          final y = next() + (rel ? cy : 0);
          lastCx = x2;
          lastCy = y2;
          path.cubicTo(x1, y1, x2, y2, x, y);
          cx = x;
          cy = y;
        case 'Q':
          final x1 = next() + (rel ? cx : 0);
          final y1 = next() + (rel ? cy : 0);
          final x = next() + (rel ? cx : 0);
          final y = next() + (rel ? cy : 0);
          lastCx = x1;
          lastCy = y1;
          path.quadraticBezierTo(x1, y1, x, y);
          cx = x;
          cy = y;
        case 'T':
          final x1 = 2 * cx - lastCx;
          final y1 = 2 * cy - lastCy;
          final x = next() + (rel ? cx : 0);
          final y = next() + (rel ? cy : 0);
          lastCx = x1;
          lastCy = y1;
          path.quadraticBezierTo(x1, y1, x, y);
          cx = x;
          cy = y;
        case 'A':
          final rx = next().abs();
          final ry = next().abs();
          final rot = next() * math.pi / 180;
          final largeArc = next().round() != 0;
          final sweep = next().round() != 0;
          final x = next() + (rel ? cx : 0);
          final y = next() + (rel ? cy : 0);
          _addArc(path, cx, cy, x, y, rx, ry, rot, largeArc, sweep);
          cx = x;
          cy = y;
        default:
          i++;
      }
    }
    return path;
  }

  /// Converts an SVG endpoint-parameterized elliptical arc into cubic segments.
  static void _addArc(
    Path path,
    double x0,
    double y0,
    double x,
    double y,
    double rx,
    double ry,
    double phi,
    bool largeArc,
    bool sweep,
  ) {
    if (rx < 1e-6 ||
        ry < 1e-6 ||
        (x0 - x).abs() < 1e-9 && (y0 - y).abs() < 1e-9) {
      path.lineTo(x, y);
      return;
    }
    final cosPhi = math.cos(phi);
    final sinPhi = math.sin(phi);
    final dx = (x0 - x) / 2;
    final dy = (y0 - y) / 2;
    final x1p = cosPhi * dx + sinPhi * dy;
    final y1p = -sinPhi * dx + cosPhi * dy;
    var rx2 = rx * rx;
    var ry2 = ry * ry;
    final lambda = (x1p * x1p) / rx2 + (y1p * y1p) / ry2;
    if (lambda > 1) {
      final s = math.sqrt(lambda);
      rx *= s;
      ry *= s;
      rx2 = rx * rx;
      ry2 = ry * ry;
    }
    final num = math.max(0.0, rx2 * ry2 - rx2 * y1p * y1p - ry2 * x1p * x1p);
    final den = rx2 * y1p * y1p + ry2 * x1p * x1p;
    var coef = den == 0 ? 0.0 : math.sqrt(num / den);
    if (largeArc == sweep) coef = -coef;
    final cxp = coef * (rx * y1p) / ry;
    final cyp = coef * (-ry * x1p) / rx;
    final cx = cosPhi * cxp - sinPhi * cyp + (x0 + x) / 2;
    final cy = sinPhi * cxp + cosPhi * cyp + (y0 + y) / 2;

    double angle(double ux, double uy, double vx, double vy) {
      final dot = ux * vx + uy * vy;
      final len = math.sqrt((ux * ux + uy * uy) * (vx * vx + vy * vy));
      var a = math.acos((dot / (len == 0 ? 1 : len)).clamp(-1.0, 1.0));
      if (ux * vy - uy * vx < 0) a = -a;
      return a;
    }

    final theta1 = angle(1, 0, (x1p - cxp) / rx, (y1p - cyp) / ry);
    var delta = angle(
      (x1p - cxp) / rx,
      (y1p - cyp) / ry,
      (-x1p - cxp) / rx,
      (-y1p - cyp) / ry,
    );
    if (!sweep && delta > 0) delta -= 2 * math.pi;
    if (sweep && delta < 0) delta += 2 * math.pi;

    final segments = (delta.abs() / (math.pi / 2)).ceil().clamp(1, 4);
    final step = delta / segments;
    var t = theta1;
    for (var s = 0; s < segments; s++) {
      final t2 = t + step;
      final alpha = (4 / 3) * math.tan((t2 - t) / 4);
      Offset pointAt(double u) => Offset(
        cx + rx * math.cos(u) * cosPhi - ry * math.sin(u) * sinPhi,
        cy + rx * math.cos(u) * sinPhi + ry * math.sin(u) * cosPhi,
      );
      Offset derivAt(double u) => Offset(
        -rx * math.sin(u) * cosPhi - ry * math.cos(u) * sinPhi,
        -rx * math.sin(u) * sinPhi + ry * math.cos(u) * cosPhi,
      );
      final p1 = pointAt(t);
      final p2 = pointAt(t2);
      final d1 = derivAt(t);
      final d2 = derivAt(t2);
      path.cubicTo(
        p1.dx + alpha * d1.dx,
        p1.dy + alpha * d1.dy,
        p2.dx - alpha * d2.dx,
        p2.dy - alpha * d2.dy,
        p2.dx,
        p2.dy,
      );
      t = t2;
    }
  }

  /// Renders a [ParsedSvg] onto [canvas] fitted into [bounds].
  static void paintInto(
    Canvas canvas,
    ParsedSvg svg,
    Rect bounds, {
    BoxFit fit = BoxFit.contain,
    ColorFilter? colorFilter,
    double opacity = 1.0,
  }) {
    final vb = svg.viewBox;
    if (vb.width <= 0 || vb.height <= 0 || bounds.isEmpty) return;

    final fitted = applyBoxFit(fit, vb.size, bounds.size);
    final dstSize = fitted.destination;
    final sx = dstSize.width / vb.width;
    final sy = dstSize.height / vb.height;
    final dx = bounds.left + (bounds.width - dstSize.width) / 2 - vb.left * sx;
    final dy = bounds.top + (bounds.height - dstSize.height) / 2 - vb.top * sy;

    canvas.save();
    if (opacity < 0.999) {
      canvas.saveLayer(
        bounds,
        Paint()
          ..color = Colors.white.withValues(alpha: opacity.clamp(0.0, 1.0)),
      );
    }
    canvas.translate(dx, dy);
    canvas.scale(sx, sy);
    for (final item in svg.paths) {
      _paintItem(canvas, item, colorFilter);
    }
    if (opacity < 0.999) canvas.restore();
    canvas.restore();
  }

  static void _paintItem(
    Canvas canvas,
    SvgPathItem item,
    ColorFilter? colorFilter,
  ) {
    Paint buildPaint({required bool stroke}) {
      final paint = Paint()
        ..style = stroke ? PaintingStyle.stroke : PaintingStyle.fill
        ..isAntiAlias = true;
      if (!stroke) {
        paint.color = item.color;
        if (item.gradient != null) {
          paint.shader = item.gradient!.createShader(item.path.getBounds());
        }
      } else {
        paint.color = item.strokeColor ?? Colors.transparent;
        paint.strokeWidth = item.strokeWidth;
        paint.strokeCap = item.strokeCap;
        paint.strokeJoin = item.strokeJoin;
      }
      if (colorFilter != null) paint.colorFilter = colorFilter;
      return paint;
    }

    final hasStroke = item.strokeColor != null && item.strokeWidth > 0;
    if (item.paintStrokeFirst) {
      if (hasStroke) canvas.drawPath(item.path, buildPaint(stroke: true));
      if (item.hasFill) canvas.drawPath(item.path, buildPaint(stroke: false));
    } else {
      if (item.hasFill) canvas.drawPath(item.path, buildPaint(stroke: false));
      if (hasStroke) canvas.drawPath(item.path, buildPaint(stroke: true));
    }
  }
}

class _Affine {
  const _Affine(this.a, this.b, this.c, this.d, this.e, this.f);
  const _Affine.identity() : a = 1, b = 0, c = 0, d = 1, e = 0, f = 0;
  const _Affine.translation(double x, double y)
    : a = 1,
      b = 0,
      c = 0,
      d = 1,
      e = x,
      f = y;

  final double a, b, c, d, e, f;

  bool get isIdentity =>
      a == 1 && b == 0 && c == 0 && d == 1 && e == 0 && f == 0;

  _Affine multiply(_Affine o) => _Affine(
    a * o.a + c * o.b,
    b * o.a + d * o.b,
    a * o.c + c * o.d,
    b * o.c + d * o.d,
    a * o.e + c * o.f + e,
    b * o.e + d * o.f + f,
  );

  Matrix4 toMatrix4() =>
      Matrix4(a, b, 0, 0, c, d, 0, 0, 0, 0, 1, 0, e, f, 0, 1);
}
