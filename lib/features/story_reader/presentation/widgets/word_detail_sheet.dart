import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reading_theme.dart';
import 'package:lexicon_realms/features/vocabulary/data/services/audio_cache_service.dart';
import 'package:lexicon_realms/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:lexicon_realms/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/story_word_lookup.dart';
import '../../data/services/url_audio_player.dart';
import '../../domain/entities/reader_word_status.dart';
import '../../domain/entities/story_models.dart';
import '../theme/story_reader_theme.dart';
import 'word_knowledge_actions.dart';

/// Bottom sheet for a tapped story word: lemma-aware dictionary entry, IPA,
/// Persian translation, English definition & example, MP3/TTS playback,
/// context-ranked sense selection, and explicit knowledge actions.
final class WordDetailSheet extends StatelessWidget {
  const WordDetailSheet({
    super.key,
    required this.actions,
    required this.token,
    required this.sectionText,
  });

  final WordKnowledgeActions actions;
  final StoryToken token;
  final String sectionText;

  static Future<void> show(
    BuildContext context, {
    required WordKnowledgeActions actions,
    required StoryToken token,
    required String sectionText,
  }) {
    if (sl.isRegistered<PlaybackCubit>()) {
      unawaited(sl<PlaybackCubit>().pause());
    }
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => WordDetailSheet(
        actions: actions,
        token: token,
        sectionText: sectionText,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: _WordDetailBody(
              actions: actions,
              token: token,
              sectionText: sectionText,
            ),
          ),
        ),
      ),
    );
  }
}

class _WordDetailBody extends StatefulWidget {
  const _WordDetailBody({
    required this.actions,
    required this.token,
    required this.sectionText,
  });

  final WordKnowledgeActions actions;
  final StoryToken token;
  final String sectionText;

  @override
  State<_WordDetailBody> createState() => _WordDetailBodyState();
}

class _WordDetailBodyState extends State<_WordDetailBody> {
  late final StoryWordLookup _lookup;

  /// Canonical `words.id` currently displayed & acted upon.
  String? _activeLemmaId;
  VocabularyEntry? _entry;
  final Map<String, VocabularyEntry?> _candidateEntries = {};
  bool _loading = true;
  int _senseIndex = 0;
  bool _reviewMode = false;
  bool _revealed = false;
  bool _actionDone = false;
  ({String? meaningFa, String? definitionEn, String? exampleEn})? _exprInfo;
  AudioPlayer? _audioPlayer;

  @override
  void initState() {
    super.initState();
    _lookup = sl<StoryWordLookup>();
    _activeLemmaId = widget.token.lemmaId;
    unawaited(widget.actions.recordTokenEncounter(widget.token));
    unawaited(_load());
  }

  @override
  void dispose() {
    unawaited(_audioPlayer?.dispose());
    super.dispose();
  }

  Future<void> _load() async {
    final altIds = widget.token.candidateLemmaIds;
    final futures = <Future<void>>[];
    if (_activeLemmaId != null) {
      futures.add(_fetchFor(_activeLemmaId!));
    } else {
      futures.add(_fetchSurface());
    }
    for (final id in altIds) {
      if (id != _activeLemmaId) {
        futures.add(
          _lookup.forLemma(id).then((e) {
            _candidateEntries[id] = e;
          }),
        );
      }
    }
    await Future.wait(futures);
    if (widget.token.expressionId != null) {
      try {
        _exprInfo = await _lookup.expressionDetails(widget.token.expressionId!);
      } catch (_) {}
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _fetchFor(String lemmaId) async {
    try {
      final entry = await _lookup.forLemma(lemmaId);
      _candidateEntries[lemmaId] = entry;
      if (lemmaId == _activeLemmaId) {
        _entry = entry;
        _senseIndex = entry == null
            ? 0
            : StoryWordLookup.bestSenseIndex(
                entry: entry,
                contextSentence: widget.sectionText,
                tokenSurface: widget.token.text,
              );
      }
    } catch (_) {
      if (lemmaId == _activeLemmaId) _entry = null;
    }
  }

  Future<void> _fetchSurface() async {
    try {
      final entry = await _lookup.forSurface(widget.token.text);
      if (mounted) {
        setState(() {
          _entry = entry;
          _activeLemmaId = entry?.dictionaryId ?? widget.token.lemmaId;
          _senseIndex = entry == null
              ? 0
              : StoryWordLookup.bestSenseIndex(
                  entry: entry,
                  contextSentence: widget.sectionText,
                  tokenSurface: widget.token.text,
                );
        });
      }
    } catch (_) {}
  }

  Future<void> _playPronunciation() async {
    final entry = _entry;
    final word = entry?.english ?? widget.token.text;
    final url = entry?.audioUrl;
    if (url != null && url.isNotEmpty) {
      try {
        if (kIsWeb) {
          // Stream directly via a plain <audio> element (no CORS needed).
          if (await playUrlAudioDirect(url)) return;
          if (!mounted) return;
          await widget.actions.pronounce(word);
          return;
        }
        final p = _audioPlayer ??= AudioPlayer();
        await p.stop();
        if (sl.isRegistered<AudioCacheService>()) {
          final file = await sl<AudioCacheService>().resolve(url);
          if (!mounted) return;
          if (file != null && file.existsSync()) {
            await p.play(DeviceFileSource(file.path));
            return;
          }
        }
      } catch (_) {}
    }
    await widget.actions.pronounce(word);
  }

  ReaderWordStatus get _currentStatus {
    final lid = _activeLemmaId;
    if (lid == null) return ReaderWordStatus.unknown;
    return widget.actions.statusFor(lid);
  }

  Future<void> _applyStatus(ReaderWordStatus status) async {
    final lid = _activeLemmaId;
    if (lid == null) return;
    await widget.actions.markLemmaStatus(
      lemmaId: lid,
      lemmaEnglish: _entry?.english ?? widget.token.lemma ?? lid,
      status: status,
    );
    if (!mounted) return;
    setState(() {
      _reviewMode = false;
      _actionDone = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.storyStatusUpdatedAll),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _submitReview(bool knewIt) async {
    final lid = _activeLemmaId;
    if (lid == null) return;
    await widget.actions.reviewLemma(
      lemmaId: lid,
      lemmaEnglish: _entry?.english ?? widget.token.lemma ?? lid,
      knewIt: knewIt,
    );
    if (!mounted) return;
    setState(() {
      _reviewMode = false;
      _revealed = false;
      _actionDone = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entry = _entry;
    final theme =
        Theme.of(context).extension<StoryReaderTheme>() ??
        const StoryReaderTheme.defaults();

    if (_loading) {
      return const SizedBox(
        height: 260,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final senses = entry?.senses ?? const <WordSense>[];
    final safeSenseIndex = senses.isEmpty
        ? 0
        : _senseIndex.clamp(0, senses.length - 1).toInt();
    final bestGuess = senses.isEmpty
        ? 0
        : StoryWordLookup.bestSenseIndex(
            entry: entry!,
            contextSentence: widget.sectionText,
            tokenSurface: widget.token.text,
          );
    final sense = senses.isEmpty ? null : senses[safeSenseIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderBright,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.token.text,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (widget.token.lemma != null &&
                        widget.token.lemma!.toLowerCase() !=
                            widget.token.text.toLowerCase()) ...[
                      const SizedBox(height: 2),
                      Text(
                        '→  ${widget.token.lemma}',
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (entry?.ipa != null && entry!.ipa!.isNotEmpty)
                          (entry.ipa!.startsWith('/')
                              ? entry.ipa!
                              : '/${entry.ipa}/')
                        else
                          '',
                        if (sense != null) l10n.posLabel(sense.partOfSpeech),
                        if (entry?.level != null) entry!.level!,
                      ].where((s) => s.isNotEmpty).join('  •  '),
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            const GuideButton(GuideId.word),
            GuideTarget(
              GuideId.word,
              0,
              child: IconButton(
                tooltip: l10n.listen,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.accent.withValues(alpha: 0.2),
                ),
                onPressed: _playPronunciation,
                icon: const Icon(
                  Icons.volume_up_rounded,
                  color: AppColors.accent,
                  size: 28,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (entry != null && sl.isRegistered<PlayerProgressRepository>())
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.bookmark_add_outlined),
              label: Text(l10n.librarySaveWord),
              style: TextButton.styleFrom(foregroundColor: AppColors.accent),
              onPressed: () async {
                try {
                  await sl<PlayerProgressRepository>().setSaved(
                    entry.dictionaryId,
                    true,
                  );
                  if (context.mounted) {
                    context.notice(l10n.librarySavedWord);
                    Navigator.pop(context);
                  }
                } catch (_) {
                  if (context.mounted) context.notice(l10n.libraryStorageError);
                }
              },
            ),
          ),
        // Status chip
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorFor(_currentStatus).withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _statusLabel(l10n, _currentStatus),
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: _currentStatus == ReaderWordStatus.unknown
                      ? theme.unknownColor
                      : theme.colorFor(_currentStatus),
                ),
              ),
            ),
          ],
        ),

        // Multiword expression banner
        if (_exprInfo != null || widget.token.expressionText != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${l10n.storyExpressionLabel}: ${widget.token.expressionText}',
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    fontSize: 13,
                  ),
                ),
                if (_exprInfo?.meaningFa?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 4),
                  Text(
                    _exprInfo!.meaningFa!,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppColors.gold,
                    ),
                  ),
                ],
                if (_exprInfo?.definitionEn?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 4),
                  Text(
                    _exprInfo!.definitionEn!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],

        // Alternative lemma chips (dictionary-provided, e.g. better -> good / well)
        if (widget.token.candidateLemmaIds.length > 1) ...[
          const SizedBox(height: 12),
          Text(
            l10n.storyAlternativeLemmas,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final id in widget.token.candidateLemmaIds)
                ChoiceChip(
                  label: Text(
                    _candidateEntries[id]?.english ??
                        (id == widget.token.lemmaId
                            ? widget.token.lemma
                            : null) ??
                        id.substring(0, id.length > 6 ? 6 : id.length),
                  ),
                  selected: _activeLemmaId == id,
                  onSelected: (_) async {
                    setState(() => _loading = true);
                    _activeLemmaId = id;
                    _candidateEntries.remove(id);
                    await _fetchFor(id);
                    if (mounted) setState(() => _loading = false);
                  },
                ),
            ],
          ),
        ],

        const SizedBox(height: 14),
        if (entry == null || sense == null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              l10n.storyNotInDict,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          )
        else ...[
          if (senses.length > 1) ...[
            Text(
              l10n.storyAllSenses,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < senses.length; i++)
                  ChoiceChip(
                    label: Text(
                      '${i + 1} • ${l10n.posLabel(senses[i].partOfSpeech)}',
                    ),
                    selected: i == safeSenseIndex,
                    onSelected: (_) => setState(() => _senseIndex = i),
                  ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          // Main sense card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.bgElevated.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: safeSenseIndex == bestGuess
                    ? AppColors.accent.withValues(alpha: 0.6)
                    : AppColors.borderSubtle,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (senses.length > 1 && safeSenseIndex == bestGuess)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      '✦  ${l10n.storyMeaningInContext}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                if (!(_reviewMode && !_revealed)) ...[
                  Text(
                    sense.translationFa,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.gold,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    sense.definitionEn,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 14,
                      color: AppColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                  if (sense.exampleEn != null &&
                      sense.exampleEn!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '“${sense.exampleEn}”',
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (sense.exampleFa != null &&
                      sense.exampleFa!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      sense.exampleFa!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ] else
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: () => setState(() => _revealed = true),
                      icon: const Icon(Icons.visibility_rounded, size: 18),
                      label: Text(l10n.storyShowMeaning),
                    ),
                  ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),
        // Knowledge action buttons
        if (_actionDone)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '✓  ${l10n.storyStatusUpdatedAll}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.success,
              ),
            ),
          ),

        if (_activeLemmaId != null) ...[
          if (_reviewMode) ...[
            if (_revealed) ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      onPressed: () => _submitReview(true),
                      icon: const Icon(Icons.check_rounded),
                      label: Text(l10n.storyIKnewIt),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.bgDeep,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                      onPressed: () => _submitReview(false),
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l10n.storyStillLearning),
                    ),
                  ),
                ],
              ),
            ],
          ] else ...[
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => _applyStatus(ReaderWordStatus.known),
              icon: const Icon(Icons.check_circle_rounded),
              label: Text(
                l10n.storyMarkKnown,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: GuideTarget(
                    GuideId.word,
                    1,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.accent,
                        side: const BorderSide(color: AppColors.accent),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: entry != null
                          ? () => setState(() {
                              _reviewMode = true;
                              _revealed = false;
                            })
                          : () => _applyStatus(ReaderWordStatus.learning),
                      icon: const Icon(Icons.school_rounded, size: 18),
                      label: Text(l10n.storyLearnOrReview),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.outlined(
                  tooltip: l10n.storyIgnore,
                  onPressed: () => _applyStatus(ReaderWordStatus.ignored),
                  icon: const Icon(Icons.visibility_off_rounded, size: 20),
                ),
                IconButton.outlined(
                  tooltip: l10n.storyResetStatus,
                  onPressed: () async {
                    await widget.actions.clearOverride(
                      lemmaId: _activeLemmaId!,
                      lemmaEnglish: _entry?.english ?? '',
                    );
                    if (mounted) setState(() {});
                  },
                  icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }

  static String _statusLabel(AppLocalizations l10n, ReaderWordStatus s) =>
      switch (s) {
        ReaderWordStatus.known => l10n.storyStatusKnown,
        ReaderWordStatus.learning => l10n.storyStatusLearning,
        ReaderWordStatus.ignored => l10n.storyStatusIgnored,
        ReaderWordStatus.unknown => l10n.storyStatusUnknown,
      };
}
