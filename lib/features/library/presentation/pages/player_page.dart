import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/core/services/tts/voice_provider.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/listening_catalog.dart';
import '../../domain/library_item.dart';
import '../../domain/reading_position.dart';
import '../cubit/library_cubit.dart';
import '../cubit/playback_cubit.dart';
import '../cubit/playback_state.dart';
import '../cubit/reader_preferences_cubit.dart';
import '../library_actions.dart';
import '../widgets/edition_cover.dart';
import '../widgets/player_controls.dart';
import '../widgets/reading_theme.dart';
import '../widgets/transfer_panel.dart';
import 'reader_settings_page.dart';

class PlayerPage extends StatelessWidget {
  const PlayerPage({this.opening, this.requestedUid, super.key});
  static const routeName = '/library/player';
  final Future<void>? opening;
  final String? requestedUid;
  @override
  Widget build(BuildContext context) {
    final player = sl<PlaybackCubit>();
    final l = context.l10n;
    return BlocConsumer<PlaybackCubit, PlaybackState>(
      bloc: player,
      listenWhen: (a, b) => a.title != null && b.title == null,
      listener: (context, _) {
        final route = ModalRoute.of(context);
        if (route == null || !route.isActive) return;
        if (route.isCurrent) {
          Navigator.pop(context);
        } else {
          Navigator.of(context).removeRoute(route);
        }
      },
      buildWhen: (a, b) =>
          a.title != b.title ||
          a.index != b.index ||
          a.status != b.status ||
          a.mode != b.mode ||
          a.rate != b.rate ||
          a.unit != b.unit ||
          a.issue != b.issue ||
          a.sleepAtEnd != b.sleepAtEnd ||
          a.sleepUntil != b.sleepUntil,
      builder: (context, state) {
        final item = state.title?.item;
        if (item == null || opening != null && requestedUid != item.uid) {
          return Scaffold(
            backgroundColor: context.paper,
            appBar: ReadingBar(l.libraryPlayer),
            body: Center(
              child: CircularProgressIndicator(
                semanticsLabel: l.libraryPreparing,
              ),
            ),
          );
        }
        final wide = MediaQuery.sizeOf(context).width >= 800;
        return Scaffold(
          backgroundColor: context.paper,
          appBar: ReadingBar(
            l.libraryPlayer,
            leading: GuideTarget(
              GuideId.player,
              3,
              child: IconButton(
                tooltip: l.libraryCollapse,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 31),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              GuideButton(
                GuideId.player,
                ready: !state.busy && state.part != null,
              ),
              IconButton(
                tooltip: l.libraryBookmarks,
                icon: const Icon(Icons.bookmarks_outlined),
                onPressed: () => showBookmarks(
                  context,
                  item,
                  onListen: (p) => player.open(state.title!, resume: p),
                ),
              ),
              IconButton(
                tooltip: l.librarySettings,
                icon: const Icon(Icons.tune_rounded),
                onPressed: () => showReaderSettings(context),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    context.paper,
                    Color.alphaBlend(
                      EditionCover.cloth(item)
                          .withValues(alpha: context.darkPaper ? .42 : .14),
                      context.paper,
                    ),
                    context.paper,
                  ],
                  stops: const [0, .3, .85],
                ),
              ),
              child: LayoutBuilder(
                builder: (context, box) {
                  final edge = wide ? 40.0 : 20.0;
                  final width = math
                      .min(
                        box.maxWidth * .52,
                        math.max(120.0, box.maxHeight * .302),
                      )
                      .clamp(100.0, 290.0);
                  final art = EditionCover(
                    item,
                    width: wide ? math.min(box.maxWidth * .3, 320.0) : width,
                  );
                  final controls = Column(
                    children: [
                      Text(
                        item.title,
                        style: context.heading(wide ? 30 : 24),
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.center,
                      ),
                      if (item.author.isNotEmpty)
                        Text(
                          item.author,
                          style: context.bodyCopy(16),
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.ltr,
                        ),
                      const SizedBox(height: 7),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: context.accent,
                        ),
                        icon: const Icon(
                          Icons.format_list_numbered_rounded,
                          size: 20,
                        ),
                        label: Text(
                          [
                            state.part!.title ??
                                context.partLabel(item, state.part!.number),
                            '\u2066${state.index + 1} / ${state.title!.parts.length}\u2069',
                          ].join('   ·   '),
                          textAlign: TextAlign.center,
                        ),
                        onPressed: () => _parts(context, state),
                      ),
                      GuideTarget(
                        GuideId.player,
                        0,
                        child: PlayerControls(state),
                      ),
                      _Options(state),
                      if (state.issue != null) _Issue(state),
                      if (state.status == PlayerStatus.complete)
                        Text(
                          context.junior
                              ? l.libraryWellDone
                              : l.libraryFinished,
                          style: context.heading(18, color: context.accent),
                        ),
                      const SizedBox(height: 12),
                      ReadingButton(
                        l.libraryReadAlong,
                        Icons.auto_stories_outlined,
                        onPressed: () =>
                            readItem(context, item, part: state.part!.number),
                      ),
                      if (item.edition?.persian != null &&
                          state.part?.persian == null)
                        Padding(
                          padding: const EdgeInsets.only(top: 18),
                          child: _MoreLanguages(item),
                        ),
                    ],
                  );
                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: edge,
                      vertical: 14,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: math.max(0, box.maxHeight - 28),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: wide ? 980 : 510,
                          ),
                          child: wide
                              ? Row(
                                  children: [
                                    art,
                                    const SizedBox(width: 46),
                                    Expanded(child: controls),
                                  ],
                                )
                              : Column(
                                  children: [
                                    art,
                                    const SizedBox(height: 21),
                                    controls,
                                  ],
                                ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _parts(BuildContext context, PlaybackState state) async {
    final item = state.title!.item;
    final l = context.l10n;
    final options = state.title!.parts;
    final choice = await _pick<int>(
      context,
      item.story == null ? l.booksChapters : l.librarySections,
      [
        for (final p in options.indexed)
          (p.$1, p.$2.title ?? context.partLabel(item, p.$2.number)),
      ],
      selected: state.index,
    );
    final player = sl<PlaybackCubit>();
    if (choice != null && player.state.title == state.title) {
      await player.select(choice);
    }
  }
}

class _MoreLanguages extends StatelessWidget {
  const _MoreLanguages(this.item);
  final LibraryItem item;
  @override
  Widget build(BuildContext context) => BlocBuilder<LibraryCubit, LibraryState>(
    bloc: sl<LibraryCubit>(),
    builder: (context, shelf) {
      final saved = shelf.find(item.uid) ?? item;
      if (!saved.hasPersian) return TransferPanel(saved, translationOnly: true);
      final labels = context.l10n;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (mode, name) in [
            (NarrationMode.bilingual, labels.libraryDualVoice),
            (NarrationMode.persianFirst, labels.libraryPersianFirst),
            (NarrationMode.persian, labels.libraryPersian),
          ])
            ReadingButton(
              name,
              Icons.translate_rounded,
              onPressed: () async {
                final player = sl<PlaybackCubit>();
                try {
                  final current = await sl<ListeningCatalog>().load(saved);
                  if (!context.mounted || player.state.uid != item.uid) return;
                  await player.open(
                    current,
                    part: player.state.part?.number,
                    mode: mode,
                  );
                } catch (_) {
                  if (context.mounted) {
                    context.notice(labels.libraryTranslationFailed);
                  }
                }
              },
            ),
        ],
      );
    },
  );
}

class _Issue extends StatelessWidget {
  const _Issue(this.state);
  final PlaybackState state;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings =
        state.speaking ||
        state.issue == PlaybackIssue.noPersian ||
        state.issue == PlaybackIssue.noEnglish;
    final message = switch (state.issue!) {
      PlaybackIssue.recording ||
      PlaybackIssue.unavailable => l.libraryAudioError,
      PlaybackIssue.storage => l.libraryStorageError,
      PlaybackIssue.disabled => l.libraryDisabled,
      PlaybackIssue.noVoice => switch (state.mode) {
        NarrationMode.persian => l.libraryPersianUnavailable,
        NarrationMode.english => l.libraryEnglishUnavailable,
        _ => l.libraryVoiceMissing,
      },
      PlaybackIssue.voice => l.libraryVoiceFailed,
      PlaybackIssue.noEnglish => l.libraryEnglishUnavailable,
      PlaybackIssue.noPersian => l.libraryPersianUnavailable,
      PlaybackIssue.noPair => l.libraryPairUnavailable,
    };
    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          Text(
            message,
            style: context.bodyCopy(15, context.ink),
            textAlign: TextAlign.center,
          ),
          if (state.issue != PlaybackIssue.storage &&
              state.issue != PlaybackIssue.noPair)
            TextButton.icon(
              icon: const Icon(Icons.record_voice_over_outlined),
              style: TextButton.styleFrom(foregroundColor: context.accent),
              label: Text(settings ? l.librarySettings : l.storyUseTts),
              onPressed: () => settings
                  ? showReaderSettings(context)
                  : sl<PlaybackCubit>().switchMode(NarrationMode.english),
            ),
        ],
      ),
    );
  }
}

class _Options extends StatelessWidget {
  const _Options(this.state);
  final PlaybackState state;

  @override
  Widget build(BuildContext context) {
    final player = sl<PlaybackCubit>();
    final l = context.l10n;
    final names = {
      NarrationMode.recording: l.libraryRecording,
      NarrationMode.english: l.libraryEnglish,
      NarrationMode.persian: l.libraryPersian,
      NarrationMode.bilingual: l.libraryDualVoice,
      NarrationMode.persianFirst: l.libraryPersianFirst,
    };
    final rate = '${state.rate}×';
    final alarm = state.sleepUntil == null
        ? null
        : TimeOfDay.fromDateTime(state.sleepUntil!).format(context);
    Widget option(
      String name,
      IconData icon,
      VoidCallback callback, {
      bool active = false,
    }) => TextButton.icon(
      onPressed: callback,
      icon: Icon(icon, size: 20),
      label: Text(name, textAlign: TextAlign.center),
      style: TextButton.styleFrom(
        minimumSize: Size(48, context.target),
        foregroundColor: active ? context.accent : context.ink,
        textStyle: context.bodyCopy(14, null, FontWeight.w800),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 7),
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          if (state.speaking && state.unitCount > 0)
            IconButton(
              tooltip: l.libraryRepeatSentence,
              onPressed: player.replaySentence,
              icon: const Icon(Icons.replay_rounded),
            ),
          StatefulBuilder(
            builder: (context, update) => IconButton(
              tooltip: l.libraryRepeatPart,
              isSelected: player.repeating,
              onPressed: () =>
                  update(() => player.repeatPart(!player.repeating)),
              selectedIcon: Icon(
                Icons.repeat_one_on_rounded,
                color: context.accent,
              ),
              icon: const Icon(Icons.repeat_one_rounded),
            ),
          ),
          IconButton(
            tooltip: l.storyStop,
            onPressed: player.dismiss,
            icon: const Icon(Icons.stop_rounded),
          ),
          if (!state.speaking || sl<VoiceProvider>().capabilities.rate)
            Tooltip(
              message: l.storyReadSpeed,
              child: option(rate, Icons.speed_rounded, () async {
                final value = await _pick<double>(context, l.storyReadSpeed, [
                  for (final x in [.5, .75, 1.0, 1.25, 1.5, 1.75, 2.0])
                    (x, '$x×'),
                ], selected: state.rate);
                if (value == null || player.state.uid != state.uid) return;
                await player.speed(value);
                if (!state.speaking) {
                  final prefs = sl<ReaderPreferencesCubit>();
                  try {
                    await prefs.update(
                      prefs.state.copyWith(recordingRate: value),
                    );
                  } catch (_) {
                    if (context.mounted) context.notice(l.libraryStorageError);
                  }
                }
              }),
            ),
          GuideTarget(
            GuideId.player,
            2,
            child: option(
              alarm ?? (state.sleepAtEnd ? l.libraryEndPart : l.libraryTimer),
              Icons.bedtime_outlined,
              () async {
                final value = await _pick<int>(context, l.libraryTimer, [
                  for (final n in [5, 10, 15, 30, 45, 60])
                    (n, l.libraryMinutes(n)),
                  (0, l.libraryEndPart),
                  if (state.hasTimer) (-1, l.libraryStopTimer),
                ]);
                if (value == null || player.state.uid != state.uid) return;
                if (value < 0) {
                  player.clearTimer();
                } else if (value == 0) {
                  player.sleepAtEnd();
                } else {
                  player.sleepAfter(Duration(minutes: value));
                }
              },
              active: state.hasTimer,
            ),
          ),
          IconButton(
            tooltip: l.libraryNewBookmark,
            color: context.ink,
            onPressed: () => addBookmark(context, player.checkpoint),
            icon: const Icon(Icons.bookmark_add_outlined),
          ),
          GuideTarget(
            GuideId.player,
            1,
            child: option(
              names[state.mode]!,
              state.speaking
                  ? Icons.record_voice_over_rounded
                  : Icons.graphic_eq_rounded,
              () async {
                final choice = await _pick<NarrationMode>(
                  context,
                  l.libraryNarration,
                  [
                    for (final entry in names.entries)
                      if (state.part!.supports(entry.key))
                        (entry.key, entry.value),
                  ],
                  selected: state.mode,
                );
                if (choice != null &&
                    choice != state.mode &&
                    player.state.uid == state.uid) {
                  await player.switchMode(choice);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

Future<T?> _pick<T>(
  BuildContext context,
  String title,
  List<(T, String)> values, {
  T? selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    backgroundColor: context.panel,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: ListView.builder(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
        itemCount: values.length + 1,
        itemBuilder: (_, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(title, style: context.heading(20)),
            );
          }
          final (value, name) = values[index - 1];
          return ListTile(
            contentPadding: EdgeInsets.zero,
            selected: value == selected,
            trailing: value == selected
                ? Icon(Icons.check_circle_rounded, color: context.accent)
                : null,
            title: Text(
              name,
              style: context.bodyCopy(
                16,
                value == selected ? context.accent : context.ink,
              ),
            ),
            onTap: () => Navigator.of(ctx).pop(value),
          );
        },
      ),
    ),
  );
}
