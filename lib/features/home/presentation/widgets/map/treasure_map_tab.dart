import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/environment/environment_art.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/treasure_map.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'back_to_current_map_chip.dart';
import 'map_cartouche.dart';
import 'map_scenery.dart';
import 'map_stage_state.dart';
import 'map_theme.dart';
import 'new_map_banner.dart';
import 'stage_preview_sheet.dart';
import 'treasure_atlas_sheet.dart';
import 'treasure_map_canvas.dart';
import 'treasure_map_hud.dart';
import 'treasure_map_layout.dart';

/// Full-bleed category treasure map.
///
/// One map is shown at a time: the active category island. Every place on the
/// map names the exact mini-game played there. Completing all places masters
/// the category and automatically flips the chart to the next category map.
class TreasureMapTab extends StatefulWidget {
  const TreasureMapTab({
    super.key,
    this.themeNotifier,
    this.isActive = true,
    this.initialViewMapId,
  });

  /// Notifies the shell so the glass bottom bar can match the displayed map.
  final ValueNotifier<TreasureMapTheme?>? themeNotifier;

  /// True when this tab is currently visible in the bottom shell. A finished
  /// game's hero run waits until the player returns to the map to play.
  final bool isActive;

  /// Optional map to show initially (used by tests / screenshot previews).
  final String? initialViewMapId;

  @override
  State<TreasureMapTab> createState() => _TreasureMapTabState();
}

class _TreasureMapTabState extends State<TreasureMapTab> {
  static const _policy = StageUnlockPolicy();

  /// Manual atlas selection; null means "follow the active category map".
  String? _viewMapId;
  int _selection = 0;
  String? _lastActiveMapId;
  TreasureMap? _newlyUnlocked;
  Timer? _bannerTimer;
  bool _initialized = false;

  // Hero run-along-road state.
  String? _trackedViewMapId;
  int _heroIndex = 0;
  int? _pendingRunFrom;
  int? _pendingRunTo;
  HeroRun? _activeRun;
  int _runCounter = 0;
  bool _pendingInitialScroll = false;
  final ScrollController _scrollController = ScrollController();
  Size _mapSize = Size.zero;
  Size _viewportSize = Size.zero;
  double _hudBottom = 0;

  double _offsetForLesson(int index) {
    if (_mapSize == Size.zero ||
        _viewportSize == Size.zero ||
        viewCountForScroll <= 0) {
      return 0;
    }
    final grounds = TreasureMapLayout.stageGroundsPx(
      _mapSize,
      mirrored: mirroredForScroll,
      count: viewCountForScroll,
    );
    final clampedIdx = index.clamp(0, grounds.length - 1);
    final maxOffset = (_mapSize.height - _viewportSize.height).clamp(
      0.0,
      double.infinity,
    );
    final anchor = _viewportSize.height < 500 ? 0.55 : 0.62;
    final padding = MediaQuery.paddingOf(context);
    // Keep space for the standing hero and the label below its feet.
    final low = _hudBottom + 94;
    final high = _viewportSize.height - padding.bottom - 74;
    final ground = high >= low
        ? (_viewportSize.height * anchor).clamp(low, high)
        : (low + high) / 2;
    final target = grounds[clampedIdx].dy - ground;
    return target.clamp(0.0, maxOffset);
  }

  int viewCountForScroll = 0;
  bool mirroredForScroll = false;

  void _jumpToCurrentLesson() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.jumpTo(_offsetForLesson(_heroIndex));
      }
    });
  }

  void _animateToLesson({bool following = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        if (MediaQuery.disableAnimationsOf(context)) {
          _scrollController.jumpTo(_offsetForLesson(_heroIndex));
          return;
        }
        _scrollController.animateTo(
          _offsetForLesson(_heroIndex),
          duration: following
              ? const Duration(milliseconds: 2300)
              : const Duration(milliseconds: 450),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _viewMapId = widget.initialViewMapId;
  }

  void _scheduleRunWhenVisible(int from, int to) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.isActive) {
        setState(() {
          _activeRun = HeroRun(id: ++_runCounter, fromIndex: from, toIndex: to);
          _pendingRunFrom = null;
          _pendingRunTo = null;
        });
        _animateToLesson();
      } else {
        _pendingRunFrom = from;
        _pendingRunTo = to;
      }
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _syncActiveMap(TreasureMap? active) {
    if (active == null) return;
    if (!_initialized) {
      _initialized = true;
      _lastActiveMapId = active.id;
      return;
    }
    if (_lastActiveMapId == active.id) return;
    _lastActiveMapId = active.id;
    _selection++;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _viewMapId = null;
        _newlyUnlocked = active;
      });
      _bannerTimer?.cancel();
      _bannerTimer = Timer(const Duration(milliseconds: 4600), () {
        if (mounted) setState(() => _newlyUnlocked = null);
      });
    });
  }

  void _dismissBanner() {
    _bannerTimer?.cancel();
    if (_newlyUnlocked != null) setState(() => _newlyUnlocked = null);
  }

  // Keep the current island in place until the requested three panels are
  // ready. The image provider deduplicates common banks and pending loads.
  Future<void> _showIsland(TreasureMap target, {required bool current}) async {
    final selection = ++_selection;
    final art = GameArt.of(context);
    final style = TreasureMapThemes.resolve(target.theme).style;
    final wide = _mapSize.width > _mapSize.height * PanelSpace.width / (3 * PanelSpace.step);
    await Future.wait([
      if (wide)
        for (final path in style.landmarks.map((id) => MapAssets.panel(id, art).clearing).toSet())
          precacheImage(AvifAsset(path), context),
      for (final id in style.landmarks)
        precacheImage(AvifAsset(MapAssets.terrain(id, art)), context),
    ]);
    if (!mounted || selection != _selection || art != GameArt.of(context)) return;
    setState(() {
      _viewMapId = current ? null : target.id;
      _newlyUnlocked = null;
    });
  }

  Future<void> _openAtlas(
    List<TreasureMap> maps,
    List<Stage> stages,
    PlayerProfile profile,
    TreasureMap? active,
  ) async {
    final selected = await showTreasureAtlasSheet(
      context,
      maps: maps,
      stages: stages,
      profile: profile,
      activeMapId: active?.id,
    );
    if (!mounted || selected == null) return;
    await _showIsland(maps.firstWhere((m) => m.id == selected),
        current: selected == active?.id);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final curriculum = context.watch<CurriculumCubit>().state;
    final bundle = curriculum.bundle;
    final profile = context.watch<ProgressionBloc>().state.profile;

    if (bundle == null) {
      return Center(
        child: curriculum.errorMessage != null
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  curriculum.errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.danger),
                ),
              )
            : const CircularProgressIndicator(),
      );
    }

    final maps = bundle.maps;
    final stages = bundle.stages;
    if (maps.isEmpty) {
      return Center(
        child: Text(
          context.l10n.errorFailedCurriculum,
          style: TextStyle(color: palette.textPrimary),
        ),
      );
    }

    final active = _policy.activeMap(maps, stages, profile);
    _syncActiveMap(active);

    final ordered = _policy.orderedMaps(maps);
    final desiredId = _viewMapId ?? active?.id ?? ordered.first.id;
    final viewMap = maps.where((m) => m.id == desiredId).isNotEmpty
        ? maps.firstWhere((m) => m.id == desiredId)
        : ordered.first;
    final theme = TreasureMapThemes.resolve(viewMap.theme);
    final notifier = widget.themeNotifier;
    if (notifier != null && notifier.value?.style != theme.style && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) notifier.value = theme;
      });
    }
    final viewStages = _policy.stagesForMap(viewMap, stages);
    final nextStage = _policy.recommendedNextStage(maps, stages, profile);

    // Track where the hero should stand on the displayed map and queue a run
    // along the road whenever a lesson on this map was just completed.
    var localNextIndex = viewStages.indexWhere(
      (s) => !_policy.isStageCompleted(s, profile),
    );
    if (localNextIndex < 0) {
      localNextIndex = viewStages.isEmpty ? 0 : viewStages.length - 1;
    }

    viewCountForScroll = viewStages.length;
    mirroredForScroll = viewMap.order.isEven;
    if (_trackedViewMapId != viewMap.id) {
      _trackedViewMapId = viewMap.id;
      _heroIndex = localNextIndex;
      _pendingRunFrom = null;
      _pendingRunTo = null;
      _activeRun = null;
      _pendingInitialScroll = true;
    } else if (localNextIndex > _heroIndex) {
      final from = _heroIndex;
      _heroIndex = localNextIndex;
      _scheduleRunWhenVisible(from, localNextIndex);
    }

    if (widget.isActive && _pendingRunFrom != null && _pendingRunTo != null) {
      final from = _pendingRunFrom!;
      final to = _pendingRunTo!;
      _pendingRunFrom = null;
      _pendingRunTo = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !widget.isActive) return;
        setState(() {
          _activeRun = HeroRun(id: ++_runCounter, fromIndex: from, toIndex: to);
        });
        _animateToLesson();
      });
    }

    final states = <MapStageState>[
      for (final stage in viewStages)
        MapStageState(
          index: stage.index,
          unlocked: _policy.isStageUnlocked(
            stage,
            viewMap,
            maps,
            stages,
            profile,
          ),
          completed: _policy.isStageCompleted(stage, profile),
          isNext: stage.id == nextStage?.id,
          stars: _policy.starsForStage(stage, profile),
        ),
    ];

    final away = active != null && viewMap.id != active.id;
    final padding = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: theme.seaDeep,
      child: Stack(
        // The scroll surface must fill the shell even when only the compact
        // header participates in the Stack's non-positioned layout.
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final viewport = Size(
                  constraints.maxWidth,
                  constraints.maxHeight,
                );
                final mapHeight = TreasureMapLayout.mapHeightFor(
                  viewport,
                  viewStages.length,
                );
                if (!_pendingInitialScroll && _viewportSize != viewport &&
                    _scrollController.hasClients && _mapSize.height > 520) {
                  // Preserve a manually explored section. When following the
                  // hero, re-anchor it inside the resized safe area instead.
                  final pixels = _scrollController.offset;
                  final following = (pixels - _offsetForLesson(_heroIndex)).abs() < 24;
                  final fraction = (pixels + _viewportSize.height / 2 - 260) /
                      (_mapSize.height - 520);
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted || !_scrollController.hasClients ||
                        _viewportSize != viewport) {
                      return;
                    }
                    final target = following ? _offsetForLesson(_heroIndex) :
                        260 + fraction * (mapHeight - 520) - viewport.height / 2;
                    _scrollController.jumpTo(target.clamp(
                        0.0, _scrollController.position.maxScrollExtent));
                  });
                }
                _hudBottom = padding.top +
                    TreasureMapHud.height(viewport.width - padding.horizontal) +
                    (away ? 42 : 0);
                _viewportSize = viewport;
                _mapSize = Size(viewport.width, mapHeight);
                if (_pendingInitialScroll) {
                  _pendingInitialScroll = false;
                  _jumpToCurrentLesson();
                }
                return SingleChildScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  child: TreasureMapCanvas(
                    key: ValueKey('treasure_map_${viewMap.id}'),
                    size: _mapSize,
                    headerInset: _hudBottom,
                    map: viewMap,
                    theme: theme,
                    stages: viewStages,
                    states: states,
                    mirrored: viewMap.order.isEven,
                    profile: profile,
                    heroIndex: _heroIndex,
                    heroRun: _activeRun,
                    onStageTap: (stage) => showStagePreviewSheet(
                      context,
                      stage,
                      map: viewMap,
                      theme: theme,
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TreasureMapHud(
                  onAtlas: () => _openAtlas(maps, stages, profile, active),
                  totalStars: profile.totalStars,
                  title: MapCartouche(
                    map: viewMap,
                    theme: theme,
                    totalMaps: ordered.length,
                    completed: states.where((state) => state.completed).length,
                    total: states.length,
                    onLocate: () => _animateToLesson(following: false),
                  ),
                ),
                if (away)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: BackToCurrentMapChip(
                      onTap: () => unawaited(_showIsland(active, current: true)),
                    ),
                  ),
              ],
            ),
          ),
          if (_newlyUnlocked != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 62, 14, 0),
                  child: NewMapBanner(
                    map: _newlyUnlocked!,
                    onDismiss: _dismissBanner,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
