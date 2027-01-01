import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/di/platform_database.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/guest_first_play.dart';

void main() {
  for (final reason in ['cancel', 'timeout', 'duplicate placement']) {
    test('$reason releases queued readers to one full connection', () async {
      final guest = (await GuestFirstPlay.begin(
        devOptIn: true,
        probeFreshOrigin: () async => true,
      ))!;
      var opens = 0;
      final handle = PlatformDatabaseHandle.deferredGuest(
        guest: guest,
        maxWait: reason == 'timeout' ? Duration.zero : const Duration(seconds: 5),
        connectFull: () async {
          opens++;
          return DatabaseConnection(NativeDatabase.memory());
        },
      );
      final db = handle.database;
      addTearDown(db.close);
      final first = db.customSelect('SELECT 1 AS n').getSingle();
      final second = db.customSelect('SELECT 2 AS n').getSingle();
      await Future<void>.value();
      expect(opens, 0);
      if (reason == 'cancel') {
        guest.cancel();
      } else if (reason == 'duplicate placement') {
        guest
          ..placementSkipped()
          ..placementSkipped();
      }
      expect((await first).read<int>('n'), 1);
      expect((await second).read<int>('n'), 2);
      await db.writeAppMeta('fixture', 'retained');
      guest
        ..cancel()
        ..placementSkipped()
        ..guestSaved();
      expect(guest.guestChoiceSaved, isFalse);
      expect(await db.readAppMeta('fixture'), 'retained');
      expect(opens, 1);
    });
  }
}
