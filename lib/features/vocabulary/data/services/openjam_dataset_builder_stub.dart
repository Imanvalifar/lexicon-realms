/// Web stub: building a native SQLite dataset file is only possible on native
/// platforms. The sync service is never registered on the web, so this is
/// unreachable there.
Map<String, int> buildTemporaryOpenjamDatabase({
  required String outPath,
  required Map<String, dynamic> meta,
  required Map<String, List<int>> files,
  required List<Map<String, Object?>> curatedRows,
  required Map<String, String> existingCategoryFa,
  required Map<String, String> existingCategoryGroups,
  required String builtAt,
}) {
  throw UnsupportedError(
    'Dataset sync is not available on the web build.',
  );
}
