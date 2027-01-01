import 'dart:io' show File;

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:lexicon_realms/features/onboarding/domain/services/guest_first_play.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

import 'guest_starter.dart';
import 'platform_database_web.dart'
    if (dart.library.io) 'platform_database_io.dart'
    as impl;

/// Platform-opened vocabulary database.
///
/// On native platforms this is a SQLite file installed from the bundled seed;
/// on the web it is a drift WASM database (OPFS / IndexedDB backed) that is
/// initialized from the same bundled seed on first launch.
class PlatformDatabaseHandle {
  const PlatformDatabaseHandle({
    required this.database,
    this.databaseFile,
    this.guestFirstPlay,
    this.starter,
  });

  /// Queue the startup probe and curriculum on one connection. A stalled
  /// onboarding flow must eventually release all readers to the full opener.
  factory PlatformDatabaseHandle.deferredGuest({
    required GuestFirstPlay guest,
    required Future<DatabaseConnection> Function() connectFull,
    GuestStarter? starter,
    Duration maxWait = const Duration(minutes: 2),
  }) {
    final ready = guest.settled.timeout(maxWait, onTimeout: guest.cancel);
    final connection = ready.then((_) => connectFull());
    return PlatformDatabaseHandle(
      database: AppDatabase(DatabaseConnection.delayed(connection)),
      guestFirstPlay: guest,
      starter: starter,
    );
  }

  final GuestFirstPlay? guestFirstPlay;
  final GuestStarter? starter;

  final AppDatabase database;

  /// Native database file. Always null on the web, where background dataset
  /// sync is not available.
  final File? databaseFile;
}

Future<PlatformDatabaseHandle> openPlatformDatabase() =>
    impl.openPlatformDatabase();
