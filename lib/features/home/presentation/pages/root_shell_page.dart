import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/core/widgets/ambient_background.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/lexicon_book_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/realms_map_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/trophies_tab.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/settings/presentation/widgets/settings_dialog.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

class RootShellPage extends StatefulWidget {
  const RootShellPage({super.key});

  @override
  State<RootShellPage> createState() => _RootShellPageState();
}

class _RootShellPageState extends State<RootShellPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final curriculumStatus = context.watch<CurriculumCubit>().state.status;
    final profile = context.watch<ProgressionBloc>().state.profile;
    final dueCount = context.watch<SrsCubit>().state.dueCount;

    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 68,
          titleSpacing: 12,
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.appTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: 'Fredoka', fontWeight: FontWeight.w700, fontSize: 20, color: Colors.white),
                    ),
                    Text(
                      context.l10n.helloHero(profile.name, profile.level),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: 'Nunito', fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on_rounded, color: AppColors.gold, size: 18),
                    const SizedBox(width: 4),
                    Text('${profile.coins}', style: const TextStyle(fontFamily: 'Fredoka', fontWeight: FontWeight.w700, color: AppColors.gold, fontSize: 16)),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: context.l10n.settings,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              onPressed: () => showAppSettingsDialog(context),
              icon: const Icon(Icons.settings_rounded, color: AppColors.textSecondary, size: 24),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: curriculumStatus == CurriculumStatus.failure
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_rounded, color: AppColors.danger, size: 56),
                    const SizedBox(height: 14),
                    Text(context.l10n.errorFailedCurriculum, style: const TextStyle(color: Colors.white)),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () => context.read<CurriculumCubit>().load(),
                      child: Text(context.l10n.retry),
                    ),
                  ],
                ),
              )
            : IndexedStack(
                index: _index,
                children: const [
                  JourneyTab(),
                  RealmsMapTab(),
                  LexiconBookTab(),
                  TrophiesTab(),
                ],
              ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          backgroundColor: AppColors.bgSurface.withValues(alpha: 0.96),
          indicatorColor: AppColors.primary.withValues(alpha: 0.28),
          surfaceTintColor: Colors.transparent,
          destinations: [
            NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded, color: AppColors.accent), label: context.l10n.navJourney),
            NavigationDestination(icon: const Icon(Icons.map_outlined), selectedIcon: const Icon(Icons.map_rounded, color: AppColors.accent), label: context.l10n.navRealms),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: dueCount > 0,
                label: Text('$dueCount'),
                child: const Icon(Icons.menu_book_outlined),
              ),
              selectedIcon: const Icon(Icons.menu_book_rounded, color: AppColors.accent),
              label: context.l10n.navLexicon,
            ),
            NavigationDestination(icon: const Icon(Icons.emoji_events_outlined), selectedIcon: const Icon(Icons.emoji_events_rounded, color: AppColors.accent), label: context.l10n.navTrophies),
          ],
        ),
      ),
    );
  }
}
