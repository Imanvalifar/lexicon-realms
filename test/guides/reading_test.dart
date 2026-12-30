import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/books/data/datasources/book_local_data_source.dart';
import 'package:lexicon_realms/features/books/domain/entities/book_models.dart';
import 'package:lexicon_realms/features/books/presentation/pages/book_reader_page.dart';
import 'package:lexicon_realms/features/guides/domain/guide.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_host.dart';
import 'package:lexicon_realms/features/library/data/edition_store.dart';
import 'package:lexicon_realms/features/library/data/recording_transport.dart';
import 'package:lexicon_realms/features/library/domain/library_item.dart';
import 'package:lexicon_realms/features/library/domain/reading_position.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/library_actions.dart';
import 'package:lexicon_realms/features/library/presentation/pages/details_page.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/story_reader/presentation/widgets/story_paragraph_view.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../library/test_clip_decoder.dart';
import 'app_driver.dart';

void main() {
  for (final kids in [false, true]) {
    testWidgets(
      'Guides follow the bundled title through reading and listening, children=$kids',
      (tester) async {
        final d = GuideDriver(tester, kids);
        final decoder = TestClipDecoder();
        await d.start(
          configure: () async {
            rootBundle.clear();
            await sl<ReviewedCatalog>().read();
            await sl.unregister<PlaybackCubit>();
            sl.registerSingleton<PlaybackCubit>(
              PlaybackCubit(
                transport: RecordingTransport(factory: () => decoder),
                progress: sl(),
              ),
              dispose: (player) => player.close(),
            );
          },
        );
        final ctx = d.context;
        final l = ctx.l10n;
        final guides = GuideScope.maybeOf(ctx)!.guides;
        final nav = Navigator.of(ctx);
        Future<void> pop() async {
          nav.pop();
          await d.settle();
        }

        Future<void> guide(GuideId id) async {
          final button = d.key('guide-${id.key}');
          for (
            var retry = 0;
            retry < 16 && button.evaluate().isEmpty;
            retry++
          ) {
            await d.settle(100);
          }
          expect(button, findsOneWidget);
          await d.tap(button);
          expect(guides.state.run?.id, id);
          if (id == GuideId.reader) await d.tap(find.text('sun'));
          if (id == GuideId.bookmarks) {
            await d.tap(d.key('guide-sample-1'));
            expect(find.text(l.guideSuccess), findsOneWidget);
          }
          await d.shot(id.key);
          if (id == GuideId.player) {
            await d.tap(d.key('guide-next'));
            await d.tap(find.text(l.guidePair));
            await d.shot('paired');
          }
          while (guides.state.run != null) {
            await d.tap(d.key('guide-next'));
          }
          expect(guides.state.record(id).status, GuideStatus.completed);
        }

        await d.tap(find.byIcon(Icons.local_library_outlined));
        await d.settle(240);
        await guide(GuideId.library);
        await d.tap(find.text(l.libraryDownloads).first);
        await guide(GuideId.downloads);
        await d.tap(find.text(l.libraryExplore).first);
        await d.tap(find.text(l.libraryOpen).first);
        await guide(GuideId.details);
        final uid = tester
            .widget<DetailsPage>(find.byType(DetailsPage))
            .item
            .uid;
        await d.tap(find.text(l.storyOpenReader).first);
        await d.settle(220);
        await guide(GuideId.reader);
        final words = find
            .descendant(
              of: find.byType(StoryParagraphView).first,
              matching: find.byWidgetPredicate(
                (w) =>
                    w is RichText &&
                    w.text.toPlainText().contains("like to read"),
              ),
            )
            .first;
        await tester.ensureVisible(words);
        await d.frames();
        final text = tester.renderObject<RenderParagraph>(words);
        final first = text
            .getBoxesForSelection(
              const TextSelection(baseOffset: 2, extentOffset: 6),
            )
            .first;
        await tester.tapAt(text.localToGlobal(first.toRect().center));
        await d.settle();
        await guide(GuideId.word);
        await pop();
        await d.tap(find.byTooltip(l.libraryNewBookmark).first);
        await d.settle();
        final store = sl<ProgressStore>();
        final saved = (await tester.runAsync(() => store.bookmarks(uid)))!;
        expect(saved, hasLength(1));
        await d.tap(find.byTooltip(l.libraryBookmarks).first);
        await guide(GuideId.bookmarks);
        await pop();
        expect(
          (await tester.runAsync(() => store.bookmarks(uid)))!
              .single
              .bookmarkId,
          saved.single.bookmarkId,
        );
        await d.tap(find.byTooltip(l.librarySettings).first);
        await d.settle();
        await guide(GuideId.voices);
        await pop();
        await pop();
        await d.tap(find.text(l.listen).first);
        await d.settle(250);
        expect(sl<PlaybackCubit>().state.playing, isTrue);
        final starts = decoder.starts;
        await guide(GuideId.player);
        await d.tap(find.byTooltip(l.libraryCollapse));
        // No decoder ticks means a real buffering state. Defer the offer
        // until the transport reports that narration is moving again.
        final player = sl<PlaybackCubit>();
        await tester.pump(const Duration(seconds: 5));
        await tester.pump();
        expect(player.state.busy, isTrue);
        expect(d.key('guide-mini'), findsNothing);
        decoder.positions.add(const Duration(milliseconds: 100));
        await d.frames(2);
        expect(player.state.busy, isFalse);
        final clock = Timer.periodic(const Duration(seconds: 1), (timer) {
          decoder.positions.add(Duration(milliseconds: 100 + 100 * timer.tick));
        });
        addTearDown(clock.cancel);
        await guide(GuideId.mini);
        expect(find.byType(DetailsPage), findsOneWidget);
        await pop();
        // A sample pronunciation must not take over the narrator’s engine.
        await ctx.read<SettingsCubit>().toggleTts();
        await d.tap(find.byIcon(Icons.menu_book_outlined));
        await d.tap(d.key('guide-lexicon'));
        await d.tap(d.key('guide-next'));
        await d.tap(d.key('guide-sample-1'));
        expect(find.text(l.guideListeningNow), findsOneWidget);
        await d.tap(d.key('guide-skip'));
        expect(decoder.starts, starts);
        expect(sl<PlaybackCubit>().state.playing, isTrue);
        clock.cancel();
        await d.drain(player.dismiss());
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );
  }

  testWidgets('An offline chapter guide preserves the actual resume cursor', (
    t,
  ) async {
    const book = MatchedBook(
      uid: 'local-guide-fixture',
      matchReasons: [],
      score: 0,
      legal: BookLegalMetadata(
        sourceProviders: ['Local test'],
        originalTitle: 'The Apple Tree',
        author: 'Reading exercise',
        reader: '',
        recordingUrl: '',
        sourceTextUrl: '',
        copyrightStatus: 'Original test passage',
        attribution: 'Local test only',
        licenseVerificationStatus: BookLicenseStatus.unverifiedNeedsCheck,
      ),
    );
    final d = GuideDriver(t, false, size: const Size(800, 600));
    await d.start();
    final local = sl<BookLocalDataSource>();
    final store = sl<ProgressStore>();
    final saved = await t.runAsync(() async {
      await local.saveMatchedBooks([book]);
      await local.storeText(book.uid, [
        const BookTextSection(
          title: 'At the garden gate',
          text: '''On the first day of school, Roya found a small blue envelope under the apple tree. It had no name on it, just a picture of the garden gate.

She took it to her brother, who knew where everything belonged. He studied the picture for a long time.

“That gate has a round window,” he said. “Our gate has a square one.”

They walked around the block. The baker had a green gate and the florist had a red door. Neither had a window.

At the end of the street they heard a bell. It came from the little library beside the park.

Roya pushed the gate. In the middle of it was a small round window, exactly like the one on the envelope.

A woman in a blue coat was watering the beans. “Have you brought me an answer?” she asked.

“But I haven’t read the question yet,” said Roya.

Inside the envelope was a tiny map with a single word written on the back. It said “Home”.

They followed the map past the pond and across the wooden bridge.

It led them straight back to the apple tree. Behind a low branch, Roya noticed a little wooden house on a post.

Its tiny door had a round window. Through the glass she could see a shelf of books.

“Now I know where this belongs,” she said, and slipped the envelope inside the first book.''',
        ),
      ], 'txt');
      await store.save(
        ReadingPosition(
          uid: book.uid,
          activity: Activity.read,
          part: 1,
          scroll: .62,
        ),
      );
      return local.getBook(book.uid);
    });
    expect(saved?.textDownloaded, isTrue);
    final guides = GuideScope.maybeOf(d.context)!.guides;
    unawaited(readItem(d.context, LibraryItem.book(saved!)));
    for (var i = 0; i < 20 && d.key('guide-reader').evaluate().isEmpty; i++) {
      await d.settle(100);
    }
    expect(find.byType(BookReaderPage), findsOneWidget);
    await d.settle();
    final list = find
        .descendant(
          of: find.byType(BookReaderPage),
          matching: find.byType(SingleChildScrollView),
        )
        .first;
    final controller = t.widget<SingleChildScrollView>(list).controller!;
    final initial = controller.offset;
    expect(initial, greaterThan(0));
    expect(initial / controller.position.maxScrollExtent, closeTo(.62, .01));
    await d.tap(d.key('guide-reader'));
    await d.shot('chapter');
    await d.tap(d.key('guide-next'));
    await d.tap(d.key('guide-next'));
    await d.tap(d.key('guide-next'));
    expect(guides.state.record(GuideId.reader).status, GuideStatus.completed);
    expect(controller.offset, closeTo(initial, .01));
    final cursor = await t.runAsync(() => store.find(book.uid, Activity.read));
    expect(cursor?.scroll, closeTo(.62, .01));
    expect((await t.runAsync(() => store.bookmarks(book.uid)))!, isEmpty);
    Navigator.of(t.element(find.byType(BookReaderPage))).pop();
    await d.settle();
  });
}
