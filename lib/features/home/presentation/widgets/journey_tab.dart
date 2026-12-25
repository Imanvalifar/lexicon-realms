import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_showcase_card.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';

import 'journey/continue_adventure_card.dart';
import 'journey/daily_quests_card.dart';
import 'journey/hero_rank_card.dart';
import 'journey/quick_practice_row.dart';
import 'journey/smart_review_card.dart';
import 'journey/word_of_day_card.dart';

class JourneyTab extends StatelessWidget {
  const JourneyTab({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProgressionBloc>().state.profile;
    final srs = context.watch<SrsCubit>().state;
    final bundle = context.watch<CurriculumCubit>().state.bundle;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          final companionCard = CompanionShowcaseCard(profile: profile);
          final heroCard = HeroRankCard(profile: profile);
          final continueCard = ContinueAdventureCard(
            stages: bundle?.stages ?? const [],
            realms: bundle?.realms ?? const [],
            profile: profile,
          );
          final wordOfDay = WordOfDayCard(
            words: bundle?.words ?? const [],
            profile: profile,
          );
          final reviewCard = SmartReviewCard(
            dueCount: srs.dueCount,
            mastered: srs.masteredCount,
            totalTracked: srs.cards.length,
          );
          final questsCard = DailyQuestsCard(profile: profile);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            physics: const BouncingScrollPhysics(),
            children: [
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          companionCard,
                          const SizedBox(height: 16),
                          continueCard,
                          const SizedBox(height: 16),
                          const QuickPracticeRow(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      flex: 4,
                      child: Column(
                        children: [
                          heroCard,
                          const SizedBox(height: 16),
                          wordOfDay,
                          const SizedBox(height: 16),
                          reviewCard,
                          const SizedBox(height: 16),
                          questsCard,
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                companionCard,
                const SizedBox(height: 16),
                continueCard,
                const SizedBox(height: 16),
                wordOfDay,
                const SizedBox(height: 16),
                heroCard,
                const SizedBox(height: 16),
                reviewCard,
                const SizedBox(height: 16),
                questsCard,
                const SizedBox(height: 16),
                const QuickPracticeRow(),
              ],
            ],
          );
        },
      ),
    );
  }
}
