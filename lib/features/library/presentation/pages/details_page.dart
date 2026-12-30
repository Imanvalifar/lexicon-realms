import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/library_item.dart';
import '../../domain/reading_position.dart';
import '../cubit/download_cubit.dart';
import '../cubit/library_cubit.dart';
import '../library_actions.dart';
import '../widgets/edition_cover.dart';
import '../widgets/mini_player.dart';
import '../widgets/reading_theme.dart';
import '../widgets/shelf_sections.dart';
import '../widgets/transfer_panel.dart';

class DetailsPage extends StatelessWidget {
  const DetailsPage(this.item, {super.key});
  final LibraryItem item;

  @override
  Widget build(BuildContext context) => BlocBuilder<LibraryCubit, LibraryState>(
    bloc: sl<LibraryCubit>(),
    builder: (context, state) {
      final current = state.find(item.uid) ?? item;
      final l = context.l10n;
      final wide = MediaQuery.sizeOf(context).width >= 720;
      final story = current.story;
      final details = _TitleInfo(current, state, wide: wide);
      final count = current.partCount;
      return Scaffold(
        backgroundColor: context.paper,
        appBar: ReadingBar(
          story != null ? l.storiesTitle : l.libraryBooks,
          actions: [
            const GuideButton(GuideId.details),
            IconButton(
              tooltip: l.libraryBookmarks,
              onPressed: () => showBookmarks(context, current),
              icon: const Icon(Icons.bookmarks_outlined),
            ),
            IconButton(
              tooltip: l.libraryCredits,
              onPressed: () =>
                  showReadingRoute(context, EditionCredits(current)),
              icon: const Icon(Icons.info_outline_rounded),
            ),
          ],
        ),
        bottomNavigationBar: const LibraryMiniPlayer(),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 940),
              child: ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  wide ? 42 : 22,
                  12,
                  wide ? 42 : 22,
                  40,
                ),
                itemCount: 1 + count,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              EditionCover(current, width: 210),
                              const SizedBox(width: 38),
                              Expanded(child: details),
                            ],
                          )
                        else ...[
                          Center(
                            child: EditionCover(
                              current,
                              width: math.min(
                                162,
                                MediaQuery.sizeOf(context).width * .41,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          details,
                        ],
                        const SizedBox(height: 23),
                        _About(current),
                        if (!current.included || current.downloaded) ...[
                          const SizedBox(height: 22),
                          Text(l.libraryDownloads, style: context.heading(19)),
                          const SizedBox(height: 12),
                          GuideTarget(
                            GuideId.details,
                            1,
                            child: TransferPanel(current),
                          ),
                        ],
                        if (count > 0) ...[
                          const SizedBox(height: 26),
                          Text(
                            story == null ? l.booksChapters : l.librarySections,
                            style: context.heading(19),
                          ),
                          const SizedBox(height: 9),
                        ],
                      ],
                    );
                  }
                  final number = current.numberAt(i - 1);
                  final title = current.chapters
                      .elementAtOrNull(i - 1)
                      ?.textTitle;
                  final name = context.partLabel(current, number);
                  final label = title != null && title.trim().isNotEmpty
                      ? title
                      : name;
                  final isRecording = current.canRecord;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    minVerticalPadding: 10,
                    leading: Text(
                      i.toString().padLeft(2, '0'),
                      style: context.bodyCopy(
                        15,
                        context.accent,
                        FontWeight.w900,
                      ),
                    ),
                    title: Text(
                      label,
                      style: context.bodyCopy(16, context.ink, FontWeight.w800),
                    ),
                    subtitle: isRecording
                        ? Text(
                            clockLabel(
                              current.edition!.clips[i - 1].durationMs,
                            ),
                            style: context.bodyCopy(13),
                          )
                        : null,
                    onTap: () => readItem(context, current, part: number),
                    trailing: IconButton(
                      tooltip: '${l.listen} · $name',
                      icon: Icon(
                        Icons.play_circle_outline_rounded,
                        color: context.accent,
                        size: 28,
                      ),
                      onPressed: () =>
                          listenItem(context, current, part: number),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _TitleInfo extends StatelessWidget {
  const _TitleInfo(this.item, this.state, {required this.wide});
  final LibraryItem item;
  final LibraryState state;
  final bool wide;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final reading = state.checkpoint(item.uid, Activity.read);
    final listening = state.checkpoint(item.uid, Activity.listen);
    final align = wide ? TextAlign.start : TextAlign.center;
    return Column(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          item.title,
          textAlign: align,
          textDirection: TextDirection.ltr,
          style: context.heading(wide ? 32 : 25),
        ),
        if (item.author.isNotEmpty) ...[
          const SizedBox(height: 5),
          Text(
            item.author,
            textAlign: align,
            textDirection: TextDirection.ltr,
            style: context.bodyCopy(17),
          ),
        ],
        const SizedBox(height: 12),
        ItemMetadata(item),
        if (reading != null || listening != null) ...[
          const SizedBox(height: 15),
          if (reading != null)
            ReadingProgress(item.fraction(reading), l.libraryReading),
          if (listening != null) ...[
            const SizedBox(height: 9),
            ReadingProgress(item.fraction(listening), l.libraryListening),
          ],
        ],
        const SizedBox(height: 19),
        BlocSelector<DownloadCubit, Map<String, Transfer>, bool>(
          bloc: sl<DownloadCubit>(),
          selector: (entries) => entries[item.uid]?.busy == true,
          builder: (context, busy) => GuideTarget(
            GuideId.details,
            0,
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: wide ? WrapAlignment.start : WrapAlignment.center,
              children: [
                ReadingButton(
                  l.storyOpenReader,
                  Icons.auto_stories_rounded,
                  primary: true,
                  onPressed: busy ? null : () => readItem(context, item),
                ),
                ReadingButton(
                  l.listen,
                  Icons.headphones_rounded,
                  onPressed: busy ? null : () => listenItem(context, item),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          [
            if (!item.canRecord) l.libraryVoiceOnly,
            if (!item.savedText && !item.included) l.libraryDownloadNote,
          ].join(' · '),
          textAlign: align,
          style: context.bodyCopy(13),
        ),
      ],
    );
  }
}

class _About extends StatelessWidget {
  const _About(this.item);
  final LibraryItem item;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final opening = item.edition?.opening ?? '';
    final description = item.book?.description ?? '';
    final metadata = [
      if (item.genre.isNotEmpty) context.labelFor(item.genre),
      if (item.edition?.persian != null) l.libraryBilingual,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.libraryAbout, style: context.heading(19)),
        const SizedBox(height: 9),
        if (opening.isNotEmpty) ...[
          Text(
            l.libraryOpening,
            style: context.bodyCopy(13, context.accent, FontWeight.w800),
          ),
          Text(
            '“$opening”',
            textDirection: TextDirection.ltr,
            style: context
                .heading(17)
                .copyWith(height: 1.55, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
        ],
        if (description.isNotEmpty &&
            CatalogPolicy.isUnbranded(description)) ...[
          Text(
            description,
            style: context.bodyCopy(16, context.ink),
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 12),
        ],
        if (metadata.isNotEmpty)
          Text(
            metadata.join('  ·  '),
            style: context.bodyCopy(15, context.ink, FontWeight.w800),
          ),
      ],
    );
  }
}

class EditionCredits extends StatelessWidget {
  const EditionCredits(this.item, {super.key});
  final LibraryItem item;
  @override
  Widget build(BuildContext context) {
    final labels = context.l10n;
    final edition = item.edition;
    final story = item.story;
    final legal = item.book?.legal;
    final credits = <String>[
      if (story != null && edition != null) ...[
        story.attributionSummary,
        ...edition.credits,
        if (edition.persian?.translator != null)
          '${labels.libraryPersian} · ${labels.libraryTranslatedBy(edition.persian!.translator!)}',
        story.sourceUrl,
        if (edition.persian != null)
          story.sourceUrl.replaceFirst('/en/', '/fa/'),
        ?edition.originalSource,
        story.license.url,
        edition.english.uri.toString(),
        if (edition.persian != null) edition.persian!.uri.toString(),
        if (edition.clips.isNotEmpty)
          labels.libraryEdited
        else
          labels.libraryLayoutNote,
      ],
      if (legal != null) ...[
        legal.author,
        legal.sourceProviders.join(' · '),
        legal.attribution,
        legal.copyrightStatus,
        legal.licenseVerificationStatus.label,
        legal.sourceTextUrl,
        legal.recordingUrl,
      ],
    ];
    return Scaffold(
      backgroundColor: context.paper,
      appBar: ReadingBar(labels.libraryCredits),
      bottomNavigationBar: const LibraryMiniPlayer(),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                Text(item.title, style: context.heading(23)),
                for (final credit in credits.toSet().where((s) => s.isNotEmpty))
                  Padding(
                    padding: const EdgeInsets.only(top: 15),
                    child: SelectableText(
                      credit,
                      style: context.bodyCopy(16, context.ink),
                      textDirection: credit.startsWith('https://')
                          ? TextDirection.ltr
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
