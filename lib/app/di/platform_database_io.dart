import 'package:lexicon_realms/app/di/platform_database.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/features/vocabulary/data/seed/seed_database_installer.dart';

/// Native: installs the bundled seed file (with upgrades) and opens it.
Future<PlatformDatabaseHandle> openPlatformDatabase() async {
  final installed = await SeedDatabaseInstaller().ensureInstalled();
  return PlatformDatabaseHandle(
    database: AppDatabase.openFile(installed.databaseFile),
    databaseFile: installed.databaseFile,
  );
}
