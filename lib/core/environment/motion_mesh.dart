import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/widgets.dart' show Matrix4;

import 'environment_art.dart';

/// Lower fill-rate alternative to the fragment program. Sample the decoded
/// mask once at the grid nodes. Only active nodes change texture coordinates.
/// Align the two grids along the same ground strip as the shader.
class MotionMesh {
  MotionMesh(this.art, Image image, Image mask, ByteData pixels) {
    const pitch = 16;
    final columns = (art.width / (2 * pitch)).ceil() * 2;
    final rows = (art.height / pitch).ceil();
    final divider = columns ~/ 2;
    final count = (columns + 1) * (rows + 1);
    _points = Float32List(count * 2);
    _velocity = Float32List(count * 4);
    _tints = Int32List(count)..fillRange(0, count, -1);
    final moving = <int>[];
    final left = <int>[];
    final right = <int>[];
    for (var y = 0; y <= rows; y++) {
      final split = art.ground == null
          ? art.width / 2
          : art.splitAt(y * art.height / rows);
      for (var x = 0; x <= columns; x++) {
        final i = y * (columns + 1) + x;
        final px = x < divider
            ? x * split / divider
            : split + (x - divider) * (art.width - split) / (columns - divider);
        _points[2 * i] = px;
        _points[2 * i + 1] = y * art.height / rows;
        if (x < columns && y < rows) {
          final below = i + columns + 1;
          (x < divider ? left : right).addAll([
            i,
            below,
            i + 1,
            i + 1,
            below,
            below + 1,
          ]);
        }
        if (x == 0 || y == 0 || x == columns || y == rows) continue;
        final sample =
            4 *
            ((y * mask.height ~/ rows) * mask.width +
                px * mask.width ~/ art.width);
        final dx = pixels.getUint8(sample) - 128;
        final dy = pixels.getUint8(sample + 1);
        final light = pixels.getUint8(sample + 2);
        final wind = 255 - pixels.getUint8(sample + 3);
        if (dx.abs() < 4 && dy == 0 && light == 0 && wind == 0) continue;
        moving.add(i);
        _velocity[4 * i] = dx / 124;
        _velocity[4 * i + 1] = dy / 255;
        _velocity[4 * i + 2] = light / 255;
        _velocity[4 * i + 3] = wind * art.wind / 127;
      }
    }
    _indices = Uint16List.fromList([...left, ...right]);
    _left = Uint16List.sublistView(_indices, 0, left.length);
    _right = Uint16List.sublistView(_indices, left.length);
    _active = Uint16List.fromList(moving);
    _uv = Float32List.fromList(_points);
    _paint.shader = ImageShader(
      image,
      TileMode.clamp,
      TileMode.clamp,
      Matrix4.identity().storage,
      filterQuality: FilterQuality.low,
    );
  }

  final EnvironmentArt art;
  final _paint = Paint();
  late final Float32List _points, _uv, _velocity;
  late final Uint16List _active, _indices, _left, _right;
  late final Int32List _tints;

  void paint(Canvas canvas, double time, double gap, double opacity) {
    final t = time * art.biome.current;
    for (final i in _active) {
      final x = _points[i * 2], y = _points[i * 2 + 1];
      final wind = _velocity[i * 4 + 3];
      final gust = math.sin(time * 1.63 - x * .024 + y * .009);
      final wave = math.sin(y * .14 + x * .041 - t * 2.4);
      _uv[i * 2] = x + 1.55 * wind * gust - _velocity[i * 4] * wave;
      _uv[i * 2 + 1] =
          y + .33 * wind * gust - _velocity[i * 4 + 1] * wave * 1.48;
      final shade =
          255 -
          (_velocity[i * 4 + 2] * (1 - math.sin(time * 2.63 + x * .02)) * 18)
              .round();
      _tints[i] = 0xff000000 | shade * 0x010101;
    }
    _paint.color = const Color(0xffffffff).withValues(alpha: opacity);
    if (gap == 0) {
      _draw(canvas, _indices);
    } else {
      _draw(canvas, _left);
      canvas.save();
      try {
        canvas.translate(gap, 0);
        _draw(canvas, _right);
      } finally {
        canvas.restore();
      }
    }
  }

  void _draw(Canvas canvas, Uint16List indices) {
    final vertices = Vertices.raw(
      VertexMode.triangles,
      _points,
      textureCoordinates: _uv,
      colors: _tints,
      indices: indices,
    );
    try {
      canvas.drawVertices(vertices, BlendMode.modulate, _paint);
    } finally {
      vertices.dispose();
    }
  }

  void dispose() => _paint.shader?.dispose();
}
