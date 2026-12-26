import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/story_models.dart';
import '../cubit/story_reader_cubit.dart';
import '../cubit/story_reader_state.dart';
import '../theme/story_reader_theme.dart';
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
  const StoryParagraphView({super.key, required this.tokenized});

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
    final theme =
        Theme.of(context).extension<StoryReaderTheme>() ??
        const StoryReaderTheme.defaults();
    final l10n = context.l10n;
    final baseStyle = TextStyle(
      fontFamily: 'Nunito',
      fontSize: theme.baseFontSize,
      fontWeight: FontWeight.w500,
      height: 1.5,
      color: theme.knownColor,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgSurface.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        padding: const EdgeInsets.fromLTRB(18, 12, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  '${section.index + 1}',
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textMuted,
                  ),
                ),
                const Spacer(),
                if (section.hasVerifiedTimings)
                  const Padding(
                    padding: EdgeInsets.only(right: 6),
                    child: Icon(
                      Icons.record_voice_over_rounded,
                      size: 15,
                      color: AppColors.accent,
                    ),
                  ),
                InkWell(
                  onTap: () => cubit.playSection(section.index),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.volume_up_rounded,
                          size: 20,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.storyPlaySection,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Directionality(
              textDirection: TextDirection.ltr,
              child: BlocBuilder<StoryReaderCubit, StoryReaderState>(
                bloc: cubit,
                buildWhen: (prev, next) =>
                    prev.sectionVersions[section.id] !=
                    next.sectionVersions[section.id],
                builder: (context, state) {
                  final themeExt =
                      Theme.of(context).extension<StoryReaderTheme>() ?? theme;
                  final spans = <InlineSpan>[];
                  for (final token in widget.tokenized.tokens) {
                    if (!token.isWord) {
                      spans.add(TextSpan(text: token.text, style: baseStyle));
                      continue;
                    }
                    final status = cubit.statusForToken(token);
                    final isPlayback =
                        state.isPlaying && state.activeTokenId == token.id;
                    final spanStyle = TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: themeExt.baseFontSize,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ).merge(themeExt.styleFor(status, isPlayback: isPlayback));
                    spans.add(
                      TextSpan(
                        text: token.text,
                        style: spanStyle,
                        recognizer: _recognizerFor(token, cubit),
                      ),
                    );
                  }
                  return RichText(
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                    text: TextSpan(style: baseStyle, children: spans),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
