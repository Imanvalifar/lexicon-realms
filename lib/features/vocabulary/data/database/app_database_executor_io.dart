import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// Opens [file] with SQLite running on a background isolate so bulk imports
/// and heavy queries never block the UI.
QueryExecutor openNativeFileExecutor(File file) =>
    NativeDatabase.createInBackground(file);

/// In-memory database for tests.
QueryExecutor openNativeMemoryExecutor() => NativeDatabase.memory();
