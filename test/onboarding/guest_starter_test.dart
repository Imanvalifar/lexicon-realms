import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/di/guest_starter.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';

import '../helpers/test_fixtures.dart';

void main() {
  final first = SessionConfig.fromStage(loadBundleFromDisk().stages.first);

  test('only the first tap can launch while home waits for promotion', () async {
    final starter = GuestStarter();
    final requested = starter.requestPlay(first);
    expect(await starter.offer, same(first));
    final tapped = starter.choose(() => true);
    expect((await requested)!(), isTrue);
    expect(await starter.choose(() => true), isFalse);
    var home = false;
    final full = starter.full.then((_) => home = true);
    starter.allowGame();
    expect(await tapped, isTrue);
    expect(home, isFalse);
    starter.releaseHome();
    await full;
    expect(home, isTrue);
  });

  test('a changed identity cancels a tap even after handoff', () async {
    final starter = GuestStarter();
    final requested = starter.requestPlay(first);
    var eligible = true;
    final tapped = starter.choose(() => eligible);
    final guard = (await requested)!;
    eligible = false;
    expect(guard(), isFalse);
    starter.allowGame();
    expect(await tapped, isFalse);
    starter.releaseHome();
  });

  test('decline or failed installation releases only home', () async {
    final declined = GuestStarter();
    final requested = declined.requestPlay(first);
    declined.decline();
    expect(await requested, isNull);
    declined.releaseHome();
    expect(await declined.choose(() => true), isFalse);

    final failed = GuestStarter();
    final pending = failed.requestPlay(first);
    final tapped = failed.choose(() => true);
    expect(await pending, isNotNull);
    failed.releaseHome();
    expect(await tapped, isFalse);
    await failed.full;
  });
}
