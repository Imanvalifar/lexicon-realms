import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/guide.dart';
import 'guide_card.dart';
import 'guide_content.dart';
import 'guide_cubit.dart';
import 'guide_host.dart';
import 'practice_view.dart';

Future<void> openGuide(
  BuildContext context,
  GuideId id, {
  bool fromCenter = false,
}) async {
  final scope = GuideScope.maybeOf(context);
  if (scope == null || scope.busy) return;
  final c = scope.guides;
  final route = ModalRoute.of(context);
  if (route?.isCurrent == false) return;
  final owner = Object();
  final count = id
      .lesson(context.l10n, kids: context.worldPalette.mode.isChildren)
      .steps
      .length;
  if (!c.begin(id, owner, count, restart: fromCenter)) return;
  FocusManager.instance.primaryFocus?.unfocus();
  try {
    await showGeneralDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      transitionDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 170),
      pageBuilder: (ctx, _, _) => GuideLesson(
        cubit: c,
        owner: owner,
        origin: fromCenter ? null : route,
        onClose: () => Navigator.of(ctx).pop(),
      ),
    );
  } finally {
    c.end(owner, interrupted: true);
  }
}

/// Shared by contextual hints, Settings replay, and the pre-session gate.
class GuideLesson extends StatefulWidget {
  const GuideLesson({
    super.key,
    required this.cubit,
    required this.owner,
    required this.onClose,
    this.origin,
    this.beforeGame = false,
  });
  final GuideCubit cubit;
  final Object owner;
  final ModalRoute<dynamic>? origin;
  final bool beforeGame;
  final VoidCallback onClose;

  @override
  State<GuideLesson> createState() => _GuideLessonState();
}

class _GuideLessonState extends State<GuideLesson> {
  Rect? _anchor;
  int? _measured;
  Size? _viewport;
  Timer? _retry;
  bool _closing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Locale, text scaling and safe areas can move a target without a resize.
    _measured = null;
    final route = ModalRoute.of(context);
    if (widget.beforeGame || _closing || route == null || !route.isActive) {
      return;
    }
    if (!route.isCurrent ||
        GuideScope.maybeOf(context)?.guides != widget.cubit) {
      // Only remove our own route. Never pop an incoming player, account
      // prompt or another screen that has covered the lesson.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _closing || !route.isActive) return;
        if (route.isCurrent &&
            GuideScope.maybeOf(context)?.guides == widget.cubit) {
          return;
        }
        _closing = true;
        widget.cubit.end(widget.owner, interrupted: true);
        route.navigator?.removeRoute(route);
      });
    }
  }

  @override
  void dispose() {
    _retry?.cancel();
    super.dispose();
  }

  void _finish({bool skip = false}) {
    if (_closing || ModalRoute.isCurrentOf(context) == false) return;
    _closing = true;
    widget.cubit.end(widget.owner, skip: skip);
    widget.onClose();
  }

  void _measure(
    GuideRun run,
    GuideTargets targets,
    Size viewport, {
    int attempt = 0,
  }) {
    if (widget.origin == null) return;
    _retry?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.cubit.state.run != run || _viewport != viewport) {
        return;
      }
      final target = targets.find(run.id, run.step, widget.origin);
      final rect = guideBounds(target, viewport);
      if (rect != null || attempt >= 5) {
        if (rect != _anchor) setState(() => _anchor = rect);
        return;
      }
      // Never scroll a reader on the learner’s behalf. Scrolling writes
      // the resume cursor and can interrupt narration follow mode.
      if (target != null && attempt == 0 && run.id != GuideId.reader) {
        unawaited(Scrollable.ensureVisible(target, alignment: .5));
      }
      _retry = Timer(const Duration(milliseconds: 120), () {
        if (!mounted) return;
        _measure(run, targets, viewport, attempt: attempt + 1);
        WidgetsBinding.instance.scheduleFrame();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final scope = GuideScope.maybeOf(context);
    if (scope?.guides != widget.cubit) {
      return const SizedBox.shrink();
    }
    final p = context.worldPalette;
    final kids = p.mode.isChildren;
    final l = context.l10n;
    final size = MediaQuery.sizeOf(context);
    final largeText = MediaQuery.textScalerOf(context).scale(16) > 21;
    final safe = MediaQuery.viewPaddingOf(context);
    final insets = MediaQuery.viewInsetsOf(context);
    final edges = EdgeInsets.fromLTRB(
      safe.left,
      safe.top + (widget.beforeGame && size.width < 560 ? 44 : 0),
      safe.right,
      math.max(insets.bottom, safe.bottom),
    );
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (ModalRoute.isCurrentOf(context) == true) {
            Navigator.maybePop(context);
          }
        },
      },
      child: BlocBuilder<GuideCubit, GuideState>(
        bloc: widget.cubit,
        builder: (context, state) {
          final run = state.run;
          if (run == null || run.owner != widget.owner) {
            return const SizedBox.shrink();
          }
          final id = run.id;
          final lesson = id.lesson(l, kids: kids);
          final step = lesson.steps[run.step];
          final game = id.mode != null;
          final last = run.step == run.length - 1;
          final exitText = game && widget.beforeGame
              ? l.guideDoneOrSkip
              : l.guideSkip;
          if (game && last) {
            return PracticeView(
              mode: id.mode!,
              instruction: step.text,
              onBack: () => widget.cubit.step(widget.owner, -1),
              onSkip: () => _finish(skip: true),
              onDone: () => _finish(),
              beforeGame: widget.beforeGame,
            );
          }
          if (_measured != run.step || size != _viewport) {
            _viewport = size;
            _measured = run.step;
            _anchor = null;
            _measure(run, scope!.targets, size);
          }
          final position = GuidePosition(
            _anchor,
            edges,
            largeText: largeText,
          ).fitted(size);
          return Material(
            type: MaterialType.transparency,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(painter: _Spotlight(position.target, p.gold)),
                CustomSingleChildLayout(
                  delegate: position,
                  child: GuideCard(
                    key: ValueKey(run.step),
                    run: run,
                    lesson: lesson,
                    exitText: exitText,
                    writeError: state.writeError,
                    onSkip: () => _finish(skip: true),
                    onBack: () => widget.cubit.step(widget.owner, -1),
                    onNext: () =>
                        last ? _finish() : widget.cubit.step(widget.owner, 1),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Spotlight extends CustomPainter {
  const _Spotlight(this.rect, this.color);
  final Rect? rect;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    if (rect != null) {
      final hole = RRect.fromRectAndRadius(
        rect!.inflate(4),
        const Radius.circular(16),
      );
      path.addRRect(hole);
      canvas.drawRRect(
        hole,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = color,
      );
    }
    canvas.drawPath(path, Paint()..color = const Color(0x94080B22));
  }

  @override
  bool shouldRepaint(_Spotlight old) => old.rect != rect || old.color != color;
}

/// Select the side with room. If the screen can't fit a readable card beside
/// the target, fall back to a centred, scrollable card inside the safe area.
class GuidePosition extends SingleChildLayoutDelegate {
  GuidePosition(
    this.target,
    this.edges, {
    this.tip = false,
    this.largeText = false,
  });
  final Rect? target;
  final EdgeInsets edges;
  final bool tip;
  final bool largeText;
  // When the target takes up the whole safe area, use the same readable
  // fallback as a missing anchor. Never draw a ring behind the card.
  GuidePosition fitted(Size size) {
    final rect = target;
    if (rect == null || !_area(size).overlaps(rect)) return this;
    return GuidePosition(null, edges, largeText: largeText);
  }

  Rect _area(Size size) {
    final safe = edges.deflateRect(Offset.zero & size);
    final bounds = safe.deflate(math.min(12, safe.shortestSide * .05));
    final r = target?.inflate(12);
    if (r == null || !bounds.overlaps(r)) return bounds;
    final choices = [
      Rect.fromLTRB(bounds.left, r.bottom, bounds.right, bounds.bottom),
      Rect.fromLTRB(bounds.left, bounds.top, bounds.right, r.top),
      Rect.fromLTRB(r.right, bounds.top, bounds.right, bounds.bottom),
      Rect.fromLTRB(bounds.left, bounds.top, r.left, bounds.bottom),
    ];
    double score(Rect v) => math.min(v.width, 450) * math.min(v.height, 380);
    final fitting =
        choices
            .where(
              (v) =>
                  v.width >= math.min(270, bounds.width) &&
                  v.height >=
                      (tip
                          ? 110
                          : largeText
                          ? 400
                          : 238),
            )
            .toList()
          ..sort((a, b) => score(b).compareTo(score(a)));
    return fitting.firstOrNull ?? bounds;
  }

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final r = _area(constraints.biggest);
    return BoxConstraints(
      maxWidth: r.width.clamp(0, tip ? 310.0 : 448.0),
      maxHeight: math.max(0, r.height),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final r = _area(size);
    final center = target?.center ?? r.center;
    return Offset(
      (center.dx - childSize.width / 2).clamp(
        r.left,
        math.max(r.left, r.right - childSize.width),
      ),
      (center.dy - childSize.height / 2).clamp(
        r.top,
        math.max(r.top, r.bottom - childSize.height),
      ),
    );
  }

  @override
  bool shouldRelayout(GuidePosition old) =>
      target != old.target ||
      edges != old.edges ||
      tip != old.tip ||
      largeText != old.largeText;
}
