import 'dart:io' show File;

import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

import 'platform_database_web.dart'
    if (dart.library.io) 'platform_database_io.dart'
    as impl;

/// Platform-opened vocabulary database.
///
/// On native platforms this is a SQLite file installed from the bundled seed;
/// on the web it is a drift WASM database (OPFS / IndexedDB backed) that is
/// initialized from the same bundled seed on first launch.
class PlatformDatabaseHandle {
  const PlatformDatabaseHandle({required this.database, this.databaseFile});

  final AppDatabase database;

  /// Native database file. Always null on the web, where background dataset
  /// sync is not available.
  final File? databaseFile;
}

Future<PlatformDatabaseHandle> openPlatformDatabase() =>
    impl.openPlatformDatabase();
