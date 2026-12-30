/// A bibliographic hit only. It cannot become a download, playable part or
/// progress row without an independently cleared, aligned edition.
class CatalogRecord {
  const CatalogRecord(this.archiveId, this.title, this.author, this.notice);
  final String archiveId;
  final String title;
  final String author;
  final Uri notice;
  String get key => workKey(title, author);
  static String workKey(String title, String author) {
    final work = title.replaceFirst(
      RegExp(r'\s*\(version \d+\)$', caseSensitive: false),
      '',
    );
    final names =
        author
            .toLowerCase()
            .split(RegExp(r'[^a-z]+'))
            .where((s) => s.isNotEmpty)
            .toList()
          ..sort();
    return '${work.toLowerCase().trim()}|${names.join(" ")}';
  }
}
