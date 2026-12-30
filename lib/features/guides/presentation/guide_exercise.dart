import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_cubit.dart';
import 'package:lexicon_realms/features/progression/domain/services/progression_domain_service.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'guide_content.dart';

/// All sample choices are local. In particular there is no reference to a
/// progression, billing, word knowledge or playback repository.
class GuideExercise extends StatefulWidget {
  const GuideExercise(this.exercise, {super.key});
  final Exercise exercise;
  @override
  State<GuideExercise> createState() => _GuideExerciseState();
}

class _GuideExerciseState extends State<GuideExercise> {
  int? _choice;
  bool _revealed = false;
  SpeechService? _speech;
  bool _listening = false;
  @override
  void dispose() {
    unawaited(_speech?.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.worldPalette;
    final kids = p.mode.isChildren;
    final hat = kids ? 'kid_hat_jubilee' : 'hat_rosalie';
    final goals = widget.exercise == Exercise.goals
        ? const ProgressionDomainService().dailyQuestsFor(
            context.select((ProgressionBloc b) => b.state.profile),
          )
        : null;
    final goal = _choice == null ? null : goals?.elementAtOrNull(_choice!);
    Widget button(String text, int i, IconData icon) => OutlinedButton.icon(
      key: ValueKey('guide-sample-$i'),
      style: OutlinedButton.styleFrom(
        foregroundColor: p.textPrimary,
        minimumSize: Size(48, kids ? 54 : 48),
        backgroundColor: _choice == i ? p.primary.withValues(alpha: .14) : null,
      ),
      icon: Icon(icon),
      label: Text(text),
      onPressed: () {
        setState(() => _choice = i);
        if (widget.exercise == Exercise.listen &&
            context.read<SettingsCubit>().state.ttsEnabled) {
          // Short pronunciations and narration share the device engine.
          final player = sl<PlaybackCubit>().state;
          _listening = player.playing || player.busy;
          if (_listening) return;
          _speech = sl<SpeechService>();
          unawaited(_speech!.speak('sun'));
        }
      },
    );
    final feedback = switch (widget.exercise) {
      Exercise.marker => _choice == 1 ? l.guideSuccess : l.guideLockReason,
      Exercise.hat => l.guideExample,
      Exercise.gear => _choice == 1 ? l.guideSuccess : l.guideGearCost,
      Exercise.goals =>
        goal == null
            ? ''
            : '${l.questTitle(goal.id)} · ${goal.progress} / ${goal.target}',
      Exercise.bookmark => _choice == 1 ? l.guideSuccess : l.guideRetry,
      Exercise.lookup => l.guideSun,
      Exercise.listen =>
        _listening
            ? l.guideListeningNow
            : context.read<SettingsCubit>().state.ttsEnabled
            ? l.guideSun
            : l.guideMuted,
      Exercise.recall => _choice == 1 ? l.guideLater : l.guideSoon,
      Exercise.pair => _choice == 1 ? l.guidePairCorrect : l.guideRetry,
    };
    final items = switch (widget.exercise) {
      Exercise.marker => [
        button(l.guideLocked, 0, Icons.lock_rounded),
        button(l.guideUnlocked, 1, Icons.flag_rounded),
      ],
      Exercise.gear => [
        button(l.guideCoinAction, 0, Icons.toll_rounded),
        button(l.armoryTry, 1, Icons.visibility_rounded),
      ],
      Exercise.bookmark => [
        button(l.libraryReading, 0, Icons.auto_stories_outlined),
        button(l.libraryListening, 1, Icons.headphones_rounded),
      ],
      Exercise.goals => [
        for (final (index, q) in goals!.indexed)
          button(
            l.questTitle(q.id),
            index,
            q.isCompleted ? Icons.task_alt : Icons.flag_outlined,
          ),
      ],
      Exercise.hat => [
        CompanionFigure.preview(
          companionId: kids ? 'animal_fox' : 'knight_lyra',
          level: 1,
          size: 104,
          animate: false,
          equippedItems: {
            if (_choice == 1) CompanionItemSlot.headgear.storageKey: hat,
          },
        ),
        button(
          _choice == 1 ? l.guideSampleOff : l.guideSampleHat,
          _choice == 1 ? 0 : 1,
          Icons.checkroom_rounded,
        ),
      ],
      Exercise.lookup => [button('sun', 1, Icons.wb_sunny_rounded)],
      Exercise.listen => [button(l.guideListen, 1, Icons.volume_up_rounded)],
      Exercise.recall => [
        if (!_revealed)
          OutlinedButton(
            onPressed: () => setState(() => _revealed = true),
            child: Text(l.guideReveal),
          )
        else ...[
          Text(l.guideSun),
          button(l.guideForget, 0, Icons.refresh),
          button(l.guideRecall, 1, Icons.check),
        ],
      ],
      Exercise.pair => [
        button(l.guideReverse, 0, Icons.translate),
        button(l.guidePair, 1, Icons.translate),
      ],
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.exercise == Exercise.gear)
          Text(l.guideExample, style: TextStyle(color: p.textSecondary)),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: items,
        ),
        if (_choice != null)
          Semantics(
            liveRegion: true,
            child: Text(
              feedback,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: p.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }
}
