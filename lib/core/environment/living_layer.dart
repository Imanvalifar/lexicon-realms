import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../images/avif_asset.dart';
import 'environment_art.dart';
import 'environment_quality.dart';
import 'environment_renderer.dart';
import 'motion_mesh.dart';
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
  double _sincePaint = 0;
  EnvironmentQuality quality = EnvironmentQuality.automatic;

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
    final target = quality == EnvironmentQuality.automatic
        ? _target
        : quality.intensity;
    density += (target - density).clamp(-dt * .6, dt * .16);
    final interval = 1 / quality.rate(density, refreshRate);
    _sincePaint += delta;
    if (_sincePaint + .0005 >= interval) {
      _sincePaint = (_sincePaint - interval).clamp(0, interval * .95);
      notifyListeners();
    }
  }
}

typedef SceneTextures = ({
  EnvironmentArt art,
  ui.Image image,
  ui.Image? clearing,
  double opacity,
});

/// One lifecycle and clock for the painting and its atmospheric details.
/// A suspended scene retains its exact phase and density.
class LivingLayer extends StatefulWidget {
  const LivingLayer({
    super.key,
    required this.profile,
    this.enabled = true,
    this.preview = false,
    this.seed = 0,
    this.textures,
  });

  final Scenery profile;
  final bool enabled, preview;
  final int seed;
  final SceneTextures? textures;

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
  EnvironmentRenderer? _artwork;
  ImageInfo? _mask, _rotor;
  bool _requested = false;
  bool _meshRequested = false;

  void _replaceArtwork() {
    _artwork?.dispose();
    _mask?.dispose();
    _rotor?.dispose();
    _mask = null;
    _rotor = null;
    _requested = false;
    _meshRequested = false;
    final textures = widget.textures;
    _artwork = textures == null
        ? null
        : EnvironmentRenderer(
            textures.art,
            textures.image,
            clearing: textures.clearing,
            opacity: textures.opacity,
            focusX: widget.profile.focusX,
            focusY: widget.profile.focusY,
          );
  }

  Future<void> _prepare(EnvironmentRenderer renderer) async {
    _requested = true;
    final program = await EnvironmentRenderer.program;
    if (!mounted || renderer != _artwork) return;
    try {
      final mask = await SceneryCache.texture(renderer.art.mask);
      if (!mounted || renderer != _artwork) {
        mask.dispose();
        return;
      }
      _mask = mask;
      if (program != null) renderer.bind(program, mask.image);
      if (renderer.animated) setState(() {});
      _considerMesh();
      if (renderer.art.rotor != null) {
        final rotor = await SceneryCache.texture(renderer.art.layer);
        if (!mounted || renderer != _artwork) {
          rotor.dispose();
          return;
        }
        _rotor = rotor;
        renderer.rotorSheet = rotor.image;
      }
    } catch (error) {
      EnvironmentRenderer.report(renderer.art.key, error);
    }
  }

  void _considerMesh() {
    if (_meshRequested || _mask == null || _still || widget.preview) return;
    final renderer = _artwork!;
    if (renderer.hasShader && _clock.density >= .68) return;
    _meshRequested = true;
    unawaited(_prepareMesh(renderer, _mask!.image));
  }

  Future<void> _prepareMesh(EnvironmentRenderer renderer, ui.Image mask) async {
    try {
      final bytes = await mask.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      if (!mounted || renderer != _artwork || bytes == null) return;
      renderer.setMesh(MotionMesh(renderer.art, renderer.image, mask, bytes));
      if (!renderer.hasShader) setState(() {});
    } catch (error) {
      EnvironmentRenderer.report('mesh', error);
    }
  }

  SceneryRenderer _createRenderer() => SceneryRenderer(
    widget.profile,
    preview: widget.preview,
    seed: widget.seed,
  );

  @override
  void initState() {
    super.initState();
    _renderer = _createRenderer();
    _replaceArtwork();
    _ticker = createTicker((elapsed) {
      _clock.advance(elapsed);
      _considerMesh();
    });
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    final state = binding.lifecycleState;
    _resumed = state == null || state == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final quality = EnvironmentSettings.of(context);
    _clock.quality = widget.preview && quality == EnvironmentQuality.automatic
        ? EnvironmentQuality.low
        : quality;
    final media = MediaQuery.maybeOf(context);
    _still =
        media?.disableAnimations == true || media?.accessibleNavigation == true;
    _allowed =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    _clock.refreshRate = View.of(context).display.refreshRate
        .clamp(60.0, 120.0)
        .toDouble();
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
    if (widget.textures != oldWidget.textures ||
        widget.profile != oldWidget.profile) {
      _replaceArtwork();
    }
    if (widget.profile != oldWidget.profile ||
        widget.preview != oldWidget.preview ||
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
      if (box is! RenderBox ||
          viewport is! RenderBox ||
          !box.attached ||
          !viewport.attached ||
          !box.hasSize ||
          !viewport.hasSize) {
        return;
      }
      final rect = MatrixUtils.transformRect(
        box.getTransformTo(viewport),
        Offset.zero & box.size,
      );
      _onScreen = rect.overlaps(Offset.zero & viewport.size);
      _sync();
    });
  }

  void _sync() {
    final active =
        widget.enabled && _allowed && _resumed && _onScreen && !_still;
    final artwork = _artwork;
    if (active && artwork != null && !_requested) {
      unawaited(_prepare(artwork));
    }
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
    _artwork?.dispose();
    _mask?.dispose();
    _rotor?.dispose();
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final art = _artwork;
    final shader = !_still && art != null && art.animated;
    return IgnorePointer(
      child: Stack(
        alignment: Alignment.center,
        fit: StackFit.expand,
        children: [
          if (art != null && !shader)
            RepaintBoundary(child: CustomPaint(painter: _StillPainting(art))),
          RepaintBoundary(
            child: CustomPaint(
              willChange: !_still,
              painter: _still
                  ? null
                  : LivingPainter(_renderer, _clock, shader ? art : null),
            ),
          ),
        ],
      ),
    );
  }
}

class _StillPainting extends CustomPainter {
  _StillPainting(this.art);
  final EnvironmentRenderer art;
  @override
  void paint(Canvas canvas, Size size) =>
      art.paint(canvas, size, 0, 0, still: true);
  @override
  bool shouldRepaint(_StillPainting old) => art != old.art;
}

class LivingPainter extends CustomPainter {
  LivingPainter(this.renderer, this.clock, [this.art]) : super(repaint: clock);

  final SceneryRenderer renderer;
  final SceneClock clock;
  final EnvironmentRenderer? art;

  @override
  void paint(Canvas canvas, Size size) {
    art?.paint(canvas, size, clock.seconds, clock.density);
    renderer.paint(canvas, size, clock.seconds, density: clock.density);
  }

  @override
  bool shouldRepaint(LivingPainter oldDelegate) =>
      art != oldDelegate.art ||
      renderer != oldDelegate.renderer ||
      clock != oldDelegate.clock;
}
