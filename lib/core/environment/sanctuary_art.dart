import 'package:lexicon_realms/app/theme/world_mode.dart';

import '../constants/game_svg_assets.dart';
import 'environment_art.dart';
import 'sanctuary_profiles.dart';
import 'scenery.dart';

/// Storage values are separate from enum names. Every selection has two
/// original compositions with matching motion profiles.
enum SanctuaryArt {
  terrace('terrace', WorldMode.adult),
  saffron('saffron', WorldMode.adult),
  skydock('skydock', WorldMode.adult),
  buttonberry('buttonberry', WorldMode.children),
  firefly('firefly', WorldMode.children),
  snowbell('snowbell', WorldMode.children);

  const SanctuaryArt(this.id, this.world);

  final String id;
  final WorldMode world;
  static const followJourney = 'journey';

  static SanctuaryArt initial(WorldMode world) =>
      world.isChildren ? buttonberry : terrace;
  static Iterable<SanctuaryArt> forWorld(WorldMode world) =>
      values.where((s) => s.world == world);

  EnvironmentArt art(bool wide) {
    final key =
        '${GameArt.forMode(world).name}/realms/$id${wide ? '_wide' : ''}';
    return environments[key]!;
  }

  Scenery profile(bool wide) => sanctuaryProfiles[art(wide).key]!;
}
