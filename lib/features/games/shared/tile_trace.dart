import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'game_layout.dart';

/// Flame handles the initial contact (including tapping a socket to undo).
/// Additional tiles can be picked up with one continuous stroke. Sampling
/// uses world units so that fast drags work on high-density screens too.
class TileTrace extends StatefulWidget {
  const TileTrace({
    super.key,
    required this.layout,
    required this.hit,
    required this.currentRound,
    required this.child,
  });

  final GameLayout layout;
  final int? Function() currentRound;
  final void Function(Offset, Offset) hit;
  final Widget child;

  @override
  State<TileTrace> createState() => _TileTraceState();
}

class _TileTraceState extends State<TileTrace> {
  int? _pointer;
  int? _device;
  int? _round;
  Offset? _last;

  @override
  void didUpdateWidget(TileTrace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.layout != widget.layout) _pointer = null;
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (event) {
      if (_pointer != null) return;
      _round = widget.currentRound();
      if (_round == null) return;
      _pointer = event.pointer;
      _device = event.device;
      _last = event.localPosition;
    },
    onPointerCancel: _end,
    onPointerUp: _end,
    onPointerMove: (event) {
      if (event.pointer != _pointer || event.device != _device) return;
      if (widget.currentRound() != _round) {
        _pointer = null;
        return;
      }
      final layout = widget.layout;
      final scale = layout.height / math.max(1.0, layout.viewport.height);
      final previous = _last! * scale;
      final end = event.localPosition * scale;
      _last = event.localPosition;
      final steps = ((end - previous).distance / 12).ceil().clamp(1, 120);
      var p = previous;
      for (var i = 1; i <= steps; i++) {
        final next = Offset.lerp(previous, end, i / steps)!;
        widget.hit(p, next);
        p = next;
      }
    },
    child: widget.child,
  );

  void _end(PointerEvent e) {
    if (e.pointer == _pointer) _pointer = null;
  }
}
