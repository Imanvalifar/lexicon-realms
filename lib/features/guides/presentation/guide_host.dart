import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/guide.dart';
import 'guide_cubit.dart';

class GuideHost extends StatefulWidget {
  const GuideHost({
    super.key,
    required this.repository,
    required this.enabled,
    required this.world,
    required this.child,
  });
  final GuideRepository repository;
  final bool enabled;
  final WorldMode world;
  final Widget child;
  @override
  State<GuideHost> createState() => _GuideHostState();
}

class _GuideHostState extends State<GuideHost> {
  GuideCubit? _guides;
  final _targets = GuideTargets();
  @override
  Widget build(BuildContext context) {
    final (account, busy) = context.select(
      (CloudCubit c) => (c.state.user?.id, c.state.isBusy),
    );
    final key = GuideCubit.scopeFor(account, widget.world);
    if (_guides?.scope != key) {
      unawaited(_guides?.close());
      _guides = GuideCubit(widget.repository, key);
    }
    final guides = _guides!;
    return GuideScope(
      guides: guides,
      enabled: widget.enabled,
      targets: _targets,
      busy: busy,
      // Scaffold consumes the keyboard insets before building its body.
      keyboardVisible: MediaQuery.viewInsetsOf(context).bottom > 0,
      child: Listener(
        onPointerDown: (_) {
          final owner = guides.state.offer?.owner;
          if (owner != null) guides.withdraw(owner);
        },
        child: widget.child,
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_guides?.close());
    super.dispose();
  }
}

/// Keep the Navigator and any live BLoCs mounted on profile/world changes.
class GuideScope extends InheritedWidget {
  const GuideScope({
    super.key,
    required this.guides,
    required this.enabled,
    required this.targets,
    required this.busy,
    required this.keyboardVisible,
    required super.child,
  });
  final GuideCubit guides;
  final GuideTargets targets;
  final bool enabled, busy, keyboardVisible;
  static GuideScope? maybeOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<GuideScope>();
    return scope != null && scope.enabled ? scope : null;
  }

  @override
  bool updateShouldNotify(GuideScope old) =>
      old.enabled != enabled ||
      old.guides != guides ||
      old.busy != busy ||
      old.keyboardVisible != keyboardVisible ||
      old.targets != targets;
}

class GuideTargets {
  final _items = <_GuideTargetState>{};
  BuildContext? find(GuideId id, int step, ModalRoute<dynamic>? route) {
    if (route == null) return null;
    for (final item in _items) {
      if (item.mounted &&
          item.widget.id == id &&
          item.widget.step == step &&
          item.route == route &&
          item.active) {
        return item.context;
      }
    }
    return null;
  }
}

/// Route-local anchors, including lazy list items. No global widget keys or
/// learner data are needed to measure a target.
class GuideTarget extends StatefulWidget {
  const GuideTarget(this.id, this.step, {super.key, required this.child});
  final GuideId id;
  final int step;
  final Widget child;

  /// Give a lazy collection one representative target without subscribing
  /// every item to route, ticker and profile changes.
  static Widget when(
    bool enabled,
    GuideId id,
    int step, {
    required Widget child,
  }) => enabled ? GuideTarget(id, step, child: child) : child;
  @override
  State<GuideTarget> createState() => _GuideTargetState();
}

class _GuideTargetState extends State<GuideTarget> {
  GuideTargets? _targets;
  ModalRoute<dynamic>? route;
  bool active = true;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    route = ModalRoute.of(context);
    active = TickerMode.valuesOf(context).enabled;
    _targets?._items.remove(this);
    _targets = GuideScope.maybeOf(context)?.targets;
    _targets?._items.add(this);
  }

  @override
  void dispose() {
    _targets?._items.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Reject detached, hidden and clipped anchors instead of pointing at where
/// they used to be. Intersect every scrolling viewport, including nested ones.
Rect? guideBounds(BuildContext? context, Size viewport) {
  if (context == null || !context.mounted) return null;
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.attached || !box.hasSize || box.size.isEmpty) {
    return null;
  }
  final rect = MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
  if (!rect.isFinite) return null;
  var visible = rect.intersect(Offset.zero & viewport);
  context.visitAncestorElements((e) {
    final w = e.widget;
    if (w is Offstage && w.offstage ||
        w is Visibility && !w.visible ||
        w is Opacity && w.opacity == 0) {
      visible = Rect.zero;
      return false;
    }
    if (w is Scrollable || w is ClipRect || w is ClipRRect) {
      final parent = e.findRenderObject();
      if (parent is RenderBox && parent.hasSize) {
        visible = visible.intersect(
          MatrixUtils.transformRect(
            parent.getTransformTo(null),
            Offset.zero & parent.size,
          ),
        );
      }
    }
    return !visible.isEmpty;
  });
  return visible.isEmpty ||
          visible.height < rect.height * .5 ||
          visible.width < rect.width * .5
      ? null
      : visible;
}
