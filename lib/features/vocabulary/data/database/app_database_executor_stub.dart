import 'dart:io';

import 'package:drift/drift.dart';

/// Native-only: opens a SQLite file with a background isolate.
QueryExecutor openNativeFileExecutor(File file) =>
    throw UnsupportedError('File-backed databases are not supported on web.');

/// Native-only: in-memory SQLite database (tests).
QueryExecutor openNativeMemoryExecutor() =>
    throw UnsupportedError('Native memory databases are not supported on web.');
