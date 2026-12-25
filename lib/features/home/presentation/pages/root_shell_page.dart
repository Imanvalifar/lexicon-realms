import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/ambient_background.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/lexicon_book_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/library_tab.dart';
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
    final palette = context.worldPalette;
    final curriculumStatus = context.select(
      (CurriculumCubit c) => c.state.status,
    );
    final profileName = context.select(
      (ProgressionBloc b) => b.state.profile.name,
    );
    final profileLevel = context.select(
      (ProgressionBloc b) => b.state.profile.level,
    );
    final profileCoins = context.select(
      (ProgressionBloc b) => b.state.profile.coins,
    );
    final dueCount = context.select((SrsCubit c) => c.state.dueCount);

    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: _index == 0
            ? null
            : AppBar(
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
                        gradient: palette.heroCardGradient,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        palette.mode.isAdult
                            ? Icons.shield_rounded
                            : Icons.pets_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            palette.mode.isAdult
                                ? 'Knight’s Citadel'
                                : 'Animal Kingdom',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontWeight: FontWeight.w700,
                              fontSize: 19,
                              color: palette.textPrimary,
                            ),
                          ),
                          Text(
                            context.l10n.helloHero(profileName, profileLevel),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 12,
                              color: palette.textSecondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                actions: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: palette.gold.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.monetization_on_rounded,
                            color: palette.gold,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$profileCoins',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontWeight: FontWeight.w700,
                              color: palette.gold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.settings,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    onPressed: () => showAppSettingsDialog(context),
                    icon: Icon(
                      Icons.settings_rounded,
                      color: palette.textSecondary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
              ),
        body: curriculumStatus == CurriculumStatus.failure
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      color: palette.danger,
                      size: 56,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      context.l10n.errorFailedCurriculum,
                      style: TextStyle(color: palette.textPrimary),
                    ),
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
                  LibraryTab(),
                  LexiconBookTab(),
                  TrophiesTab(),
                ],
              ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          height: 66,
          elevation: 0,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          backgroundColor: palette.bgSurface.withValues(alpha: 0.97),
          indicatorColor: palette.primary.withValues(alpha: 0.22),
          surfaceTintColor: Colors.transparent,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded, color: palette.primary),
              label: context.l10n.navJourney,
            ),
            NavigationDestination(
              icon: const Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map_rounded, color: palette.primary),
              label: context.l10n.navRealms,
            ),
            NavigationDestination(
              icon: const Icon(Icons.local_library_outlined),
              selectedIcon: Icon(
                Icons.local_library_rounded,
                color: palette.primary,
              ),
              label: 'Library',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: dueCount > 0,
                label: Text('$dueCount'),
                child: const Icon(Icons.menu_book_outlined),
              ),
              selectedIcon: Icon(
                Icons.menu_book_rounded,
                color: palette.primary,
              ),
              label: context.l10n.navLexicon,
            ),
            NavigationDestination(
              icon: const Icon(Icons.emoji_events_outlined),
              selectedIcon: Icon(
                Icons.emoji_events_rounded,
                color: palette.primary,
              ),
              label: context.l10n.navTrophies,
            ),
          ],
        ),
      ),
    );
  }
}
