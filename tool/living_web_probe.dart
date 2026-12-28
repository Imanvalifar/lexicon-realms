// Standalone release harness for tool/profile_living_web.py. This entry point
// is never imported into the game.
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:http/http.dart' as http;
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/environment/scenery.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_scenery.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_theme.dart';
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
  final box = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await box.toImage(pixelRatio: .65);
  try {
    final bytes = (await image.toByteData())!;
    return bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
  } finally {
    image.dispose();
  }
}

Future<void> verify(String name) async {
  final a = await capture();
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
  await report('$label, 90 delivered frames, $rate fps, median $median ms, p95 $p95 ms');
}

Future<void> warm(String path) async {
  Object? failure;
  await precacheImage(AvifAsset(path), boundary.currentContext!,
      onError: (error, stack) { failure = error; });
  if (failure != null) throw StateError('Decode failed for $path ($failure)');
}

Future<void> exercise() async {
  const portrait = Size(360, 640);
  const landscape = Size(844, 390);
  final cache = PaintingBinding.instance.imageCache;
  await report('Chrome release, production scenery widgets, software WebGL');
  for (final id in realmProfiles.keys) {
    final kids = const {'meadow', 'beach', 'storybook', 'snow'}.contains(id);
    final scene = RealmScene(fallback: id, children: kids);
    await warm(RealmArt.path(null, fallback: id, children: kids));
    await show(scene, portrait);
    await verify('$id portrait');
    await show(scene, landscape);
    await verify('$id landscape');
    if (id == 'grove' || id == 'snow') await sample('$id landscape');
  }
  await report('12 landscapes in both orientations passed pixel checks');
  for (final art in GameArt.values) {
    final visited = <String>{};
    final kids = art == GameArt.kid;
    final palette = kids ? WorldPalette.childrenLight : WorldPalette.adultDark;
    final theme = ThemeData(extensions: [palette]);
    final controller = ScrollController();
    const tile = Size(360, 2068);
    for (final map in TreasureMapThemes.byKey.values) {
      final panels = map.style.landmarks;
      if (panels.every(visited.contains)) continue;
      for (final id in panels) {
        await warm(MapAssets.terrain(id, art));
      }
      await show(Theme(
        data: theme,
        child: SingleChildScrollView(
          controller: controller,
          child: SizedBox.fromSize(
            size: tile,
            child: IllustratedTerrain(theme: map, size: tile),
          ),
        ),
      ), portrait);
      for (var i = 0; i < panels.length; i++) {
        if (!visited.add(panels[i])) continue;
        controller.jumpTo(i * tile.height / 3);
        await frames(3);
        await verify('${art.name}/${panels[i]}');
        if (visited.length == 1) await sample('${art.name} scrolling map at rest');
      }
    }
    await show(const SizedBox.shrink(), portrait);
    controller.dispose();
    if (visited.length != 24) throw StateError('Missing panels for $art');
    await report('${art.name} 24 scrolled panels passed pixel checks');
  }
  for (final id in ['academy', 'grove']) {
    await warm(RealmArt.path(null, fallback: id));
  }
  await frames(3);
  final before = cache.currentSizeBytes;
  for (var i = 0; i < 30; i++) {
    await show(RealmScene(fallback: i.isEven ? 'academy' : 'grove'), portrait);
  }
  await show(const SizedBox.shrink(), portrait);
  await frames(3);
  final after = cache.currentSizeBytes;
  if (after > before || cache.pendingImageCount != 0 || cache.liveImageCount != 0) {
    throw StateError('Image references remained after teardown, live '
        '${cache.liveImageCount}, pending ${cache.pendingImageCount}, bytes $before -> $after');
  }
  await report('30 further swaps, cached bytes $before -> $after, live 0, pending 0');
  cache.clear();
  if (cache.currentSizeBytes != 0) throw StateError('Cache did not clear');
  await report('PASS 60 illustrations, cleared bytes ${cache.currentSizeBytes}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (error) {
    unawaited(report('FAIL Flutter ${error.exceptionAsString()}'));
  };
  runApp(Directionality(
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
  ));
  try {
    await frames(2);
    await exercise();
  } catch (error, stack) {
    await report('FAIL $error $stack');
  }
}
