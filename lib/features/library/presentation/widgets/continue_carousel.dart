import 'dart:math' as math;

import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/library_item.dart';
import '../../domain/reading_position.dart';
import '../cubit/library_cubit.dart';
import '../library_actions.dart';
import 'edition_cover.dart';
import 'reading_theme.dart';

class ContinueCarousel extends StatelessWidget {
  const ContinueCarousel(this.items, this.state, {super.key});
  final List<LibraryItem> items;
  final LibraryState state;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final peek = items.length > 1 && box.maxWidth >= 300 ? 30.0 : 0.0;
      final width = math.min(345.0, box.maxWidth - peek);
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        primary: false,
        padding: const EdgeInsets.only(top: 6, bottom: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, item) in items.take(6).indexed) ...[
              if (i > 0) const SizedBox(width: 12),
              SizedBox(
                width: width,
                child: ContinueCard(item, state, key: ValueKey(item.canonical)),
              ),
            ],
          ],
        ),
      );
    },
  );
}

class ContinueCard extends StatelessWidget {
  const ContinueCard(this.item, this.state, {super.key});
  final LibraryItem item;
  final LibraryState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final recent = state.latest(item.uid)!;
    final progress = item.fraction(recent);
    final reading = recent.activity == Activity.read;
    Widget action(Activity mode, IconData icon, String title) {
      final cursor = state.checkpoint(item.uid, mode);
      final value = cursor == null || cursor.completed
          ? ''
          : '  \u2066${(item.fraction(cursor) * 100).round()}%\u2069';
      return TextButton.icon(
        key: ValueKey('${item.uid}-${mode.name}'),
        style: TextButton.styleFrom(
          foregroundColor: mode == recent.activity
              ? context.accent
              : context.ink,
          textStyle: context.bodyCopy(14, context.ink, FontWeight.w800),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          minimumSize: Size(48, context.target),
        ),
        onPressed: () => mode == Activity.read
            ? readItem(context, item)
            : listenItem(context, item, resumeLast: true),
        icon: Icon(icon, size: 19),
        label: Text('$title$value'),
      );
    }

    return Material(
      color: context.panel,
      borderRadius: BorderRadius.circular(context.junior ? 21 : 15),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => viewDetails(context, item),
              child: Row(
                children: [
                  EditionCover(item, width: context.junior ? 62 : 55),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          textDirection: TextDirection.ltr,
                          style: context.heading(16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${reading ? l.libraryReading : l.libraryListening} · ${context.partLabel(item, recent.part)}',
                          style: context.bodyCopy(13),
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: progress,
                          semanticsLabel: reading
                              ? l.libraryReading
                              : l.libraryListening,
                          color: context.accent,
                          backgroundColor: context.muted.withValues(alpha: .18),
                          minHeight: 3,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Wrap(
              alignment: WrapAlignment.spaceAround,
              children: [
                action(
                  Activity.read,
                  Icons.menu_book_rounded,
                  l.storyOpenReader,
                ),
                action(Activity.listen, Icons.headphones_rounded, l.listen),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
