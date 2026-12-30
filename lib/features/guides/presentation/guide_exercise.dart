import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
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
    Widget button(String text, int i, IconData icon) => OutlinedButton.icon(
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
          _speech = sl<SpeechService>();
          unawaited(_speech!.speak('sun'));
        }
      },
    );
    final feedback = switch (widget.exercise) {
      Exercise.marker => _choice == 1 ? l.guideSuccess : l.guideLockReason,
      Exercise.hat => l.guideExample,
      Exercise.lookup => l.guideSun,
      Exercise.listen =>
        context.read<SettingsCubit>().state.ttsEnabled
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
      Exercise.hat => [
        CompanionFigure.preview(
          companionId: kids ? 'animal_fox' : 'knight_lyra',
          level: 1,
          size: 104,
          animate: false,
          equippedItems: {
            if (_choice == 1)
              CompanionItemSlot.headgear.storageKey: kids
                  ? 'kid_hat_jubilee'
                  : 'hat_rosalie',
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
