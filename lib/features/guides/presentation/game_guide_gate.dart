import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/guide.dart';
import 'guide_content.dart';
import 'guide_cubit.dart';
import 'guide_host.dart';
import 'guide_lesson.dart';

/// Never mount the live session or start its countdown behind a lesson.
class GameGuideGate extends StatefulWidget {
  const GameGuideGate({
    super.key,
    required this.mode,
    required this.child,
    this.stageId,
  });
  final GameMode mode;
  final String? stageId;
  final Widget child;
  @override
  State<GameGuideGate> createState() => _GameGuideGateState();
}

class _GameGuideGateState extends State<GameGuideGate>
    with WidgetsBindingObserver {
  GuideCubit? _cubit;
  bool _live = false;
  bool _current = false;
  bool _pending = false;
  Animation<double>? _transition;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_live) return;
    final route = ModalRoute.of(context);
    _transition?.removeStatusListener(_status);
    _transition = route?.animation;
    _transition?.addStatusListener(_status);
    final scope = GuideScope.maybeOf(context);
    _current =
        (route?.isCurrent ?? true) &&
        !(scope?.busy ?? false) &&
        !(scope?.keyboardVisible ?? false) &&
        MediaQuery.viewInsetsOf(context).bottom == 0;
    final cubit = scope?.guides;
    if (cubit != _cubit) {
      _cubit?.end(this, interrupted: true);
      _cubit = cubit;
    }
    if (cubit == null ||
        cubit.state.record(GuideId.game(widget.mode)).status.finished) {
      _live = true;
    } else {
      _schedule();
    }
  }

  void _status(AnimationStatus status) {
    if (status == AnimationStatus.completed) _schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _schedule();
  }

  void _schedule() {
    if (_pending || _live) return;
    _pending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pending = false;
      // A notification can put another feature above this route. Release
      // the slot and resume the same step when we return to this game.
      if (mounted && !_live && ModalRoute.isCurrentOf(context) == false) {
        _cubit?.end(this, interrupted: true);
        return;
      }
      if (!mounted ||
          _live ||
          !_current ||
          _transition?.isCompleted == false ||
          (WidgetsBinding.instance.lifecycleState ??
                  AppLifecycleState.resumed) !=
              AppLifecycleState.resumed) {
        return;
      }
      final c = _cubit!;
      if (c.state.run != null) return;
      final id = GuideId.game(widget.mode);
      final lesson = id.lesson(
        context.l10n,
        kids: context.worldPalette.mode.isChildren,
      );
      c.begin(id, this, lesson.steps.length);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void dispose() {
    _transition?.removeStatusListener(_status);
    WidgetsBinding.instance.removeObserver(this);
    _cubit?.end(this, interrupted: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_live) return widget.child;
    final c = _cubit!;

    return BlocConsumer<GuideCubit, GuideState>(
      bloc: c,
      listenWhen: (before, current) =>
          before.run != null && current.run == null,
      listener: (_, _) => _schedule(),
      builder: (context, state) {
        final active = state.run?.owner == this;
        return Stack(
          fit: StackFit.expand,
          children: [
            // Keep the stage visible while waiting for the route / keyboard.
            // The practice board draws its own world on the second step.
            if (!active || state.run!.step == 0)
              RealmScene(
                location: widget.stageId,
                fallback: switch (widget.mode) {
                  GameMode.spellForge => 'forge',
                  GameMode.bossBattle => 'academy',
                  _ => 'grove',
                },
                enabled: _current && !MediaQuery.disableAnimationsOf(context),
                shade: Colors.transparent,
              ),
            if (active)
              GuideLesson(
                key: ObjectKey(c),
                cubit: c,
                owner: this,
                beforeGame: true,
                onClose: () => setState(() => _live = true),
              )
            else
              const Center(child: CircularProgressIndicator()),
            if (!active || state.run!.step == 0)
              const SafeArea(
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Material(
                    color: Colors.black54,
                    shape: CircleBorder(),
                    child: CloseButton(color: Colors.white),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
