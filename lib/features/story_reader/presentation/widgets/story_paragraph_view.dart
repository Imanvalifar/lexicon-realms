import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/core/services/tts/voice_provider.dart';
import 'package:lexicon_realms/features/library/domain/library_item.dart';
import 'package:lexicon_realms/features/library/domain/reader_preferences.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_state.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/edition_cover.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reader_tools.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reading_theme.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/story_models.dart';
import '../cubit/story_reader_cubit.dart';
import '../cubit/story_reader_state.dart';

import 'word_detail_sheet.dart';

/// Renders ONE story section with an independently tappable `TextSpan` per word.
///
/// - Concatenating span texts reproduces the exact original paragraph.
/// - Non-word spans (spaces, punctuation) are untouched so typography is exact.
/// - Listens to `StoryReaderCubit` with a per-section `buildWhen` so changing a
///   word's status only rebuilds sections containing that lemma (and playback
///   only rebuilds sections with the previous/new spoken word).
/// - Manages and disposes gesture recognizers cleanly without rebuilding whole
///   story layout; `ListView` keeps scroll offset unchanged.
final class StoryParagraphView extends StatefulWidget {
  const StoryParagraphView({
    super.key,
    required this.tokenized,
    this.item,
    this.persian,
    this.mode = ReadingMode.english,
    this.onPlay,
  });
  final LibraryItem? item;
  final String? persian;
  final ReadingMode mode;
  final VoidCallback? onPlay;

  final TokenizedSection tokenized;

  @override
  State<StoryParagraphView> createState() => _StoryParagraphViewState();
}

class _StoryParagraphViewState extends State<StoryParagraphView> {
  final Map<String, TapGestureRecognizer> _recognizers =
      <String, TapGestureRecognizer>{};

  TapGestureRecognizer _recognizerFor(
    StoryToken token,
    StoryReaderCubit cubit,
  ) {
    final rec = _recognizers.putIfAbsent(
      token.id,
      () => TapGestureRecognizer(),
    );
    rec.onTap = () => _onTapToken(token, cubit);
    return rec;
  }

  void _onTapToken(StoryToken token, StoryReaderCubit cubit) {
    WordDetailSheet.show(
      context,
      actions: cubit,
      token: token,
      sectionText: widget.tokenized.section.text,
    );
  }

  @override
  void dispose() {
    for (final r in _recognizers.values) {
      r.dispose();
    }
    _recognizers.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoryReaderCubit>();
    final section = widget.tokenized.section;

    final item = widget.item;
    final labels = context.l10n;
    final junior = context.junior && item?.edition?.children == true;
    bool active(PlaybackState s) =>
        s.uid == item?.uid && s.part?.number == section.index && s.playing;
    Widget paragraph(PlaybackState? session) {
      final playing = session != null && active(session);
      final voice = playing ? session.utterance : null;
      final fa = voice?.language == VoiceLanguage.persian;
      final showEn = widget.mode != ReadingMode.persian || playing && !fa;
      final showFa =
          widget.persian != null && (widget.mode != ReadingMode.english || fa);
      final spoken = playing ? session.tokenId : null;
      final noTiming =
          playing && !session.speaking && session.part!.timings.isEmpty;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showEn)
            BlocBuilder<StoryReaderCubit, StoryReaderState>(
              bloc: cubit,
              buildWhen: (a, b) =>
                  a.sectionVersions[section.id] !=
                      b.sectionVersions[section.id] ||
                  a.activeTokenId != b.activeTokenId,
              builder: (context, state) => RichText(
                textDirection: TextDirection.ltr,
                textScaler: MediaQuery.textScalerOf(context),
                text: TextSpan(
                  style: context.prose(),
                  children: [
                    for (final t in widget.tokenized.tokens)
                      TextSpan(
                        text: t.text,
                        recognizer: t.isWord ? _recognizerFor(t, cubit) : null,
                        style: wordStyle(
                          context,
                          cubit.statusForToken(t),
                          spoken: t.id == (spoken ?? state.activeTokenId),
                          sentence:
                              noTiming ||
                              !fa &&
                                  spoken == null &&
                                  voice?.sentence == t.sentenceIndex,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          if (showFa) ...[
            if (showEn) const SizedBox(height: 10),
            _translation(
              context,
              fa
                  ? session?.persianRange ??
                        (voice!.start, voice.start + voice.text.length)
                  : null,
            ),
          ],
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 17, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (junior)
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox.square(
                  dimension: 188,
                  child: EditionIllustration(item!, page: section.index + 2),
                ),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  labels.librarySection(section.index + 1),
                  style: context.bodyCopy(13, context.accent, FontWeight.w900),
                ),
              ),
              IconButton(
                tooltip: labels.storyPlaySection,
                onPressed: widget.onPlay,
                constraints: BoxConstraints(
                  minHeight: context.target,
                  minWidth: context.target,
                ),
                icon: Icon(Icons.volume_up_outlined, color: context.accent),
              ),
            ],
          ),
          if (item != null)
            BlocBuilder<PlaybackCubit, PlaybackState>(
              bloc: sl<PlaybackCubit>(),
              buildWhen: (a, b) => active(a) || active(b),
              builder: (context, s) => paragraph(s),
            )
          else
            paragraph(null),
        ],
      ),
    );
  }

  Widget _translation(BuildContext context, (int, int)? range) {
    final text = widget.persian!;
    final valid =
        range != null &&
        range.$1 >= 0 &&
        range.$2 <= text.length &&
        range.$1 < range.$2;
    return Text.rich(
      TextSpan(
        children: [
          if (!valid)
            TextSpan(text: text)
          else ...[
            TextSpan(text: text.substring(0, range.$1)),
            TextSpan(
              text: text.substring(range.$1, range.$2),
              style: TextStyle(
                color: const Color(0xFF162035),
                backgroundColor: context.tint,
              ),
            ),
            TextSpan(text: text.substring(range.$2)),
          ],
        ],
      ),
      style: context.prose(persian: true),
      textDirection: TextDirection.rtl,
    );
  }
}
