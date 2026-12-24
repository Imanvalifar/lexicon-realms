import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/utils/persian_text.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/xp_progress_bar.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/srs/domain/entities/review_card.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/features/vocabulary/data/services/audio_cache_service.dart';
import 'package:lexicon_realms/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:lexicon_realms/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

class LexiconBookTab extends StatefulWidget {
  const LexiconBookTab({super.key});

  @override
  State<LexiconBookTab> createState() => _LexiconBookTabState();
}

class _LexiconBookTabState extends State<LexiconBookTab> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _level = 'All';
  String _category = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _masteryColor(String label) {
    switch (label) {
      case 'Mastered':
        return AppColors.success;
      case 'Strong':
        return AppColors.accent;
      case 'Familiar':
        return const Color(0xFF60A5FA);
      case 'Learning':
        return AppColors.gold;
      default:
        return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final curriculum = context.watch<CurriculumCubit>().state;
    final bundle = curriculum.bundle;
    final srs = context.watch<SrsCubit>().state;
    final persianEnabled = context
        .watch<SettingsCubit>()
        .state
        .persianHintsEnabled;

    if (bundle == null) {
      return Center(
        child: curriculum.errorMessage != null
            ? Text(
                curriculum.errorMessage!,
                style: const TextStyle(color: AppColors.danger),
              )
            : const CircularProgressIndicator(),
      );
    }

    final allWords = bundle.words;
    final categories = [
      'All',
      ...{for (final w in allWords) w.category}.toList()..sort(),
    ];
    if (!categories.contains(_category)) _category = 'All';

    final q = _query.trim().toLowerCase();
    final filtered = allWords.where((w) {
      if (_level != 'All' && w.level != _level) return false;
      if (_category != 'All' && w.category != _category) return false;
      if (q.isEmpty) return true;
      return w.word.toLowerCase().contains(q) ||
          w.translationFa.contains(q) ||
          w.definitionEn.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                ),
                decoration: InputDecoration(
                  hintText: context.l10n.searchWords(allWords.length),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.accent,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.bgSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final lv in const [
                      'All',
                      'A1',
                      'A2',
                      'B1',
                      'B2',
                      'C1',
                      'C2',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(lv == 'All' ? context.l10n.all : lv),
                          selected: _level == lv,
                          onSelected: (_) => setState(() => _level = lv),
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w900,
                            color: _level == lv
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    DropdownMenu<String>(
                      initialSelection: _category,
                      width: 230,
                      onSelected: (v) => setState(() => _category = v ?? 'All'),
                      dropdownMenuEntries: [
                        for (final c in categories)
                          DropdownMenuEntry(
                            value: c,
                            label: c == 'All'
                                ? context.l10n.allCategories
                                : context.l10n.categoryLabel(c),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    context.l10n.wordsCount(filtered.length),
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 15,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    context.l10n.srsSummary(srs.masteredCount, srs.dueCount),
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Text(
                    context.l10n.noMatchingWords,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    // Column count adapts to width; a fixed card height keeps
                    // emoji + word + phonetic + gloss + mastery chip from ever
                    // overflowing on narrow phones or with larger text scales.
                    final columns = (constraints.maxWidth / 190).floor().clamp(
                      2,
                      5,
                    );
                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 162,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final w = filtered[i];
                        final card = srs.cards[w.id];
                        final label = context.l10n.masteryLabel(card);
                        final mc = _masteryColor(card?.masteryLabel ?? 'New');
                        return GlassCard(
                          onTap: () =>
                              _openWordDetail(context, w, card, persianEnabled),
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    w.emoji,
                                    style: const TextStyle(fontSize: 26),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      w.word,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 21,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.2,
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      w.level,
                                      style: const TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 11,
                                        color: AppColors.accent,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${w.phonetic} • ${context.l10n.posLabel(w.pos)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              if (persianEnabled)
                                Expanded(
                                  child: Text(
                                    w.translationFa,
                                    textDirection: directionForText(
                                      w.translationFa,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Nunito',
                                      fontSize: 15,
                                      height: 1.2,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.gold,
                                    ),
                                  ),
                                )
                              else
                                Expanded(
                                  child: Text(
                                    w.definitionEn,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Nunito',
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: mc.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      label,
                                      style: TextStyle(
                                        fontFamily: 'Nunito',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                        color: mc,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  const Icon(
                                    Icons.volume_up_rounded,
                                    size: 17,
                                    color: AppColors.textMuted,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _openWordDetail(
    BuildContext context,
    WordItem word,
    ReviewCard? card,
    bool persianEnabled,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _WordDetailSheet(
        word: word,
        card: card,
        persianEnabled: persianEnabled,
      ),
    );
  }
}

/// Word detail sheet backed by the vocabulary database. Shows every sense of
/// the word with its own definition and Persian translation (polysemy is not
/// flattened), plus favorites and translation reporting.
class _WordDetailSheet extends StatefulWidget {
  const _WordDetailSheet({
    required this.word,
    required this.card,
    required this.persianEnabled,
  });

  final WordItem word;
  final ReviewCard? card;
  final bool persianEnabled;

  @override
  State<_WordDetailSheet> createState() => _WordDetailSheetState();
}

class _WordDetailSheetState extends State<_WordDetailSheet> {
  late final Future<VocabularyEntry?> _entryFuture;
  bool _favorite = false;
  VocabularyEntry? _entry;
  AudioPlayer? _audioPlayer;

  @override
  void dispose() {
    unawaited(_audioPlayer?.dispose());
    super.dispose();
  }

  /// Plays the Openjam MP3 from the local audio cache (downloading once when
  /// online) and falls back to offline TTS when no recording is available.
  Future<void> _playPronunciation() async {
    final url = _entry?.audioUrl;
    final fallbackWord = widget.word.word;
    if (url != null && url.isNotEmpty && sl.isRegistered<AudioCacheService>()) {
      final file = await sl<AudioCacheService>().resolve(url);
      if (!mounted) return;
      if (file != null && file.existsSync()) {
        final player = _audioPlayer ??= AudioPlayer();
        try {
          await player.stop();
          await player.play(DeviceFileSource(file.path));
          return;
        } catch (_) {
          // Fall through to TTS.
        }
      }
    }
    await sl<SpeechService>().speak(fallbackWord);
  }

  @override
  void initState() {
    super.initState();
    _entryFuture = _loadEntry();
    _loadFavorite();
  }

  Future<VocabularyEntry?> _loadEntry() async {
    if (!sl.isRegistered<VocabularyRepository>()) return null;
    try {
      final entry = await sl<VocabularyRepository>().lookup(
        widget.word.word,
        allowRemote: true,
      );
      _entry = entry;
      return entry;
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadFavorite() async {
    if (!sl.isRegistered<PlayerProgressRepository>()) return;
    final id = _entry?.id ?? widget.word.id;
    final fav = await sl<PlayerProgressRepository>().isFavorite(id);
    if (mounted) setState(() => _favorite = fav);
  }

  Future<void> _toggleFavorite() async {
    if (!sl.isRegistered<PlayerProgressRepository>()) return;
    final id = _entry?.id ?? widget.word.id;
    final next = !_favorite;
    setState(() => _favorite = next);
    await sl<PlayerProgressRepository>().setFavorite(id, next);
  }

  Future<void> _reportTranslation(
    VocabularyEntry? entry,
    String meaning,
  ) async {
    if (!sl.isRegistered<PlayerProgressRepository>()) return;
    final senseId =
        entry?.primarySense?.id ?? entry?.dictionaryId ?? widget.word.id;
    await sl<PlayerProgressRepository>().reportTranslation(
      senseId: senseId,
      meaning: meaning,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.l10n.reportSubmitted),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Color _masteryColor(String label) {
    switch (label) {
      case 'Mastered':
        return AppColors.success;
      case 'Strong':
        return AppColors.accent;
      case 'Familiar':
        return const Color(0xFF60A5FA);
      case 'Learning':
        return AppColors.gold;
      default:
        return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.word;
    final speech = sl<SpeechService>();
    final l10n = context.l10n;
    final masteryColor = _masteryColor(widget.card?.masteryLabel ?? 'New');
    final localizedMastery = l10n.masteryLabel(widget.card);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: FutureBuilder<VocabularyEntry?>(
            future: _entryFuture,
            builder: (context, snapshot) {
              final entry = snapshot.data;
              final senses = entry?.senses ?? const <WordSense>[];
              final primaryTranslation =
                  (entry?.translationFa.isNotEmpty ?? false)
                  ? entry!.translationFa
                  : word.translationFa;
              final phonetic = (entry?.ipa?.isNotEmpty ?? false)
                  ? entry!.ipa!
                  : word.phonetic;
              final pos = entry?.pos.isNotEmpty == true ? entry!.pos : word.pos;
              final category = (entry?.primaryCategory?.isNotEmpty ?? false)
                  ? entry!.primaryCategory!
                  : word.category;
              final exampleEn = (entry?.exampleEn?.isNotEmpty ?? false)
                  ? entry!.exampleEn!
                  : word.exampleEn;
              final exampleFa = (entry?.exampleFa?.isNotEmpty ?? false)
                  ? entry!.exampleFa!
                  : word.exampleFa;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        entry?.emoji ?? word.emoji,
                        style: const TextStyle(fontSize: 46),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              word.word,
                              style: const TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 36,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '$phonetic  •  ${context.l10n.posLabel(pos)}  •  ${word.level}  •  ${context.l10n.categoryLabel(category)}',
                              style: const TextStyle(
                                fontFamily: 'Nunito',
                                color: AppColors.accent,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.listen,
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.accent.withValues(
                            alpha: 0.2,
                          ),
                        ),
                        onPressed: _playPronunciation,
                        icon: const Icon(
                          Icons.volume_up_rounded,
                          color: AppColors.accent,
                        ),
                        iconSize: 28,
                      ),
                      IconButton(
                        tooltip: _favorite
                            ? l10n.removeFavorite
                            : l10n.addFavorite,
                        onPressed: _toggleFavorite,
                        icon: Icon(
                          _favorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: _favorite
                              ? AppColors.danger
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (widget.persianEnabled)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        primaryTranslation,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppColors.gold,
                        ),
                      ),
                    ),
                  if (senses.length > 1) ...[
                    Text(
                      l10n.meanings,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final sense in senses)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.bgElevated,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.25,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    l10n.posLabel(sense.partOfSpeech),
                                    style: const TextStyle(
                                      fontFamily: 'Nunito',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                ),
                                if (sense.isCurated) ...[
                                  const SizedBox(width: 6),
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 15,
                                    color: AppColors.success,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              sense.definitionEn,
                              style: const TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 15,
                                height: 1.35,
                                color: Colors.white,
                              ),
                            ),
                            if (sense.translationFa.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                sense.translationFa,
                                textDirection: TextDirection.rtl,
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.gold,
                                ),
                              ),
                            ],
                            if (sense.exampleEn != null &&
                                sense.exampleEn!.isNotEmpty) ...[
                              const SizedBox(height: 4),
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
                          ],
                        ),
                      ),
                  ] else
                    Text(
                      entry?.definitionEn.isNotEmpty == true
                          ? entry!.definitionEn
                          : word.definitionEn,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 17,
                        height: 1.4,
                        color: Colors.white,
                      ),
                    ),
                  const SizedBox(height: 14),
                  if (exampleEn.isNotEmpty && senses.length <= 1)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.bgElevated,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.exampleLabel,
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: AppColors.accent,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '“$exampleEn”',
                                  style: const TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 16,
                                    fontStyle: FontStyle.italic,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    unawaited(speech.speak(exampleEn)),
                                icon: const Icon(
                                  Icons.volume_up_rounded,
                                  color: AppColors.accent,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                          if (widget.persianEnabled &&
                              exampleFa.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              exampleFa,
                              textDirection: TextDirection.rtl,
                              style: const TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  if (word.synonyms.isNotEmpty)
                    _ChipSection(
                      title: l10n.synonyms,
                      items: word.synonyms,
                      color: AppColors.success,
                    ),
                  if (word.antonyms.isNotEmpty)
                    _ChipSection(
                      title: l10n.antonyms,
                      items: word.antonyms,
                      color: AppColors.danger,
                    ),
                  if (word.collocations.isNotEmpty)
                    _ChipSection(
                      title: l10n.collocations,
                      items: word.collocations,
                      color: AppColors.accent,
                    ),
                  const SizedBox(height: 16),
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.memoryMastery,
                              style: const TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              localizedMastery,
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                color: masteryColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        XpProgressBar(
                          progress: widget.card?.mastery ?? 0.0,
                          height: 9,
                          color: masteryColor,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.card == null
                              ? l10n.notYetReviewed
                              : l10n.srsIntervalDetails(
                                  widget.card!.intervalDays,
                                  widget.card!.totalReviews,
                                  widget.card!.easeFactor.toStringAsFixed(2),
                                ),
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            onPressed: () =>
                                _reportTranslation(entry, primaryTranslation),
                            icon: const Icon(Icons.flag_outlined, size: 16),
                            label: Text(
                              l10n.reportTranslation,
                              style: const TextStyle(
                                fontFamily: 'Nunito',
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ChipSection extends StatelessWidget {
  const _ChipSection({
    required this.title,
    required this.items,
    required this.color,
  });

  final String title;
  final List<String> items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in items)
                ActionChip(
                  label: Text(
                    item,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  backgroundColor: color.withValues(alpha: 0.14),
                  side: BorderSide(color: color.withValues(alpha: 0.35)),
                  onPressed: () => unawaited(sl<SpeechService>().speak(item)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
