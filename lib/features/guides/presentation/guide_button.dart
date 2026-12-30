import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/guide.dart';
import 'guide_content.dart';
import 'guide_cubit.dart';
import 'guide_host.dart';
import 'guide_lesson.dart';
export '../domain/guide.dart' show GuideId;
export 'guide_host.dart' show GuideTarget, GuideScope;

/// The tip receives its own taps so they can never activate a hidden control.
/// Tapping anywhere else dismisses it and lets the original action proceed.
class GuideButton extends StatefulWidget {
  const GuideButton(
    this.id, {
    super.key,
    this.ready = true,
    this.automatic = true,
  });
  final GuideId id;
  final bool ready, automatic;
  @override
  State<GuideButton> createState() => _GuideButtonState();
}

class _GuideButtonState extends State<GuideButton> with WidgetsBindingObserver {
  final _portal = OverlayPortalController();
  GuideCubit? _guides;
  Timer? _delay;
  ScrollNotificationObserverState? _scroll;
  bool _resumed = true;
  bool _available = false;
  bool _pending = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _resumed =
        (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) ==
        AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = GuideScope.maybeOf(context);
    if (_guides != scope?.guides) {
      _cancel();
      _guides = scope?.guides;
    }
    _scroll?.removeListener(_scrollChanged);
    _scroll = ScrollNotificationObserver.maybeOf(context);
    _scroll?.addListener(_scrollChanged);
    _available =
        scope != null &&
        !scope.busy &&
        !scope.keyboardVisible &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true) &&
        MediaQuery.viewInsetsOf(context).bottom == 0;
    _schedule();
  }

  @override
  void didUpdateWidget(GuideButton old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id ||
        old.ready != widget.ready ||
        old.automatic != widget.automatic) {
      _cancel();
      _schedule();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _schedule();
  }

  void _scrollChanged(ScrollNotification n) {
    if (n is ScrollStartNotification) _cancel();
    if (n is ScrollEndNotification) _schedule();
  }

  void _cancel() {
    _delay?.cancel();
    _delay = null;
    final c = _guides;
    // Route and tab changes can arrive during layout. OverlayPortal must
    // change visibility outside the framework’s persistent callbacks.
    if (c == null) return;
    scheduleMicrotask(() {
      c.withdraw(this);
      if (mounted && _portal.isShowing && _guides?.state.offer?.owner != this) {
        _portal.hide();
      }
    });
  }

  bool get _ready => widget.ready && widget.automatic && _available && _resumed;
  void _schedule() {
    if (!_ready) {
      _cancel();
      return;
    }
    if (_delay != null || _pending) return;
    _pending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pending = false;
      if (!mounted || !_ready) return;
      _delay = Timer(const Duration(milliseconds: 850), () {
        _delay = null;
        if (!mounted || !_ready) return;
        final route = ModalRoute.of(context);
        if (route != null &&
            (!route.isCurrent || route.animation?.isCompleted == false)) {
          if (route.isCurrent) _schedule();
          return;
        }
        if ((Scaffold.maybeOf(context)?.isEndDrawerOpen ?? false) &&
            widget.id != GuideId.settings) {
          return;
        }
        if (guideBounds(context, MediaQuery.sizeOf(context)) != null) {
          _guides?.offer(widget.id, this);
        }
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scroll?.removeListener(_scrollChanged);
    _cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _guides;
    if (c == null || !widget.ready) return const SizedBox.shrink();
    final p = context.worldPalette;
    final l = context.l10n;
    final lesson = widget.id.lesson(l, kids: p.mode.isChildren);
    return BlocConsumer<GuideCubit, GuideState>(
      bloc: c,
      listener: (_, state) {
        if (state.offer?.owner == this && _ready) {
          _portal.show();
        } else if (_portal.isShowing) {
          _portal.hide();
        }
      },
      builder: (_, state) {
        final record = state.record(widget.id);
        final status = record.status;
        final action = status.finished
            ? l.guideReplay
            : status == GuideStatus.inProgress
            ? l.guideResume
            : l.guideOpen;
        return OverlayPortal(
          controller: _portal,
          overlayChildBuilder: (overlay) {
            final size = MediaQuery.sizeOf(overlay);
            final anchor = guideBounds(context, size);
            if (anchor == null || !_ready) return const SizedBox.shrink();
            final tip =
                widget.id == GuideId.journey && status == GuideStatus.notStarted
                ? l.guideHint
                : lesson
                      .steps[record.step.clamp(0, lesson.steps.length - 1)]
                      .text;
            final large = MediaQuery.textScalerOf(overlay).scale(15) > 20;
            return CustomSingleChildLayout(
              delegate: GuidePosition(
                anchor,
                MediaQueryData.fromView(View.of(overlay)).padding,
                tip: true,
              ),
              child: TapRegion(
                onTapOutside: (_) => c.withdraw(this),
                child: Material(
                  color: p.bgSurface,
                  elevation: 7,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: p.gold, width: 1.6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: InkWell(
                          key: ValueKey('offer-${widget.id.key}'),
                          onTap: () => openGuide(context, widget.id),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              15,
                              10,
                              0,
                              10,
                            ),
                            child: Semantics(
                              liveRegion: true,
                              button: true,
                              label: action,
                              child: Text(
                                large ? '${lesson.title} · $action' : tip,
                                maxLines: large ? 2 : 4,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: p.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        key: const Key('guide-hide-tip'),
                        tooltip: MaterialLocalizations.of(context)
                            .closeButtonTooltip,
                        onPressed: () => c.withdraw(this),
                        icon: const Icon(Icons.close_rounded, size: 19),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          child: IconButton(
            key: ValueKey('guide-${widget.id.key}'),
            tooltip: '${lesson.title} · $action',
            padding: EdgeInsets.zero,
            onPressed: () => openGuide(context, widget.id),
            icon: Badge(
              isLabelVisible: !status.finished,
              backgroundColor: p.gold,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: p.isDark ? p.bgElevated : p.bgSurface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: status.finished ? p.borderBright : p.gold,
                    width: 1.5,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.explore_rounded,
                    size: 22,
                    color: p.isDark ? p.accent : p.primaryDark,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
