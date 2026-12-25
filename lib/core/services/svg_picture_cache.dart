import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:xml/xml.dart';

class ParsedSvg {
  const ParsedSvg({
    required this.viewBox,
    required this.paths,
  });

  final Rect viewBox;
  final List<SvgPathItem> paths;
}

class SvgPathItem {
  const SvgPathItem({
    required this.path,
    required this.color,
    required this.fillType,
  });

  final Path path;
  final Color color;
  final PathFillType fillType;
}

/// Loads, parses, and caches SVG assets from [rootBundle] using `package:xml`
/// so crisp vector game assets render offline with zero extra dependencies.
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
    final items = <SvgPathItem>[];

    for (final el in root.descendants.whereType<XmlElement>()) {
      if (el.name.local != 'path') continue;
      final d = el.getAttribute('d');
      if (d == null || d.isEmpty) continue;
      final fillAttr = el.getAttribute('fill') ?? '#000000';
      if (fillAttr == 'none') continue;
      final opacityAttr = el.getAttribute('fill-opacity') ??
          el.getAttribute('opacity') ??
          '1';
      final opacity = double.tryParse(opacityAttr)?.clamp(0.0, 1.0) ?? 1.0;
      final color = _parseHexColor(fillAttr).withValues(alpha: opacity);
      final fillRule = el.getAttribute('fill-rule');
      final fillType = fillRule == 'evenodd'
          ? PathFillType.evenOdd
          : PathFillType.nonZero;
      final path = _parsePathData(d)..fillType = fillType;
      items.add(SvgPathItem(path: path, color: color, fillType: fillType));
    }

    return ParsedSvg(viewBox: viewBox, paths: items);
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
    if (clean.startsWith('#')) clean = clean.substring(1);
    if (clean.length == 3) {
      clean = clean.split('').map((c) => '$c$c').join();
    }
    if (clean.length == 6) {
      final v = int.tryParse(clean, radix: 16) ?? 0;
      return Color(0xFF000000 | v);
    }
    return Colors.black;
  }

  static final RegExp _tokenRe = RegExp(
    r'[MLCZmlcz]|-?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?',
  );

  static Path _parsePathData(String d) {
    final path = Path();
    final tokens = _tokenRe.allMatches(d).map((m) => m.group(0)!).toList();
    var i = 0;
    var cmd = '';
    var cx = 0.0;
    var cy = 0.0;

    double nextNum() => double.parse(tokens[i++]);
    bool hasMoreNums() =>
        i < tokens.length && !RegExp(r'^[MLCZmlcz]$').hasMatch(tokens[i]);

    while (i < tokens.length) {
      final tok = tokens[i];
      if (RegExp(r'^[MLCZmlcz]$').hasMatch(tok)) {
        cmd = tok;
        i++;
        if (cmd == 'Z' || cmd == 'z') {
          path.close();
          continue;
        }
      }
      if (!hasMoreNums()) continue;

      switch (cmd) {
        case 'M':
          cx = nextNum();
          cy = nextNum();
          path.moveTo(cx, cy);
          cmd = 'L';
        case 'm':
          cx += nextNum();
          cy += nextNum();
          path.moveTo(cx, cy);
          cmd = 'l';
        case 'L':
          cx = nextNum();
          cy = nextNum();
          path.lineTo(cx, cy);
        case 'l':
          cx += nextNum();
          cy += nextNum();
          path.lineTo(cx, cy);
        case 'C':
          final x1 = nextNum();
          final y1 = nextNum();
          final x2 = nextNum();
          final y2 = nextNum();
          cx = nextNum();
          cy = nextNum();
          path.cubicTo(x1, y1, x2, y2, cx, cy);
        case 'c':
          final x1 = cx + nextNum();
          final y1 = cy + nextNum();
          final x2 = cx + nextNum();
          final y2 = cy + nextNum();
          cx += nextNum();
          cy += nextNum();
          path.cubicTo(x1, y1, x2, y2, cx, cy);
        default:
          i++;
      }
    }
    return path;
  }

  /// Renders a [ParsedSvg] onto [canvas] fitted into [bounds].
  static void paintInto(
    Canvas canvas,
    ParsedSvg svg,
    Rect bounds, {
    BoxFit fit = BoxFit.contain,
    ColorFilter? colorFilter,
  }) {
    final vb = svg.viewBox;
    if (vb.width <= 0 || vb.height <= 0 || bounds.isEmpty) return;

    final fitted = applyBoxFit(fit, vb.size, bounds.size);
    final dstSize = fitted.destination;
    final sx = dstSize.width / vb.width;
    final sy = dstSize.height / vb.height;
    final dx = bounds.left + (bounds.width - dstSize.width) / 2 - vb.left * sx;
    final dy =
        bounds.top + (bounds.height - dstSize.height) / 2 - vb.top * sy;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(sx, sy);
    final paint = ui.Paint()..style = PaintingStyle.fill;
    if (colorFilter != null) paint.colorFilter = colorFilter;
    for (final item in svg.paths) {
      paint.color = item.color;
      canvas.drawPath(item.path, paint);
    }
    canvas.restore();
  }
}
