import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';

/// Stable wire IDs, independent of enum names, display language or tab order.
/// Increment a version only when a learner should take that lesson again.
enum GuideId {
  journey('journey', version: 1),
  profile('profile'),
  scenery('scenery'),
  map('map'),
  atlas('atlas'),
  stage('stage'),
  armory('armory'),
  gear('gear'),
  fitting('fitting'),
  lexicon('lexicon'),
  review('review'),
  trophies('trophies'),
  result('result'),
  library('library'),
  downloads('downloads'),
  details('details'),
  reader('reader'),
  bookmarks('bookmarks'),
  word('word'),
  player('player'),
  mini('mini'),
  voices('voices'),
  settings('settings'),
  placement('placement'),
  account('account'),
  store('store'),
  orchard('play.orchard', mode: GameMode.orchardRush),
  forge('play.forge', mode: GameMode.spellForge),
  bridge('play.bridge', mode: GameMode.runeBridge),
  boss('play.boss', mode: GameMode.bossBattle),
  prism('play.prism', mode: GameMode.prismPutt),
  treasure('play.treasure', mode: GameMode.treasureQuest);

  const GuideId(this.key, {this.version = 1, this.mode});
  final String key;
  final int version;
  final GameMode? mode;
  static GuideId game(GameMode mode) =>
      values.singleWhere((g) => g.mode == mode);
}

enum GuideStatus {
  notStarted('notStarted'),
  inProgress('inProgress'),
  completed('completed'),
  skipped('skipped');

  const GuideStatus(this.key);
  final String key;
  bool get finished => this == completed || this == skipped;
}

typedef GuideRecord = ({GuideStatus status, int step});
const unopened = (status: GuideStatus.notStarted, step: 0);

abstract interface class GuideRepository {
  Map<GuideId, GuideRecord> read(String scope);
  Future<void> save(String scope, Map<GuideId, GuideRecord> records);
  Future<void> reset(String scope);
}
