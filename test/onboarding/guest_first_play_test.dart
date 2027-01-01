import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/guest_first_play.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';

import '../helpers/test_fixtures.dart';

void main() {
  final first = SessionConfig.fromStage(loadBundleFromDisk().stages.first);

  Future<GuestFirstPlay> begin() async => (await GuestFirstPlay.begin(
    devOptIn: true,
    probeFreshOrigin: () async => true,
  ))!;

  bool take(
    GuestFirstPlay source, {
    SessionConfig? config,
    List<String> priorities = const [],
    bool? guest = true,
    bool? unopened = true,
    bool? supported = true,
  }) => source.takeFor(
    config ?? first,
    priorityWordIds: priorities,
    guestStillVerified: guest,
    databaseUnopened: unopened,
    starterSupported: supported,
  );

  test('default off skips storage, uncertain or failed probes refuse', () async {
    var calls = 0;
    final disabled = await GuestFirstPlay.begin(
      probeFreshOrigin: () async {
        calls++;
        return true;
      },
    );
    expect(disabled, isNull);
    expect(calls, 0);
    for (final probe in <Future<bool?> Function()>[
      () async => null,
      () async => false,
      () async => throw StateError('denied'),
    ]) {
      expect(
        await GuestFirstPlay.begin(devOptIn: true, probeFreshOrigin: probe),
        isNull,
      );
    }
  });

  test('only an ordered, uninterrupted guest choice is accepted once', () async {
    final pending = await begin();
    expect(take(pending), isFalse);
    pending
      ..placementSkipped()
      ..guestSaved();
    expect(take(pending), isFalse);
    expect(take((await begin())..guestSaved()), isFalse);
    expect(take((await begin())..placementSkipped()), isFalse);
    final interrupted = await begin();
    interrupted
      ..placementSkipped()
      ..cancel()
      ..guestSaved();
    expect(take(interrupted), isFalse);
    final saved = await begin();
    saved
      ..placementSkipped()
      ..guestSaved();
    expect(take(saved), isTrue);
    expect(take(saved), isFalse);
  });

  test('late changes consume the choice and force full data', () async {
    SessionConfig changed({
      String? stage,
      GameMode? mode,
      List<String>? levels,
      List<String>? categories,
    }) => SessionConfig(
      stageId: stage ?? first.stageId,
      mode: mode ?? first.mode,
      title: first.title,
      goalCount: first.goalCount,
      maxHearts: first.maxHearts,
      cefrLevels: levels ?? first.cefrLevels,
      categories: categories ?? first.categories,
      rewardXp: first.rewardXp,
      rewardCoins: first.rewardCoins,
    );

    for (final accepts in <bool Function(GuestFirstPlay)>[
      (p) => take(p, guest: false),
      (p) => take(p, guest: null),
      (p) => take(p, unopened: false),
      (p) => take(p, unopened: null),
      (p) => take(p, supported: false),
      (p) => take(p, supported: null),
      (p) => take(p, priorities: ['due']),
      (p) => take(p, config: SessionConfig.srsReview()),
      (p) => take(p, config: changed(stage: 'wildpaw_isle_2')),
      (p) => take(p, config: changed(mode: GameMode.spellForge)),
      (p) => take(p, config: changed(levels: ['A1', 'B1'])),
      (p) => take(p, config: changed(levels: ['A2'])),
      (p) => take(p, config: changed(categories: ['Animals', 'Food'])),
    ]) {
      final saved = await begin();
      saved
        ..placementSkipped()
        ..guestSaved();
      expect(accepts(saved), isFalse);
      expect(take(saved), isFalse);
    }
  });
}
