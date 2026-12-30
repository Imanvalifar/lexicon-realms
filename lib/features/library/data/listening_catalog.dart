import '../../story_reader/domain/entities/story_models.dart';
import '../domain/library_item.dart';
import '../domain/listening_title.dart';
import 'library_repository.dart';
import 'segment_buffer.dart';

class ListeningCatalog {
  ListeningCatalog(this.repository);
  final LibraryRepository repository;

  Future<ListeningTitle> load(LibraryItem item) async {
    final edition = item.edition;
    if (edition == null) {
      final book = await repository.books.getBook(item.uid);
      if (book == null) throw StateError('No book on this device');
      return ListeningTitle(LibraryItem.book(book), [
        for (final chapter in book.chapters.where((part) => part.hasText))
          ListeningPart(
            number: chapter.number,
            title: chapter.textTitle,
            tokens: () =>
                repository.books.getChapterTokens(book.uid, chapter.number),
          ),
      ]);
    }
    final saved = await repository.stories.getLocalStory(item.uid);
    if (saved == null) throw StateError('Missing story text');
    if (!edition.matchesText(saved.tokenized)) {
      throw const FormatException('Edition mismatch');
    }
    final fa = await repository.extras.translation(edition);
    final parts = <ListeningPart>[];
    for (final section in saved.tokenized) {
      final index = section.section.index;
      final clip = item.canRecord ? edition.clips.elementAtOrNull(index) : null;
      final aligned = clip != null && clip.matches(section.section.text);
      parts.add(
        ListeningPart(
          number: index,
          tokens: () async => section.tokens,
          persian: fa?.elementAtOrNull(index),
          durationMs: aligned ? clip.durationMs : 0,
          timings: aligned ? clip.timings(section) : const <WordTiming>[],
          prepareAudio: aligned && clip.bytes <= SegmentBuffer.maxAheadBytes
              ? (control) async {
                  final local = item.included || item.savedAudio;
                  if (!local && !await canWarmNetwork()) return;
                  control.check();
                  await repository.extras.recording(
                    edition,
                    section.section,
                    control,
                    localOnly: local,
                  );
                }
              : null,
          audio: aligned
              ? (control) => repository.extras.recording(
                  edition,
                  section.section,
                  control,
                )
              : null,
        ),
      );
    }
    return ListeningTitle(item, parts);
  }
}
