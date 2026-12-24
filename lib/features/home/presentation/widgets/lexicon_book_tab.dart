import 'dart:async';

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
    final persianEnabled = context.watch<SettingsCubit>().state.persianHintsEnabled;

    if (bundle == null) {
      return Center(
        child: curriculum.errorMessage != null
            ? Text(curriculum.errorMessage!, style: const TextStyle(color: AppColors.danger))
            : const CircularProgressIndicator(),
      );
    }

    final allWords = bundle.words;
    final categories = ['All', ...{for (final w in allWords) w.category}.toList()..sort()];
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
                style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700),
                decoration: InputDecoration(
                  hintText: context.l10n.searchWords(allWords.length),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.accent),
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
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final lv in const ['All', 'A1', 'A2', 'B1', 'B2'])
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
                            color: _level == lv ? Colors.white : AppColors.textSecondary,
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
                            label: c == 'All' ? context.l10n.allCategories : context.l10n.categoryLabel(c),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(context.l10n.wordsCount(filtered.length), style: const TextStyle(fontFamily: 'Fredoka', fontSize: 15, color: AppColors.textSecondary)),
                  const Spacer(),
                  Text(context.l10n.srsSummary(srs.masteredCount, srs.dueCount),
                      style: const TextStyle(fontFamily: 'Nunito', fontSize: 13, color: AppColors.accent, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(child: Text(context.l10n.noMatchingWords, style: const TextStyle(color: AppColors.textSecondary)))
              : LayoutBuilder(
                  builder: (context, constraints) {
                    // Column count adapts to width; a fixed card height keeps
                    // emoji + word + phonetic + gloss + mastery chip from ever
                    // overflowing on narrow phones or with larger text scales.
                    final columns = (constraints.maxWidth / 190).floor().clamp(2, 5);
                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 152,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final w = filtered[i];
                        final card = srs.cards[w.id];
                        final label = context.l10n.masteryLabel(card);
                        final mc = _masteryColor(card?.masteryLabel ?? 'New');
                        return GlassCard(
                          onTap: () => _openWordDetail(context, w, card, persianEnabled),
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(w.emoji, style: const TextStyle(fontSize: 26)),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      w.word,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontFamily: 'Fredoka', fontSize: 21, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(w.level, style: const TextStyle(fontFamily: 'Fredoka', fontSize: 11, color: AppColors.accent)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${w.phonetic} • ${context.l10n.posLabel(w.pos)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontFamily: 'Nunito', fontSize: 11, color: AppColors.textMuted),
                              ),
                              const SizedBox(height: 6),
                              if (persianEnabled)
                                Expanded(
                                  child: Text(
                                    w.translationFa,
                                    textDirection: directionForText(w.translationFa),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontFamily: 'Nunito', fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.gold),
                                  ),
                                )
                              else
                                Expanded(
                                  child: Text(w.definitionEn, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Nunito', fontSize: 12, color: AppColors.textSecondary)),
                                ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(color: mc.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(8)),
                                    child: Text(label, style: TextStyle(fontFamily: 'Nunito', fontSize: 11, fontWeight: FontWeight.w900, color: mc)),
                                  ),
                                  const Spacer(),
                                  const Icon(Icons.volume_up_rounded, size: 17, color: AppColors.textMuted),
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

  void _openWordDetail(BuildContext context, WordItem word, ReviewCard? card, bool persianEnabled) {
    final speech = sl<SpeechService>();
    final masteryColor = _masteryColor(card?.masteryLabel ?? 'New');
    final localizedMastery = context.l10n.masteryLabel(card);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgSurface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(word.emoji, style: const TextStyle(fontSize: 46)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(word.word, style: const TextStyle(fontFamily: 'Fredoka', fontSize: 36, fontWeight: FontWeight.w700)),
                            Text(
                              '${word.phonetic}  •  ${context.l10n.posLabel(word.pos)}  •  ${word.level}  •  ${context.l10n.categoryLabel(word.category)}',
                                style: const TextStyle(fontFamily: 'Nunito', color: AppColors.accent, fontSize: 14, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () => unawaited(speech.speak(word.word)),
                        icon: const Icon(Icons.volume_up_rounded, color: AppColors.accent),
                        iconSize: 30,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (persianEnabled)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(word.translationFa, textDirection: TextDirection.rtl, style: const TextStyle(fontFamily: 'Nunito', fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.gold)),
                    ),
                  Text(word.definitionEn, style: const TextStyle(fontFamily: 'Nunito', fontSize: 17, height: 1.4, color: Colors.white)),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.bgElevated, borderRadius: BorderRadius.circular(18)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text('“${word.exampleEn}”', style: const TextStyle(fontFamily: 'Nunito', fontSize: 16, fontStyle: FontStyle.italic, height: 1.4))),
                            IconButton(onPressed: () => unawaited(speech.speak(word.exampleEn)), icon: const Icon(Icons.volume_up_rounded, color: AppColors.accent, size: 20)),
                          ],
                        ),
                        if (persianEnabled) ...[
                          const SizedBox(height: 6),
                          Text(word.exampleFa, textDirection: TextDirection.rtl, style: const TextStyle(fontFamily: 'Nunito', fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                        ],
                      ],
                    ),
                  ),
                  if (word.synonyms.isNotEmpty) _ChipSection(title: context.l10n.synonyms, items: word.synonyms, color: AppColors.success),
                  if (word.antonyms.isNotEmpty) _ChipSection(title: context.l10n.antonyms, items: word.antonyms, color: AppColors.danger),
                  if (word.collocations.isNotEmpty) _ChipSection(title: context.l10n.collocations, items: word.collocations, color: AppColors.accent),
                  const SizedBox(height: 16),
                  GlassCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(context.l10n.memoryMastery, style: const TextStyle(fontFamily: 'Fredoka', fontSize: 16, fontWeight: FontWeight.w600)),
                            Text(localizedMastery, style: TextStyle(fontFamily: 'Fredoka', color: masteryColor)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        XpProgressBar(progress: card?.mastery ?? 0.0, height: 9, color: masteryColor),
                        const SizedBox(height: 10),
                        Text(
                          card == null
                              ? context.l10n.notYetReviewed
                              : context.l10n.srsIntervalDetails(
                                  card.intervalDays,
                                  card.totalReviews,
                                  card.easeFactor.toStringAsFixed(2),
                                ),
                          style: const TextStyle(fontFamily: 'Nunito', fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ChipSection extends StatelessWidget {
  const _ChipSection({required this.title, required this.items, required this.color});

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
          Text(title, style: const TextStyle(fontFamily: 'Fredoka', fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in items)
                ActionChip(
                  label: Text(item, style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 13)),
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
