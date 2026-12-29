import 'package:lexicon_realms/app/theme/world_mode.dart';

enum SanctuaryBackdrop {
  terrace('terrace', WorldMode.adult, 0),
  saffron('saffron', WorldMode.adult, 0),
  skydock('skydock', WorldMode.adult, premiumCostCoins),
  buttonberry('buttonberry', WorldMode.children, 0),
  firefly('firefly', WorldMode.children, 0),
  snowbell('snowbell', WorldMode.children, premiumCostCoins);

  const SanctuaryBackdrop(this.id, this.world, this.costCoins);

  static const premiumCostCoins = 250;
  static const followJourney = 'journey';

  final String id;
  final WorldMode world;
  final int costCoins;

  String get ownershipKey => 'backdrop:$id';

  static SanctuaryBackdrop initial(WorldMode world) =>
      world.isChildren ? buttonberry : terrace;
}
