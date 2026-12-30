import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/library/domain/library_item.dart';
import 'package:lexicon_realms/features/library/domain/reading_position.dart';
import 'package:lexicon_realms/features/library/domain/reviewed_edition.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/library_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/continue_carousel.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/shelf_sections.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final index = ReviewedEdition.parse(
    File('assets/data/reading_editions.json').readAsStringSync(),
  );
  for (final narrow in [true, false]) {
    testWidgets(
      narrow
          ? '320px child shelf, Persian RTL at 160%'
          : 'wide adult shelf with long title',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(narrow ? 320 : 1180, 1060);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final items = CatalogPolicy(children: narrow).rank(
          index.values.map(LibraryItem.story),
        )..sort((a, b) => b.title.length.compareTo(a.title.length));
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale(narrow ? 'fa' : 'en'),
            theme: ThemeData(
              extensions: [
                narrow ? WorldPalette.childrenLight : WorldPalette.adultDark,
              ],
            ),
            home: MediaQuery(
              data: MediaQueryData(
                size: tester.view.physicalSize,
                textScaler: TextScaler.linear(narrow ? 1.6 : 1),
                disableAnimations: true,
              ),
              child: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Spotlight(items.first),
                      ContinueCarousel(
                        items.take(2).toList(),
                        LibraryState(
                          history: [
                            for (final item in items.take(2)) ...[
                              ReadingPosition(
                                uid: item.uid,
                                activity: Activity.read,
                                part: 0,
                                scroll: .45,
                              ),
                              ReadingPosition(
                                uid: item.uid,
                                activity: Activity.listen,
                                part: 0,
                                scroll: .5,
                              ),
                            ],
                          ],
                        ),
                      ),
                      EditionRow(items.first),
                      ShelfSection(
                        title: items.first.title,
                        items: items,
                        showAll: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text(items.first.title), findsWidgets);
        expect(
          Directionality.of(tester.element(find.byType(Spotlight))),
          narrow ? TextDirection.rtl : TextDirection.ltr,
        );
      },
    );
  }
}
