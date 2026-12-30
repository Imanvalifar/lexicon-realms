import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/guides/domain/guide.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_host.dart';
import 'package:lexicon_realms/features/library/data/edition_store.dart';
import 'package:lexicon_realms/features/library/data/recording_transport.dart';
import 'package:lexicon_realms/features/library/domain/reading_position.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/pages/details_page.dart';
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
        await guide(GuideId.mini);
        expect(decoder.starts, starts);
        expect(sl<PlaybackCubit>().state.playing, isTrue);
        await d.drain(sl<PlaybackCubit>().dismiss());
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );
  }
}
