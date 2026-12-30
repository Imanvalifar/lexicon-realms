import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/session/presentation/navigation/session_launcher.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'lexicon/lexicon_category_grid.dart';
import 'lexicon/lexicon_progress_header.dart';
import 'lexicon/lexicon_word_card.dart';
import 'lexicon/previous_levels_banner.dart';

enum _WordStatusFilter { all, toLearn, learning, mastered }

/// Categorized Vocabulary Hub showing mastery progress, category folders
/// with learned vs remaining counts, and instant pronunciation.
class LexiconBookTab extends StatefulWidget {
  const LexiconBookTab({super.key});

  @override
  State<LexiconBookTab> createState() => _LexiconBookTabState();
}

class _LexiconBookTabState extends State<LexiconBookTab> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _level = 'All';
  String? _selectedCategory;
  _WordStatusFilter _statusFilter = _WordStatusFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final curriculum = context.watch<CurriculumCubit>().state;
    final bundle = curriculum.bundle;
    final srs = context.watch<SrsCubit>().state;
    final settings = context.watch<SettingsCubit>().state;
    final persianEnabled = settings.persianHintsEnabled;

    if (bundle == null) {
      return Center(
        child: curriculum.errorMessage != null
            ? Text(curriculum.errorMessage!, style: TextStyle(color: palette.danger))
            : const CircularProgressIndicator(),
      );
    }

    final allWords = bundle.words;
    var masteredCount = 0;
    var learningCount = 0;
    final categoryTotals = <String, int>{};
    final categoryLearned = <String, int>{};

    for (final w in allWords) {
      categoryTotals[w.category] = (categoryTotals[w.category] ?? 0) + 1;
      final card = srs.cards[w.id];
      if (card != null) {
        if (card.masteryLabel == 'Mastered' || card.masteryLabel == 'Strong') {
          masteredCount++;
          categoryLearned[w.category] = (categoryLearned[w.category] ?? 0) + 1;
        } else {
          learningCount++;
        }
      }
    }

    final categories = categoryTotals.keys.toList()..sort();
    final categoryStats = [
      for (final c in categories)
        CategoryStats(
          name: c,
          total: categoryTotals[c] ?? 0,
          learned: categoryLearned[c] ?? 0,
        ),
    ];

    final q = _query.trim().toLowerCase();
    final showWordList = _selectedCategory != null || q.isNotEmpty || _level != 'All' || _statusFilter != _WordStatusFilter.all;

    final filtered = allWords.where((w) {
      if (_selectedCategory != null && w.category != _selectedCategory) return false;
      if (_level != 'All' && w.level != _level) return false;
      final card = srs.cards[w.id];
      switch (_statusFilter) {
        case _WordStatusFilter.all:
          break;
        case _WordStatusFilter.toLearn:
          if (card != null) return false;
        case _WordStatusFilter.learning:
          if (card == null || card.masteryLabel == 'Mastered' || card.masteryLabel == 'Strong') return false;
        case _WordStatusFilter.mastered:
          if (card == null || (card.masteryLabel != 'Mastered' && card.masteryLabel != 'Strong')) return false;
      }
      if (q.isEmpty) return true;
      return w.word.toLowerCase().contains(q) ||
          w.translationFa.contains(q) ||
          w.definitionEn.toLowerCase().contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      physics: const BouncingScrollPhysics(),
      children: [
        GuideTarget(
          GuideId.lexicon,
          2,
          child: LexiconProgressHeader(
            totalWords: allWords.length,
            masteredCount: masteredCount,
            learningCount: learningCount,
            dueCount: srs.dueCount,
            onReviewDue: () => showSrsModePicker(context),
          ),
        ),
        const SizedBox(height: 12),
        PreviousLevelsBanner(
          userLevel: settings.userCefrLevel,
          allWords: allWords,
          cards: srs.cards,
          onFilterLevel: (lv) => setState(() => _level = lv),
        ),
        Row(
          children: [
            Expanded(
              child: GuideTarget(
                GuideId.lexicon,
                0,
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: context.l10n.searchWords(allWords.length),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: palette.accent,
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
                    fillColor: palette.bgSurface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: palette.borderSubtle),
                    ),
                  ),
                ),
              ),
            ),
            const GuideButton(GuideId.lexicon),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              if (_selectedCategory != null) ...[
                ActionChip(
                  avatar: const Icon(Icons.arrow_back_rounded, size: 16),
                  label: Text(_selectedCategory!),
                  onPressed: () => setState(() => _selectedCategory = null),
                ),
                const SizedBox(width: 8),
              ],
              for (final lv in ['All', 'A1', 'A2', 'B1', 'B2', 'C1', 'C2']) ...[
                ChoiceChip(
                  label: Text(lv),
                  selected: _level == lv,
                  onSelected: (_) => setState(() => _level = lv),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _StatusChip(
                label: 'All',
                selected: _statusFilter == _WordStatusFilter.all,
                onTap: () => setState(() => _statusFilter = _WordStatusFilter.all),
              ),
              const SizedBox(width: 6),
              _StatusChip(
                label: 'To Learn',
                selected: _statusFilter == _WordStatusFilter.toLearn,
                onTap: () => setState(() => _statusFilter = _WordStatusFilter.toLearn),
              ),
              const SizedBox(width: 6),
              _StatusChip(
                label: 'Learning',
                selected: _statusFilter == _WordStatusFilter.learning,
                onTap: () => setState(() => _statusFilter = _WordStatusFilter.learning),
              ),
              const SizedBox(width: 6),
              _StatusChip(
                label: 'Mastered',
                selected: _statusFilter == _WordStatusFilter.mastered,
                onTap: () => setState(() => _statusFilter = _WordStatusFilter.mastered),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!showWordList) ...[
          Text(
            'Word Categories',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          LexiconCategoryGrid(
            categories: categoryStats,
            onSelectCategory: (cat) => setState(() => _selectedCategory = cat),
          ),
        ] else ...[
          Text(
            '${filtered.length} words',
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          for (final w in filtered.take(150))
            GuideTarget.when(
              w == filtered.first,
              GuideId.lexicon,
              1,
              child: LexiconWordCard(
                word: w,
                card: srs.cards[w.id],
                persianEnabled: persianEnabled,
              ),
            ),
        ],
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
