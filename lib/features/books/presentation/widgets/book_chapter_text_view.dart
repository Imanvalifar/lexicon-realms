import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_state.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reader_tools.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reading_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../../../story_reader/domain/entities/story_models.dart';
import '../../../story_reader/presentation/widgets/word_detail_sheet.dart';
import '../cubit/book_reader_cubit.dart';
import '../cubit/book_reader_state.dart';

/// High-performance per-word interactive chapter renderer.
///
/// Renders plain `TextSpan` runs (NO per-word `TapGestureRecognizer`s or
/// `WidgetSpan`s). Thousands of recognizer spans create thousands of semantics
/// nodes and freeze the UI isolate on mid-range devices. Instead we use ONE
/// `RichText` and resolve taps with `TextPainter.getPositionForOffset` +
/// binary search over precomputed token offsets (O(log n) per tap).
class BookChapterTextView extends StatefulWidget {
  const BookChapterTextView({super.key, required this.cubit, this.uid});
  final String? uid;

  final BookReaderCubit cubit;

  @override
  State<BookChapterTextView> createState() => _BookChapterTextViewState();
}

class _BookChapterTextViewState extends State<BookChapterTextView> {
  TextPainter? _painter;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cachedSpanTree = null;
  }

  @override
  void dispose() {
    _painter?.dispose();
    super.dispose();
  }

  int _cachedChapterVersion = -1;
  List<StoryToken> _cachedTokens = const [];
  List<int> _tokenStarts = const [];
  Map<int, String> _sentenceTextByIndex = const {};
  TextSpan? _cachedSpanTree;
  String _fullText = '';

  void _ensureSpanCache(
    List<StoryToken> tokens,
    int chapterVersion,
    TextStyle baseStyle,
  ) {
    if (_cachedSpanTree != null &&
        _cachedChapterVersion == chapterVersion &&
        identical(_cachedTokens, tokens)) {
      return;
    }
    final spans = <InlineSpan>[];
    final starts = List<int>.filled(tokens.length, 0, growable: false);
    final sentenceBuf = <int, StringBuffer>{};
    var offset = 0;
    for (var i = 0; i < tokens.length; i++) {
      final t = tokens[i];
      starts[i] = offset;
      offset += t.text.length;
      sentenceBuf.putIfAbsent(t.sentenceIndex, StringBuffer.new).write(t.text);
      if (!t.isWord) {
        spans.add(TextSpan(text: t.text, style: baseStyle));
        continue;
      }
      final status = widget.cubit.statusFor(t.lemmaId);
      spans.add(
        TextSpan(
          text: t.text,
          style: baseStyle.merge(wordStyle(context, status)),
        ),
      );
    }

    _tokenStarts = starts;
    _sentenceTextByIndex = {
      for (final e in sentenceBuf.entries) e.key: e.value.toString(),
    };
    _fullText = tokens.map((t) => t.text).join();
    _cachedSpanTree = TextSpan(style: baseStyle, children: spans);
    _cachedChapterVersion = chapterVersion;
    _cachedTokens = tokens;
  }

  int? _wordIndexAtOffset(int charOffset) {
    final tokens = _cachedTokens;
    final starts = _tokenStarts;
    if (tokens.isEmpty || starts.isEmpty || _fullText.isEmpty) return null;
    final target = charOffset.clamp(0, _fullText.length - 1);

    var lo = 0;
    var hi = starts.length - 1;
    var found = 0;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      if (starts[mid] <= target) {
        found = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }

    bool isWordAt(int i) => i >= 0 && i < tokens.length && tokens[i].isWord;
    final endFound = starts[found] + tokens[found].text.length;
    if (isWordAt(found) && target < endFound) return found;

    // Tapped on a space/punctuation boundary: snap to adjacent word token.
    for (final candidate in [found + 1, found - 1]) {
      if (isWordAt(candidate)) return candidate;
    }
    // Bounded scan for nearest word within 3 tokens.
    for (var d = 2; d <= 3; d++) {
      if (isWordAt(found + d)) return found + d;
      if (isWordAt(found - d)) return found - d;
    }
    return null;
  }

  void _handleTapUp(TapUpDetails details, TextPainter painter) {
    final offset = painter.getPositionForOffset(details.localPosition).offset;
    final wordIndex = _wordIndexAtOffset(offset);
    if (wordIndex == null || !mounted) return;
    final token = _cachedTokens[wordIndex];
    final sentence = _sentenceTextByIndex[token.sentenceIndex] ?? '';
    WordDetailSheet.show(
      context,
      actions: widget.cubit,
      token: token,
      sectionText: sentence,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookReaderCubit, BookReaderState>(
      bloc: widget.cubit,
      buildWhen: (p, n) =>
          p.chapterVersion != n.chapterVersion ||
          !identical(p.tokens, n.tokens),
      builder: (context, state) {
        final tokens = state.tokens;
        if (tokens.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Text('No text available for this chapter.'),
          );
        }
        final baseStyle = context.prose();
        _ensureSpanCache(tokens, state.chapterVersion, baseStyle);
        final spanTree = _cachedSpanTree!;

        return Directionality(
          textDirection: TextDirection.ltr,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxWidth = constraints.maxWidth.isFinite
                    ? constraints.maxWidth
                    : double.infinity;
                _painter?.dispose();
                final painter = _painter = TextPainter(
                  text: spanTree,
                  textAlign: TextAlign.left,
                  textDirection: TextDirection.ltr,
                  textScaler: MediaQuery.textScalerOf(context),
                  locale: Localizations.localeOf(context),
                )..layout(maxWidth: maxWidth);
                final text = RichText(
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.left,
                  textScaler: MediaQuery.textScalerOf(context),
                  text: spanTree,
                );
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) => _handleTapUp(d, painter),
                  child: widget.uid == null
                      ? text
                      : BlocBuilder<PlaybackCubit, PlaybackState>(
                          bloc: sl<PlaybackCubit>(),
                          buildWhen: (before, after) {
                            (Object?, String?)? highlight(PlaybackState s) =>
                                s.uid == widget.uid &&
                                    s.playing &&
                                    s.part?.number == state.chapterNumber
                                ? (s.utterance, s.tokenId)
                                : null;
                            return highlight(before) != highlight(after);
                          },
                          builder: (context, s) {
                            final phrase = s.utterance;
                            if (s.uid != widget.uid ||
                                !s.playing ||
                                s.part?.number != state.chapterNumber ||
                                phrase == null) {
                              return text;
                            }
                            final token = phrase.tokens
                                .where((t) => t.id == s.tokenId)
                                .firstOrNull;
                            final start = token?.startChar ?? phrase.start;
                            final end =
                                token?.endChar ??
                                (phrase.start + phrase.text.length);
                            final boxes = painter.getBoxesForSelection(
                              TextSelection(
                                baseOffset: start,
                                extentOffset: end,
                              ),
                            );
                            return Stack(
                              children: [
                                for (final box in boxes)
                                  Positioned.fromRect(
                                    rect: box.toRect(),
                                    child: ColoredBox(
                                      color: context.accent.withValues(
                                        alpha: token == null ? .2 : .4,
                                      ),
                                    ),
                                  ),
                                text,
                              ],
                            );
                          },
                        ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
