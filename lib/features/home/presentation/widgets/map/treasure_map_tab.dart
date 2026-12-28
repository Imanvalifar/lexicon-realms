import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/environment/environment_art.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/treasure_map.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/profile/presentation/widgets/profile_sheet.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/settings/presentation/widgets/settings_drawer.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'map_cartouche.dart';
import 'map_scenery.dart';
import 'map_stage_state.dart';
import 'map_theme.dart';
import 'stage_preview_sheet.dart';
import 'treasure_atlas_sheet.dart';
import 'treasure_map_canvas.dart';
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
                    _MapHud.height(viewport.width - padding.horizontal) +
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
                _MapHud(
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
                    child: _BackToCurrentChip(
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
                  child: _NewMapBanner(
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

class _MapHud extends StatelessWidget {
  static const _singleRowWidth = 500.0;
  static const _gutter = 12.0;
  static double height(double width) =>
      width - 2 * _gutter >= _singleRowWidth ? 68 : 120;

  const _MapHud({
    required this.onAtlas,
    required this.totalStars,
    required this.title,
  });

  final VoidCallback onAtlas;
  final int totalStars;
  final Widget title;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gold = Color(0xFFFFDB88);
    final skin = BoxDecoration(
      borderRadius: BorderRadius.circular(26),
      color: context.worldPalette.mode.isChildren
          ? const Color(0xFA134957)
          : const Color(0xFA162640),
      border: Border.all(color: gold, width: 1.3),
      boxShadow: const [
        BoxShadow(color: Colors.black45, blurRadius: 5, offset: Offset(0, 3)),
      ],
    );
    final atlas = DecoratedBox(
      decoration: skin,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onAtlas,
          borderRadius: BorderRadius.circular(26),
          child: SizedBox(
            height: 44,
            width: 96,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.explore_rounded, size: 22, color: gold),
                    const SizedBox(width: 6),
                    Text(
                      l10n.atlasShort,
                      style: const TextStyle(
                        fontFamily: 'Fredoka', fontSize: 16,
                        fontWeight: FontWeight.w700, color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: DecoratedBox(
            decoration: skin,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, size: 22, color: gold),
                    const SizedBox(width: 3),
                    Text(
                      '$totalStars',
                      style: const TextStyle(
                        fontFamily: 'Fredoka', fontSize: 16,
                        fontWeight: FontWeight.w700, color: gold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        DecoratedBox(
          decoration: skin,
          child: Material(
            color: Colors.transparent,
            child: IconButton(
              tooltip: l10n.settings,
              onPressed: () => openAppSettingsDrawer(context),
              icon: const Icon(Icons.settings_rounded, size: 22, color: Colors.white),
            ),
          ),
        ),
        const SizedBox(width: 6),
        const ProfileAvatarButton(size: 36),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 6, _gutter, 2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= _singleRowWidth;
          final controls = Row(
            children: [
              Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: atlas)),
              if (wide) Flexible(flex: 2, child: Center(child: title)),
              Expanded(child: Align(alignment: AlignmentDirectional.centerEnd, child: actions)),
            ],
          );
          if (wide) return controls;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [controls, const SizedBox(height: 4), title],
          );
        },
      ),
    );
  }
}

class _BackToCurrentChip extends StatelessWidget {
  const _BackToCurrentChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: palette.bgSurface.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.borderBright),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.my_location_rounded, size: 14, color: palette.accent),
              const SizedBox(width: 5),
              Text(
                context.l10n.returnToCurrentMap,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NewMapBanner extends StatelessWidget {
  const _NewMapBanner({required this.map, required this.onDismiss});

  final TreasureMap map;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = TreasureMapThemes.resolve(map.theme);
    final onAccent = theme.accent.computeLuminance() > 0.55
        ? theme.ink
        : theme.paperTop;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 480),
      curve: Curves.easeOutBack,
      builder: (context, v, child) {
        return Opacity(
          opacity: v.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, (1 - v) * -18),
            child: child,
          ),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onDismiss,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [theme.accent, theme.accentDark],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: theme.paperTop.withValues(alpha: 0.75),
                width: 1.6,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.paperTop.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: RealmScene(
                      location: map.id,
                      thumbnail: true,
                      shade: Colors.transparent,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.categoryMastered.toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 9.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                          color: onAccent.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${l10n.newMapUnlocked} '
                        '${l10n.mapName(map.id, fallback: map.name)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: onAccent,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: onAccent.withValues(alpha: 0.85),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
