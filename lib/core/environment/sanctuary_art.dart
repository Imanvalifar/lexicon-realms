import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/home/domain/entities/sanctuary_backdrop.dart';

import '../constants/game_svg_assets.dart';
import 'environment_art.dart';
import 'sanctuary_profiles.dart';
import 'scenery.dart';

/// Storage values are separate from enum names. Every selection has two
/// original compositions with matching motion profiles.
enum SanctuaryArt {
  terrace(SanctuaryBackdrop.terrace),
  saffron(SanctuaryBackdrop.saffron),
  skydock(SanctuaryBackdrop.skydock),
  buttonberry(SanctuaryBackdrop.buttonberry),
  firefly(SanctuaryBackdrop.firefly),
  snowbell(SanctuaryBackdrop.snowbell);

  const SanctuaryArt(this.backdrop);

  final SanctuaryBackdrop backdrop;
  String get id => backdrop.id;
  static const followJourney = SanctuaryBackdrop.followJourney;

  static SanctuaryArt initial(WorldMode world) =>
      values.firstWhere((s) => s.backdrop == SanctuaryBackdrop.initial(world));
  static Iterable<SanctuaryArt> forWorld(WorldMode world) =>
      values.where((s) => s.backdrop.world == world);

  EnvironmentArt art(bool wide) {
    final key =
        '${GameArt.forMode(backdrop.world).name}/realms/$id${wide ? '_wide' : ''}';
    return environments[key]!;
  }

  Scenery profile(bool wide) => sanctuaryProfiles[art(wide).key]!;
}
