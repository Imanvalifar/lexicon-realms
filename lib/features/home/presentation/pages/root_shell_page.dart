import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/ambient_background.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/lexicon_book_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/library_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_theme.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/treasure_map_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/themed_bottom_nav_bar.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/trophies_tab.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/mini_player.dart';
import 'package:lexicon_realms/features/profile/presentation/widgets/profile_sheet.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_state.dart';
import 'package:lexicon_realms/features/settings/presentation/widgets/settings_drawer.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class RootShellPage extends StatefulWidget {
  const RootShellPage({super.key});

  @override
  State<RootShellPage> createState() => _RootShellPageState();
}

class _RootShellPageState extends State<RootShellPage> {
  int _index = 0;
  late final ValueNotifier<TreasureMapTheme?> _mapThemeNotifier =
      ValueNotifier<TreasureMapTheme?>(null);

  @override
  void dispose() {
    _mapThemeNotifier.dispose();
    super.dispose();
  }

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

    return BlocListener<ProgressionBloc, ProgressionState>(
      listenWhen: (previous, next) => next.saveFailures > previous.saveFailures,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.isPersian
                  ? 'تغییرات ذخیره نشد. فضای دستگاه را بررسی کن.'
                  : 'Unable to save changes. Check the available device storage.',
            ),
          ),
        );
      },
      child: AmbientBackground(
        enabled: _index > 1,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          endDrawer: const SettingsDrawer(),
          endDrawerEnableOpenDragGesture: false,
          appBar: (_index == 0 || _index == 1 || _index == 2)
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
                            SvgAsset(
                              GameArt.of(context).icon(GameIcon.coin),
                              width: 20,
                              height: 20,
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
                    Builder(
                      builder: (buttonContext) => IconButton(
                        tooltip: context.l10n.settings,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        onPressed: () => openAppSettingsDrawer(buttonContext),
                        icon: Icon(
                          Icons.settings_rounded,
                          color: palette.textSecondary,
                          size: 24,
                        ),
                      ),
                    ),
                    const ProfileAvatarButton(size: 36),
                    const SizedBox(width: 8),
                  ],
                ),
          extendBody: _index == 0 || _index == 1,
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
                  children:
                      <Widget>[
                            const JourneyTab(),
                            TreasureMapTab(
                              themeNotifier: _mapThemeNotifier,
                              isActive: _index == 1,
                            ),
                            LibraryTab(active: _index == 2),
                            const LexiconBookTab(),
                            const TrophiesTab(),
                          ].indexed
                          .map(
                            (entry) => TickerMode(
                              enabled: entry.$1 == _index,
                              child: entry.$2,
                            ),
                          )
                          .toList(growable: false),
                ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LibraryMiniPlayer(safeArea: false),
              ThemedBottomNavBar(
                selectedIndex: _index,
                onDestinationSelected: (i) => setState(() => _index = i),
                dueCount: dueCount,
                mapThemeNotifier: _mapThemeNotifier,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
