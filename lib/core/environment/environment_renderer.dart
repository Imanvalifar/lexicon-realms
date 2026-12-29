import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Matrix4;

import 'environment_art.dart';
import 'motion_mesh.dart';

/// The surrounding Image widgets own their decoded image handles. This
/// renderer owns only the shader instance and its bindings, never the cache.
class EnvironmentRenderer {
  EnvironmentRenderer(
    this.art,
    this.image, {
    this.clearing,
    this.opacity = 1,
    this.focusX = .5,
    this.focusY = .5,
  });

  final EnvironmentArt art;
  final Image image;
  final Image? clearing;
  final double opacity, focusX, focusY;
  final _paint = Paint()..filterQuality = FilterQuality.low;
  FragmentShader? _shader;
  MotionMesh? _mesh;
  bool _compact = false;
  bool get animated => _shader != null || _mesh != null;
  bool get hasShader => _shader != null;
  bool get usingMesh => _mesh != null && (_compact || !hasShader);
  Vertices? _strip;
  double? _stripWidth;
  final _groundPaint = Paint();
  final _layerPaint = Paint()..filterQuality = FilterQuality.low;
  Image? rotorSheet;

  void setMesh(MotionMesh mesh) {
    _mesh?.dispose();
    _mesh = mesh;
  }

  static final _reported = <String>{};
  static void report(String key, Object error) {
    if (_reported.add(key)) debugPrint('Environment $key unavailable ($error)');
  }

  static final program = _loadProgram();
  static Future<FragmentProgram?> _loadProgram() async {
    try {
      return await FragmentProgram.fromAsset('shaders/environment.frag');
    } catch (error) {
      report('shader', error);
      return null;
    }
  }

  void bind(FragmentProgram program, Image mask) {
    _releaseShader();
    try {
      final effect = _shader = program.fragmentShader();
      effect
        ..setFloat(0, art.width.toDouble())
        ..setFloat(1, art.height.toDouble())
        ..setFloat(3, art.wind)
        ..setFloat(4, art.biome.current)
        ..setFloat(5, art.biome.sunlight)
        ..setFloat(8, PanelSpace.feather)
        ..setFloat(9, art.ground?.isWater == true ? 1 : 0)
        ..setFloat(10, opacity)
        ..setFloat(11, art.ground == null ? 0 : 1)
        ..setFloat(12, art.bank.top)
        ..setFloat(13, art.bank.bottom)
        ..setImageSampler(0, image, filterQuality: FilterQuality.low)
        ..setImageSampler(1, mask, filterQuality: FilterQuality.low)
        ..setImageSampler(
          2,
          clearing ?? image,
          filterQuality: FilterQuality.low,
        );
      _paint.shader = effect;
    } catch (error) {
      report('bindings', error);
      _releaseShader();
    }
  }

  void dispose() {
    rotorSheet = null;
    _releaseShader();
    _mesh?.dispose();
    _mesh = null;
    _strip?.dispose();
    _strip = null;
    _groundPaint.shader?.dispose();
    _groundPaint.shader = null;
  }

  void _releaseShader() {
    _paint.shader = null;
    _shader?.dispose();
    _shader = null;
  }

  void paint(
    Canvas canvas,
    Size size,
    double seconds,
    double detail, {
    bool still = false,
  }) {
    if (size.isEmpty) return;
    final width = art.ground == null
        ? art.width.toDouble()
        : PanelSpace.widthFor(size);
    final height = art.height.toDouble();
    final scale = size.width / width > size.height / height
        ? size.width / width
        : size.height / height;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(
      (size.width - width * scale) * focusX,
      (size.height - height * scale) * focusY,
    );
    canvas.scale(scale);
    final rect = Rect.fromLTWH(0, 0, width, height);
    final shader = _shader;
    if (detail < .64) _compact = true;
    if (detail > .84) _compact = false;
    if (width > art.width && clearing == null) {
      // A rotation can precede the asynchronous clearing decode. Cover-fit
      // would crop every panel independently and break scroll registration.
      _paintStatic(canvas, rect);
    } else if (!still && usingMesh) {
      try {
        _mesh!.paint(canvas, seconds, width - art.width, opacity);
        if (width > art.width) _paintClearing(canvas, rect);
      } catch (error) {
        report('mesh draw', error);
        _mesh?.dispose();
        _mesh = null;
        _paintStatic(canvas, rect);
      }
    } else if (!still && shader != null) {
      _paint.shader ??= shader;
      _paint.color = const Color(0xffffffff);
      try {
        shader
          ..setFloat(2, seconds)
          ..setFloat(6, detail)
          ..setFloat(7, width - art.width);
        canvas.drawRect(rect, _paint);
      } catch (error) {
        report('draw', error);
        _releaseShader();
        _paintStatic(canvas, rect);
      }
    } else {
      _paintStatic(canvas, rect);
    }
    final rotor = art.rotor;
    final sheet = rotorSheet;
    if (!still && animated && rotor != null && sheet != null) {
      final diameter = 2 * rotor.radius;
      final plate = Rect.fromLTWH(0, 0, diameter, diameter);
      final destination = Rect.fromCenter(
        center: Offset.zero,
        width: diameter,
        height: diameter,
      );
      canvas.clipRect(rect);
      canvas.translate(
        art.ground == null
            ? rotor.x
            : PanelSpace.bankX(rotor.x / PanelSpace.width, width),
        rotor.y,
      );
      canvas.drawImageRect(sheet, plate, destination, _layerPaint);
      canvas.rotate(seconds * rotor.radiansPerSecond);
      canvas.drawImageRect(
        sheet,
        plate.translate(diameter, 0),
        destination,
        _layerPaint,
      );
    }
    canvas.restore();
  }

  void _paintStatic(Canvas canvas, Rect dst) {
    _paint.shader = null;
    final src = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    _paint.color = const Color(0xffffffff).withValues(alpha: opacity);
    if (dst.width <= art.width) {
      canvas.drawImageRect(image, src, dst, _paint);
      return;
    }
    final gap = dst.width - src.width;
    // Until the shared clearing resolves, the map's land colour remains
    // visible between the banks. Never stretch a column of scenery.
    for (final left in [true, false]) {
      final edge = left ? 0.0 : src.width;
      final clip = Path()..moveTo(edge, 0);
      for (final y in _rows) {
        clip.lineTo(art.splitAt(y), y);
      }
      clip
        ..lineTo(edge, src.height)
        ..close();
      canvas.save();
      if (!left) canvas.translate(gap, 0);
      canvas.clipPath(clip, doAntiAlias: false);
      canvas.drawImageRect(image, src, src, _paint);
      canvas.restore();
    }
    if (clearing != null) _paintClearing(canvas, dst);
  }

  static const _rows = [
    0.0,
    PanelSpace.height - PanelSpace.step,
    PanelSpace.step,
    PanelSpace.height,
  ];

  void _paintClearing(Canvas canvas, Rect dst) {
    if (_strip == null || _stripWidth != dst.width) {
      _stripWidth = dst.width;
      _strip?.dispose();
      _strip = _createStrip(dst);
      _groundPaint.shader ??= ImageShader(
        clearing!,
        TileMode.clamp,
        TileMode.clamp,
        Matrix4.identity().storage,
        filterQuality: FilterQuality.low,
      );
    }
    canvas.drawVertices(_strip!, BlendMode.modulate, _groundPaint);
  }

  Vertices _createStrip(Rect dst) {
    final gap = dst.width - PanelSpace.width;
    const feather = PanelSpace.feather;
    final positions = <Offset>[];
    final coordinates = <Offset>[];
    final colors = <Color>[];
    final indices = <int>[];
    for (final y in _rows) {
      final split = art.splitAt(y);
      final start = positions.length;
      for (final dx in [-feather, 0.0, gap, gap + feather]) {
        positions.add(Offset(split + dx, y));
        coordinates.add(Offset(dx + (PanelSpace.height - gap) / 2, y));
        colors.add(
          dx == 0 || dx == gap
              ? const Color(0xffffffff)
              : const Color(0x00ffffff),
        );
      }
      if (start == 0) continue;
      for (var i = start; i < start + 3; i++) {
        indices.addAll([i - 4, i, i - 3, i - 3, i, i + 1]);
      }
    }
    return Vertices(
      VertexMode.triangles,
      positions,
      indices: indices,
      textureCoordinates: coordinates,
      colors: colors,
    );
  }
}
