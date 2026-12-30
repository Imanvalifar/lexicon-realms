import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/environment/environment_art.dart';
import 'package:lexicon_realms/core/environment/sanctuary_art.dart';
import 'package:lexicon_realms/core/environment/scenery.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';

/// Measured in the uncropped painting. [x] bisects the usable path, not the
/// landmark. Feet can move between the back of the floor and the near mark.
/// [scale] follows the perspective of the floor. [cast] points away from light.
class Courtyard {
  const Courtyard(this.x, this.far, this.near, this.scale, this.cast);
  final double x, far, near, scale, cast;
}

class HomePainting {
  const HomePainting(this.art, this.profile, this.ground, this.seed);
  final EnvironmentArt art;
  final Scenery profile;
  final Courtyard ground;
  final int seed;

  factory HomePainting.resolve({
    required WorldMode world,
    required bool wide,
    String? backdrop,
    String? mapId,
  }) {
    final follow = backdrop == SanctuaryArt.followJourney;
    if (follow || RealmArt.islands.containsKey(backdrop)) {
      final id = RealmArt.resolve(
        follow ? mapId : backdrop,
        children: world.isChildren,
      );
      final key = "${world.isChildren ? 'kid' : 'adult'}/realms/$id";
      return HomePainting(
        environments[key]!,
        realmProfiles[id]!,
        courtyards[id]!,
        id.codeUnits.fold<int>(0, (a, b) => a + b),
      );
    }
    final scene =
        SanctuaryArt.forWorld(world)
            .where((e) => e.id == backdrop)
            .firstOrNull ??
        SanctuaryArt.initial(world);
    return HomePainting(
      scene.art(wide),
      scene.profile(wide),
      courtyards[wide ? '${scene.id}_wide' : scene.id]!,
      scene.id.length,
    );
  }
}

// The wide and portrait versions have different horizons and vanishing points.
const courtyards = <String, Courtyard>{
  'terrace': Courtyard(.46, .72, .82, 1.03, -.6),
  'terrace_wide': Courtyard(.43, .735, .84, 1.03, -.7),
  'saffron': Courtyard(.49, .65, .805, 1, -.4),
  'saffron_wide': Courtyard(.42, .702, .835, .98, -.3),
  'skydock': Courtyard(.565, .68, .826, 1.04, .8),
  'skydock_wide': Courtyard(.425, .66, .855, 1.03, .85),
  'buttonberry': Courtyard(.465, .63, .785, 1.03, .55),
  'buttonberry_wide': Courtyard(.45, .66, .81, 1.02, .62),
  'firefly': Courtyard(.485, .643, .788, .96, -.18),
  'firefly_wide': Courtyard(.425, .668, .81, .97, .42),
  'snowbell': Courtyard(.455, .65, .806, .96, -.42),
  'snowbell_wide': Courtyard(.485, .674, .83, .99, .57),

  // Citadel routes. Keep the sunlit walk to the right of the physic
  // fountain, the gap between the lions and the stone lip above the sea.
  'academy': Courtyard(.423, .835, .916, .91, .46),
  'amberhall': Courtyard(.454, .75, .893, .96, -.38),
  'mangrove': Courtyard(.529, .766, .898, .99, -.26),
  'archive': Courtyard(.462, .832, .904, .91, .37),
  'banquet': Courtyard(.553, .818, .91, .94, .55),
  'clockport': Courtyard(.457, .785, .89, .96, -.24),
  'dockworks': Courtyard(.453, .747, .865, 1, .48),
  'dunes': Courtyard(.543, .846, .923, .9, .41),
  'echoes': Courtyard(.391, .798, .90, .935, -.5),
  'exchange': Courtyard(.49, .73, .865, .96, .36),
  'footlights': Courtyard(.492, .76, .873, .99, -.42),
  'forge': Courtyard(.45, .833, .915, .91, .55),
  'frost': Courtyard(.449, .855, .926, .91, -.4),
  'greenheart': Courtyard(.55, .765, .866, 1.015, .56),
  'grove': Courtyard(.49, .887, .947, .86, .68),
  'harbor': Courtyard(.464, .896, .954, .855, .44),
  'honor': Courtyard(.501, .766, .886, .97, -.35),
  'labyrinth': Courtyard(.566, .792, .88, .935, -.61),
  'lanternhouse': Courtyard(.559, .76, .884, 1.015, .52),
  'observatory': Courtyard(.436, .752, .86, .95, -.22),
  'physic': Courtyard(.705, .756, .867, .96, .64),
  'prismatic': Courtyard(.497, .77, .89, .945, .18),
  'silkshore': Courtyard(.512, .752, .873, .98, .32),
  'stormglass': Courtyard(.543, .79, .898, .96, .53),
  'teahouse': Courtyard(.537, .785, .912, .965, -.52),
  'skylark': Courtyard(.521, .759, .899, .965, .46),
  'trial': Courtyard(.557, .811, .909, .89, -.62),
  'village': Courtyard(.44, .834, .922, .92, .38),

  // Storybook routes, including the paths between the puddles and the
  // margins of the rugs. Shadow direction is independent of text direction.
  'airmail': Courtyard(.448, .751, .886, .96, .52),
  'beach': Courtyard(.528, .728, .844, .995, .44),
  'caramel': Courtyard(.46, .8, .896, .95, -.32),
  'cosyvillage': Courtyard(.475, .81, .894, .965, .23),
  'dreamstack': Courtyard(.58, .784, .884, .93, .13),
  'drizzle': Courtyard(.431, .754, .876, .955, -.27),
  'meadow': Courtyard(.557, .686, .838, .97, .59),
  'mint': Courtyard(.455, .749, .856, .965, -.45),
  'moonbear': Courtyard(.531, .766, .88, .955, -.53),
  'patchwork': Courtyard(.436, .726, .855, .955, -.47),
  'peaklet': Courtyard(.54, .753, .87, .925, .54),
  'penny': Courtyard(.432, .75, .868, 1.01, -.42),
  'nestling': Courtyard(.557, .713, .852, .98, .35),
  'picniccup': Courtyard(.495, .692, .827, .96, -.37),
  'marsh': Courtyard(.465, .718, .865, .99, -.41),
  'whorl': Courtyard(.524, .698, .839, .975, .45),
  'puppetshow': Courtyard(.57, .741, .855, .99, .48),
  'puzzles': Courtyard(.439, .758, .862, .95, .51),
  'rainreef': Courtyard(.497, .772, .883, .938, .15),
  'rainwood': Courtyard(.529, .79, .892, .975, -.28),
  'regalia': Courtyard(.50, .80, .904, .936, .14),
  'seasong': Courtyard(.574, .752, .878, .981, .51),
  'shortcake': Courtyard(.519, .808, .9, .934, .39),
  'snow': Courtyard(.482, .679, .796, .945, -.32),
  'storybook': Courtyard(.569, .694, .818, .967, .41),
  'teacottage': Courtyard(.514, .687, .853, 1.016, -.54),
  'toydocks': Courtyard(.513, .745, .875, .95, -.32),
  'warmwing': Courtyard(.616, .796, .899, .94, .41),
};
