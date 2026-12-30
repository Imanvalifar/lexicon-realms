import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/library/data/library_repository.dart';
import 'package:lexicon_realms/features/library/data/listening_catalog.dart';
import 'package:lexicon_realms/features/library/data/sqlite_progress_store.dart';
import 'package:lexicon_realms/features/library/domain/download_control.dart';
import 'package:lexicon_realms/features/library/domain/library_item.dart';
import 'package:lexicon_realms/features/library/domain/reader_preferences.dart';
import 'package:lexicon_realms/features/library/domain/reading_position.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/download_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/library_cubit.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('a legacy territorial toggle cannot grant new rights', () {
    final prefs = ReaderPreferences.fromJson({'usPD': true, 'scale': 1.2});
    expect(prefs.toJson(), isNot(contains('usPD')));
    expect(prefs.scale, 1.2);
  });

  test('first launch imports a bilingual story and plays only reviewed windows without HTTP', () async {
    SharedPreferences.setMockInitialValues({});
    await initServiceLocator(databaseOverride: AppDatabase.memory());
    addTearDown(() => sl.reset());
    final library = sl<LibraryRepository>();
    final transfers = sl<DownloadCubit>();
    Future<LibraryItem> findIncluded(bool child) async {
      final shelf = await library.shelf(
        CatalogPolicy(children: child, usPublicDomain: false),
      );
      return shelf.items.singleWhere((item) => item.included);
    }

    final shelf = sl<LibraryCubit>();
    await shelf.load(const CatalogPolicy(children: true));
    final child = await findIncluded(true);
    final adult = await findIncluded(false);
    expect(child.uid, adult.uid);
    expect(child.savedText, isFalse);
    expect(child.savedAudio, isTrue);
    expect(child.hasPersian, isTrue);
    expect(await transfers.start(child, DownloadKind.text), isTrue);
    // Opening a story refreshes at the same time as the transfer listener.
    await shelf.refreshLocal();
    final item = shelf.state.find(child.uid)!;
    expect(item.savedText, isTrue);
    final positions = sl<ProgressStore>();
    final read = ReadingPosition(
      uid: item.uid,
      activity: Activity.read,
      part: 3,
      scroll: .6,
    );
    final listen = ReadingPosition(
      uid: item.uid,
      activity: Activity.listen,
      part: 4,
      mode: NarrationMode.recording,
    );
    for (final cursor in [read, listen]) {
      await positions.save(cursor);
      await positions.bookmark(cursor);
    }
    final restored = SqliteProgressStore(sl<AppDatabase>());
    final state = LibraryState(items: [item], history: await restored.recent());
    expect(state.continuing.single.uid, item.uid);
    expect(state.latest(item.uid)?.activity, Activity.listen);
    expect(
      item.fraction((await restored.find(item.uid, Activity.read))!),
      closeTo(.45, .0001),
    );
    expect(
      item.fraction((await restored.find(item.uid, Activity.listen))!),
      .5,
    );
    expect(await restored.bookmarks(item.uid), hasLength(2));
    final title = await sl<ListeningCatalog>().load(item);
    final sections = <String>[];
    expect(title.parts, hasLength(8));
    for (final (i, part) in title.parts.indexed) {
      final text = (await part.tokens()).map((t) => t.text).join();
      sections.add(text);
      expect(part.persian, isNotEmpty);
      final bytes = await part.audio!(DownloadControl());
      final page = (i + 2).toString().padLeft(2, '0');
      final edition = item.edition!;
      final original = await File('${edition.assetDirectory}/$page.mp3')
          .readAsBytes();
      final clip = edition.clips[i];
      expect(clip.matches(text), isTrue);
      expect(
        bytes,
        orderedEquals(original.sublist(clip.startByte, clip.endByte)),
      );
      expect(part.tokenAt(part.durationMs), isNull);
    }
    expect(sections.first, 'I like to read.');
    expect(sections.last, 'Who can I read to? I can read to myself!');
    expect(await transfers.start(item, DownloadKind.remove), isTrue);
    final reset = await findIncluded(true);
    expect(reset.savedText, isFalse);
    expect(await transfers.start(reset, DownloadKind.text), isTrue);
  });
}
