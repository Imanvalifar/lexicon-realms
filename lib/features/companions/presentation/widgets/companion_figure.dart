import 'dart:async';

import 'package:lexicon_realms/core/environment/environment_quality.dart';
import 'package:lexicon_realms/core/services/svg_picture_cache.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/models/hero_reaction.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:material_ui/material_ui.dart';

import '../catalog/hero_visual_catalog.dart';
import '../painters/foot_contact.dart';
import '../painters/hero_character_painter.dart';

/// Live, animated layered-SVG hero figure used on Home and inside every game.
/// Renders independent cape/weapon/torso/head/offhand transforms, natural
/// blinking, gaze tracking and tap reactions with equipped gear.
class CompanionFigure extends StatefulWidget {
  const CompanionFigure({
    super.key,
    required this.companionId,
    required this.level,
    this.profile,
    this.size = 140,
    this.animate = true,
    this.showPedestal = true,
    this.contact,
    this.interactive = false,
    this.reactionTrigger = 0,
    this.onCharacterTap,
  }) : _preview = null;

  /// Shop artwork may include pieces the player hasn't purchased.
  const CompanionFigure.preview({
    super.key,
    required this.companionId,
    required this.level,
    required Map<String, String> equippedItems,
    this.size = 140,
    this.animate = true,
    this.interactive = false,
    this.onCharacterTap,
  }) : profile = null,
       _preview = equippedItems,
       showPedestal = true,
       contact = null,
       reactionTrigger = 0;

  final PlayerProfile? profile;
  final Map<String, String>? _preview;
  Map<String, String> get equippedItems =>
      _preview ?? profile?.visibleEquipmentFor(companionId) ?? const {};

  final String companionId;
  final int level;
  final double size;
  final bool animate;
  final bool showPedestal;
  final FootContact? contact;
  final bool interactive;

  /// Increment from a parent widget to play a reaction without a direct tap.
  final int reactionTrigger;

  /// Called when the figure is tapped. Passes local tap position and reaction kind.
  final void Function(Offset localPosition, HeroReaction reactionKind)?
  onCharacterTap;

  @override
  State<CompanionFigure> createState() => _CompanionFigureState();
}

class _CompanionFigureState extends State<CompanionFigure>
    with TickerProviderStateMixin {
  late final AnimationController _idle;
  late final AnimationController _reaction;
  final Stopwatch _stopwatch = Stopwatch();
  late final _motion = Listenable.merge([_idle, _reaction]);
  bool _allowIdle = false;
  HeroLayerSpec? _ready;
  Map<String, ParsedSvg> _parts = const {};
  int _generation = 0;
  String? _renderedHero;
  Timer? _gazeTimer;
  Offset _gaze = Offset.zero;
  int _tapCounter = 0;
  HeroReaction _reactionKind = HeroReaction.flourish;

  @override
  void initState() {
    super.initState();
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );
    _reaction = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 920),
    );
    _syncParts();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final media = MediaQuery.maybeOf(context);
    _allowIdle =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true) &&
        media?.disableAnimations != true &&
        media?.accessibleNavigation != true;
    _syncIdle();
  }

  void _syncIdle() {
    if (widget.animate && _allowIdle) {
      if (!_idle.isAnimating) _idle.repeat();
      _stopwatch.start();
    } else {
      _idle.stop();
      _stopwatch.stop();
      _reaction.reset();
      _gazeTimer?.cancel();
      _gaze = Offset.zero;
    }
  }

  @override
  void didUpdateWidget(covariant CompanionFigure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate != oldWidget.animate) _syncIdle();
    if (widget.reactionTrigger != oldWidget.reactionTrigger) {
      _startReaction(_reactionKind);
    }
    final nextSpec = _layerSpec();
    final oldSpec = HeroVisualCatalog.resolveLayers(
      oldWidget.companionId,
      oldWidget.equippedItems,
    );
    if (oldWidget.companionId != widget.companionId ||
        oldSpec.allPaths.join('|') != nextSpec.allPaths.join('|')) {
      _syncParts();
    }
  }

  HeroLayerSpec _layerSpec() =>
      HeroVisualCatalog.resolveLayers(widget.companionId, widget.equippedItems);

  Future<void> _syncParts() async {
    final generation = ++_generation;
    final spec = _layerSpec();
    final paths = spec.allPaths;
    final cached = HeroPartCache.peek(paths);
    void install(Map<String, ParsedSvg> parts) {
      _ready = spec;
      _parts = parts;
      _renderedHero = widget.companionId;
    }

    if (cached.length == paths.length) {
      install(cached);
      return;
    }
    // Keep the complete previous rig in place while the new clothes load.
    // A late completion from an earlier choice must never replace it.
    final loaded = await HeroPartCache.preload(paths);
    if (mounted && generation == _generation) setState(() => install(loaded));
  }

  void _startReaction(HeroReaction kind) {
    if (!_allowIdle || !widget.animate) return;
    setState(() => _reactionKind = kind);
    _reaction.forward(from: 0);
  }

  void _handleTapUp(TapUpDetails details) {
    if (!widget.interactive) return;
    final box = context.findRenderObject() as RenderBox?;
    final local = details.localPosition;
    final cx = (box?.size.width ?? widget.size) / 2;
    final cy = (box?.size.height ?? widget.size) * 0.42;
    final nextGaze = Offset(
      ((local.dx - cx) / (widget.size * 0.5)).clamp(-1.0, 1.0),
      ((local.dy - cy) / (widget.size * 0.5)).clamp(-1.0, 1.0),
    );

    final kind = HeroReaction.values[_tapCounter % HeroReaction.values.length];
    _tapCounter++;
    if (!_allowIdle || !widget.animate) {
      widget.onCharacterTap?.call(local, kind);
      return;
    }
    _gazeTimer?.cancel();
    _gazeTimer = Timer(const Duration(milliseconds: 1900), () {
      if (mounted) setState(() => _gaze = Offset.zero);
    });

    setState(() => _gaze = nextGaze);
    _startReaction(kind);
    widget.onCharacterTap?.call(local, kind);
  }

  @override
  void dispose() {
    _gazeTimer?.cancel();
    _idle.dispose();
    _reaction.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spec = CompanionCatalog.byId(_renderedHero ?? widget.companionId);
    final layer = _ready ?? _layerSpec();
    final figure = RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: HeroCharacterPainter(
            parts: _parts,
            quality: EnvironmentSettings.of(context).intensity,
            reserveReactionSpace: widget.interactive,
            layer: layer,
            timeSec: 0,
            clock: widget.animate ? _stopwatch : null,
            reaction: _reaction,
            repaint: _motion,
            showPedestal: widget.showPedestal,
            contact: widget.contact,
            level: widget.level,
            reactionKind: _reactionKind,
            gaze: _gaze,
            primaryColor: spec.primaryColor,
            secondaryColor: spec.secondaryColor,
          ),
        ),
      ),
    );

    if (!widget.interactive) return figure;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: _handleTapUp,
      child: figure,
    );
  }
}
