// Standalone release harness for tool/profile_living_web.py. This entry point
// is never imported into the game.
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/app_theme.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/environment/environment_art.dart';
import 'package:lexicon_realms/core/environment/living_layer.dart';
import 'package:lexicon_realms/core/environment/sanctuary_art.dart';
import 'package:lexicon_realms/core/environment/scenery.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/core/services/svg_picture_cache.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/painters/hero_character_painter.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/home/presentation/pages/world_selection_page.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/hero_sanctuary_scene.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_scenery.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_theme.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/features/session/presentation/pages/game_session_page.dart';
import 'package:lexicon_realms/features/session/presentation/widgets/session_hud_widgets.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

final boundary = GlobalKey();
final surface = ValueNotifier<Widget>(const SizedBox.shrink());
final scheduler = SchedulerBinding.instance;

Future<void> report(String message) async {
  await http.post(Uri.base.resolve('/probe'), body: message);
}

Future<void> frames(int count) async {
  for (var i = 0; i < count; i++) {
    await scheduler.endOfFrame;
  }
}

Future<void> show(Widget scene, Size size) async {
  surface.value = SizedBox.fromSize(size: size, child: scene);
  await frames(3);
}

Future<Uint8List> capture() async {
  final box =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await box.toImage(pixelRatio: .65);
  try {
    final bytes = (await image.toByteData())!;
    return bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
  } finally {
    image.dispose();
  }
}

// Fail if only the supplementary particles were visible. Wait through
// asynchronous mask decoding and the post-scroll visibility check.
Future<void> verify(String name, EnvironmentArt art) async {
  final watch = Stopwatch()..start();
  var ready = false;
  void visit(Element e) {
    final widget = e.widget;
    if (widget is CustomPaint && widget.painter is LivingPainter) {
      final painter = widget.painter! as LivingPainter;
      if (painter.art?.art == art && painter.art!.hasShader) ready = true;
    }
    e.visitChildElements(visit);
  }

  while (!ready) {
    await frames(1);
    boundary.currentContext!.visitChildElements(visit);
    if (watch.elapsed.inSeconds >= 6) throw StateError('No shader for $name');
  }
  final a = await capture();
  var visible = 0;
  for (var i = 3; i < a.length; i += 4) {
    if (a[i] > 220) visible++;
  }
  if (visible < a.length * .22) throw StateError('Transparent output in $name');
  await frames(6);
  final b = await capture();
  var changed = 0;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) changed++;
  }
  if (changed < 3) throw StateError('No motion in $name');
}

Future<void> sample(String label) async {
  // Readbacks and cold startup are explicitly outside this timing window.
  await frames(15);
  final watch = Stopwatch()..start();
  final deltas = <int>[];
  var previous = 0;
  for (var i = 0; i < 90; i++) {
    await scheduler.endOfFrame;
    final now = watch.elapsedMicroseconds;
    deltas.add(now - previous);
    previous = now;
  }
  watch.stop();
  deltas.sort();
  final rate = (90000000 / previous).toStringAsFixed(1);
  final median = (deltas[44] / 1000).toStringAsFixed(2);
  final p95 = (deltas[85] / 1000).toStringAsFixed(2);
  final late = deltas.where((us) => us > 25000).length;
  var mode = 'atmosphere';
  void visit(Element e) {
    final widget = e.widget;
    if (widget is CustomPaint && widget.painter is LivingPainter) {
      final painter = widget.painter! as LivingPainter;
      if (painter.art != null && painter.clock.seconds > 0) {
        mode = painter.art!.usingMesh ? 'mesh' : 'shader';
      }
    }
    e.visitChildElements(visit);
  }

  boundary.currentContext!.visitChildElements(visit);
  await report(
    '$label ($mode), 90 delivered frames, $rate fps, median $median ms, p95 $p95 ms, $late intervals >25ms',
  );
}

Future<void> warm(String path) async {
  Object? failure;
  await precacheImage(
    AvifAsset(path),
    boundary.currentContext!,
    onError: (error, stack) {
      failure = error;
    },
  );
  if (failure != null) throw StateError('Decode failed for $path ($failure)');
}

Future<void> exercise() async {
  const portrait = Size(360, 640);
  const landscape = Size(844, 390);
  final cache = PaintingBinding.instance.imageCache;
  await report('Chrome release, production scenery widgets, software WebGL');
  final startup = Stopwatch()..start();
  final landscapes = <String>{};
  for (final island in RealmArt.islands.keys) {
    for (final kids in [false, true]) {
      final id = RealmArt.resolve(island, children: kids);
      if (!landscapes.add(id)) throw StateError('Landscape reused: $id');
      final scene = RealmScene(location: island, children: kids);
      await warm(RealmArt.path(island, children: kids));
      await show(scene, portrait);
      if (landscapes.length == 1)
        await report(
          'First landscape after mount, ${startup.elapsedMilliseconds} ms',
        );
      final art = environments['${kids ? 'kid' : 'adult'}/realms/$id']!;
      await verify('$id portrait', art);
      await show(scene, landscape);
      await verify('$id landscape', art);
      if (id == 'grove' || id == 'snow') await sample('$id landscape');
    }
  }
  if (landscapes.length != realmProfiles.length) {
    throw StateError('Incomplete landscape coverage');
  }
  await report(
    '${landscapes.length} landscapes in both orientations passed pixel checks',
  );
  for (final scene in SanctuaryArt.values) {
    final world = scene.backdrop.world;
    final widget = HeroSanctuaryScene(
      backdrop: scene.id,
      worldMode: world,
      isDark: world.isAdult,
      accentColor: const Color(0xff764ce8),
      secondaryColor: const Color(0xff0dc8b4),
    );
    for (final viewport in [portrait, landscape]) {
      final art = scene.art(viewport.width >= viewport.height);
      await warm(art.source);
      await show(widget, viewport);
      await verify(art.key, art);
      if (scene == SanctuaryArt.initial(world) && viewport == landscape)
        await sample('Home ${scene.id} landscape');
    }
  }
  await report('Home artwork passed both compositions');
  for (final art in GameArt.values) {
    final visited = <String>{};
    final kids = art == GameArt.kid;
    final palette = kids ? WorldPalette.childrenLight : WorldPalette.adultDark;
    final theme = ThemeData(extensions: [palette]);
    final controller = ScrollController();
    const tile = Size(360, 2068);
    for (final map in TreasureMapThemes.byKey.values) {
      final panels = map.style.landmarks;
      for (final id in panels) {
        await warm(MapAssets.terrain(id, art));
      }
      await show(
        Theme(
          data: theme,
          child: SingleChildScrollView(
            controller: controller,
            child: SizedBox.fromSize(
              size: tile,
              child: IllustratedTerrain(theme: map, size: tile),
            ),
          ),
        ),
        portrait,
      );
      for (var i = 0; i < panels.length; i++) {
        if (!visited.add(panels[i])) {
          throw StateError('Repeated panel ${panels[i]} for $art');
        }
        controller.jumpTo(i * tile.height / 3);
        await frames(3);
        await verify(
          '${art.name}/${panels[i]}',
          MapAssets.panel(panels[i], art),
        );
        if (visited.length == 1)
          await sample('${art.name} scrolling map at rest');
      }
    }
    const wide = Size(844, 2068);
    final jungle = TreasureMapThemes.resolve('jungle');
    for (final id in jungle.style.landmarks) {
      await warm(MapAssets.terrain(id, art));
      await warm(MapAssets.panel(id, art).clearing);
    }
    await show(
      Theme(
        data: theme,
        child: SingleChildScrollView(
          controller: controller,
          child: SizedBox.fromSize(
            size: wide,
            child: IllustratedTerrain(theme: jungle, size: wide),
          ),
        ),
      ),
      landscape,
    );
    controller.jumpTo(1380);
    await frames(3);
    await verify('${art.name}/wide brook', MapAssets.panel('brook', art));
    await sample('${art.name} landscape map');
    await show(const SizedBox.shrink(), portrait);
    controller.dispose();
    final profiles = art == GameArt.kid ? kidPanels : adultPanels;
    if (!setEquals(visited, profiles.keys.toSet())) {
      throw StateError('Missing panels for $art');
    }
    await report(
      '${art.name} ${visited.length} scrolled panels passed pixel checks',
    );
  }
  for (final id in ['academy', 'grove']) {
    await warm(RealmArt.path(null, fallback: id));
    // Include both resources in the baseline. The tour may have evicted
    // either of these masks during the wide-panel samples.
    final mask = await SceneryCache.texture(
      environments['adult/realms/$id']!.mask,
    );
    mask.dispose();
  }
  await frames(3);
  final before = cache.currentSizeBytes;
  if (before > 21 * 1024 * 1024) {
    throw StateError('Decoded landscape cache exceeded 21 MiB after the tour');
  }
  for (var i = 0; i < 30; i++) {
    await show(RealmScene(fallback: i.isEven ? 'academy' : 'grove'), portrait);
  }
  await show(const SizedBox.shrink(), portrait);
  await frames(3);
  final after = cache.currentSizeBytes;
  if (after > before ||
      cache.pendingImageCount != 0 ||
      cache.liveImageCount != 0) {
    throw StateError(
      'Image references remained after teardown, live '
      '${cache.liveImageCount}, pending ${cache.pendingImageCount}, bytes $before -> $after',
    );
  }
  await report(
    '30 further swaps, cached bytes $before -> $after, live 0, pending 0',
  );
  cache.clear();
  if (cache.currentSizeBytes != 0) throw StateError('Cache did not clear');
  await report(
    '${environments.length} illustrations, cleared bytes ${cache.currentSizeBytes}',
  );
  await profileSessions();
  await verifyRigLayers();
  await report(
    'PASS ${environments.length} illustrations, world selector and all six session boards',
  );
}

// Compare the web acceleration path with the original vector output at 1x.
Future<void> verifyRigLayers() async {
  Future<Uint8List> pixels(ParsedSvg svg, bool cached) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    if (cached) {
      HeroPartCache.drawLayer(canvas, svg, 1);
    } else {
      SvgPictureCache.paintInto(canvas, svg, svg.viewBox);
    }
    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage(360, 460);
      try {
        final bytes = (await image.toByteData())!;
        return bytes.buffer.asUint8List(
          bytes.offsetInBytes,
          bytes.lengthInBytes,
        );
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  }

  for (final id in [
    CompanionCatalog.defaultAdultId,
    CompanionCatalog.defaultChildId,
  ]) {
    final rig = HeroVisualCatalog.resolveLayers(id, const {});
    final layers = await HeroPartCache.preload(rig.allPaths);
    for (final entry in layers.entries) {
      final a = await pixels(entry.value, false);
      final b = await pixels(entry.value, true);
      var difference = 0;
      var coverage = 0;
      for (var i = 0; i < a.length; i++) {
        difference += (a[i] - b[i]).abs();
        coverage += a[i];
      }
      if (coverage == 0 || difference > .025 * coverage) {
        throw StateError(
          'Web rig changed ${entry.key} by $difference of $coverage',
        );
      }
    }
    await report('Matched ${layers.length} original vector layers for $id');
  }
}

// Use production settings, seeded browser database, session state and HUD.
// No taps or purchases. Each run uses a temporary Chrome user data directory.
Future<void> profileSessions() async {
  await initServiceLocator();
  final settings = sl<SettingsCubit>();
  if (settings.state.sfxEnabled) await settings.toggleSfx();
  if (settings.state.musicEnabled) await settings.toggleMusic();
  if (settings.state.ttsEnabled) await settings.toggleTts();
  final progression = sl<ProgressionBloc>()..add(const ProgressionStarted());
  const menu = Size(940, 680);
  Widget page(Widget child, WorldMode world, Size size) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: settings),
      BlocProvider.value(value: progression),
    ],
    child: MaterialApp(
      theme: AppTheme.themeFor(world, isDark: world.isAdult),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, body) => MediaQuery(
        data: MediaQuery.of(context).copyWith(size: size),
        child: body!,
      ),
      home: child,
    ),
  );
  await show(page(const WorldSelectionPage(), WorldMode.adult, menu), menu);
  await sample('World selector with two live heroes');
  await show(const SizedBox.shrink(), menu);

  for (final (mode, world, size) in [
    (GameMode.orchardRush, WorldMode.children, const Size(360, 640)),
    (GameMode.runeBridge, WorldMode.adult, const Size(844, 390)),
    (GameMode.treasureQuest, WorldMode.children, const Size(844, 390)),
    (GameMode.spellForge, WorldMode.adult, const Size(360, 640)),
    (GameMode.bossBattle, WorldMode.children, const Size(844, 390)),
    (GameMode.prismPutt, WorldMode.adult, const Size(360, 640)),
  ]) {
    await settings.selectWorld(world);
    final config = SessionConfig(
      mode: mode,
      title: 'Practice',
      goalCount: 6,
      maxHearts: 4,
      cefrLevels: const ['A1', 'A2'],
      categories: const [],
      rewardXp: 100,
      rewardCoins: 50,
      seed: 14,
    );
    await show(page(GameSessionPage(config: config), world, size), size);
    final wait = Stopwatch()..start();
    var playing = false;
    var moving = false;
    void inspect(Element element) {
      final widget = element.widget;
      if (widget is SessionTopBar)
        playing = widget.state.phase == SessionPhase.playing;
      if (widget is CustomPaint && widget.painter is LivingPainter) {
        moving = (widget.painter as LivingPainter).clock.seconds > 0;
      }
      element.visitChildElements(inspect);
    }

    while (!playing || !moving) {
      if (wait.elapsed.inSeconds > 20) {
        throw StateError(
          'Board $mode did not start, playing $playing, moving $moving',
        );
      }
      await frames(4);
      boundary.currentContext!.visitChildElements(inspect);
    }
    await sample(
      'Session ${mode.name} ${world.name} ${size.width}x${size.height}',
    );
    await show(const SizedBox.shrink(), size);
  }
  await progression.close();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (error) {
    unawaited(report('FAIL Flutter ${error.exceptionAsString()}'));
  };
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: boundary,
          child: ValueListenableBuilder<Widget>(
            valueListenable: surface,
            builder: (_, scene, _) => scene,
          ),
        ),
      ),
    ),
  );
  try {
    await frames(2);
    await exercise();
  } catch (error, stack) {
    await report('FAIL $error $stack');
  }
}
