import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'scenery.dart';
import 'scenery_renderer.dart';

/// Measures delivered vsync cadence, including dropped frames. Step down
/// promptly under sustained pressure and recover gradually after a quiet spell.
class SceneClock extends ChangeNotifier {
  double seconds = 0;
  double density = 1;
  double refreshRate = 60;
  double _pressure = 0;
  double _target = 1;
  Duration? _last;

  void suspend() => _last = null;

  void advance(Duration elapsed) {
    final last = _last;
    _last = elapsed;
    if (last == null || elapsed <= last) return;
    final delta = (elapsed - last).inMicroseconds / 1e6;
    final dt = delta.clamp(0.0, .05).toDouble();
    seconds += dt;
    // A renderer delivering 50 Hz on a 60 Hz display can be consistently
    // over budget without ever dropping a whole frame.
    final miss = ((delta * refreshRate - 1.06) * 2).clamp(0.0, 1.0);
    _pressure += (miss - _pressure) * dt * 2;
    if (_pressure > .21) _target = .45;
    if (_pressure < .055) _target = 1;
    density += (_target - density).clamp(-dt * .6, dt * .16);
    notifyListeners();
  }
}

/// Transparent overlay. Static illustrations and interactive siblings do not
/// depend on the clock. A suspended scene retains its exact phase and density.
class LivingLayer extends StatefulWidget {
  const LivingLayer({
    super.key,
    required this.profile,
    this.enabled = true,
    this.preview = false,
    this.seed = 0,
  });

  final Scenery profile;
  final bool enabled, preview;
  final int seed;

  @override
  State<LivingLayer> createState() => _LivingLayerState();
}

class _LivingLayerState extends State<LivingLayer>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _clock = SceneClock();
  late final Ticker _ticker;
  late SceneryRenderer _renderer;
  ScrollableState? _scroll;
  ScrollPosition? _position;
  bool _onScreen = true;
  bool _checkPending = false;
  bool _allowed = false;
  bool _resumed = true;
  bool _still = false;

  SceneryRenderer _createRenderer() => SceneryRenderer(widget.profile,
      preview: widget.preview, seed: widget.seed);

  @override
  void initState() {
    super.initState();
    _renderer = _createRenderer();
    _ticker = createTicker(_clock.advance);
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    final state = binding.lifecycleState;
    _resumed = state == null || state == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final media = MediaQuery.maybeOf(context);
    _still = media?.disableAnimations == true || media?.accessibleNavigation == true;
    _allowed = TickerMode.valuesOf(context).enabled && (ModalRoute.isCurrentOf(context) ?? true);
    _clock.refreshRate = View.of(context).display.refreshRate.clamp(60.0, 120.0).toDouble();
    _scroll = Scrollable.maybeOf(context);
    final position = _scroll?.position;
    if (_position != position) {
      _position?.removeListener(_checkVisibility);
      _position = position;
      _position?.addListener(_checkVisibility);
      _onScreen = position == null;
    }
    _checkVisibility();
    _sync();
  }

  @override
  void didUpdateWidget(LivingLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.profile != oldWidget.profile || widget.preview != oldWidget.preview ||
        widget.seed != oldWidget.seed) {
      _renderer = _createRenderer();
    }
    _checkVisibility();
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _sync();
  }

  @override
  void didChangeMetrics() => _checkVisibility();

  // Coalesce scroll and resize events. There is no layout query in the
  // animation callback, including on long maps and in the atlas list.
  void _checkVisibility() {
    if (_checkPending || _scroll == null) return;
    _checkPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPending = false;
      if (!mounted || _scroll == null || !_scroll!.mounted) return;
      final box = context.findRenderObject();
      final viewport = _scroll!.context.findRenderObject();
      if (box is! RenderBox || viewport is! RenderBox ||
          !box.attached || !viewport.attached || !box.hasSize || !viewport.hasSize) {
        return;
      }
      final rect = MatrixUtils.transformRect(box.getTransformTo(viewport), Offset.zero & box.size);
      _onScreen = rect.overlaps(Offset.zero & viewport.size);
      _sync();
    });
  }

  void _sync() {
    final active = widget.enabled && _allowed && _resumed && _onScreen && !_still;
    if (_ticker.isActive == active) return;
    if (active) {
      _ticker.start();
    } else {
      _ticker.stop();
      _clock.suspend();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _position?.removeListener(_checkVisibility);
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        willChange: !_still,
        painter: _still ? null : LivingPainter(_renderer, _clock),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

class LivingPainter extends CustomPainter {
  LivingPainter(this.renderer, this.clock) : super(repaint: clock);

  final SceneryRenderer renderer;
  final SceneClock clock;

  @override
  void paint(Canvas canvas, Size size) =>
      renderer.paint(canvas, size, clock.seconds, density: clock.density);

  @override
  bool shouldRepaint(LivingPainter oldDelegate) =>
      renderer != oldDelegate.renderer || clock != oldDelegate.clock;
}
