import 'dart:async';

import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/library/data/edition_store.dart';
import 'package:lexicon_realms/features/library/domain/library_item.dart';
import 'package:lexicon_realms/features/library/domain/reader_preferences.dart';
import 'package:lexicon_realms/features/library/domain/reading_position.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/library_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_state.dart';
import 'package:lexicon_realms/features/library/presentation/library_actions.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/mini_player.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reader_tools.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reading_theme.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/transfer_panel.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/story_reader_cubit.dart';
import '../cubit/story_reader_state.dart';
import '../widgets/story_attribution_footer.dart';
import '../widgets/story_legend_bar.dart';
import '../widgets/story_narration_bar.dart';
import '../widgets/story_paragraph_view.dart';

final class StoryReaderPage extends StatefulWidget {
  const StoryReaderPage({
    super.key,
    required this.storyUid,
    this.item,
    this.initial,
  });
  final String storyUid;
  final LibraryItem? item;
  final ReadingPosition? initial;
  @override
  State<StoryReaderPage> createState() => _StoryReaderPageState();
}

class _StoryReaderPageState extends State<StoryReaderPage> with ReadingCursor {
  late final _cubit = sl<StoryReaderCubit>();
  final _sections = <GlobalKey>[];
  StreamSubscription<LibraryState>? _downloads;
  StreamSubscription<PlaybackState>? _playback;
  List<String>? _persian;
  bool _follow = true;
  bool _ready = false;
  bool _fetching = false;
  int? _lastPart;
  late LibraryItem? _item = widget.item;
  @override
  LibraryItem? get currentItem => _item;
  @override
  void initState() {
    super.initState();
    unawaited(_cubit.loadStory(widget.storyUid));
    if (widget.item == null) return;
    if (_item!.hasPersian) unawaited(_translation());
    _downloads = sl<LibraryCubit>().stream.listen((s) {
      final fresh = s.find(widget.storyUid);
      if (!mounted || fresh == null) return;
      _item = fresh;
      if (fresh.hasPersian && _persian == null) unawaited(_translation());
    });
    _playback = sl<PlaybackCubit>().stream.listen((s) {
      if (!mounted || !_ready || s.uid != widget.storyUid || !s.playing) return;
      final part = s.part!.number;
      if (part == _lastPart) return;
      _lastPart = part;
      if (_follow) _reveal(part);
    });
  }

  Future<void> _translation() async {
    if (_fetching) return;
    _fetching = true;
    try {
      final text = await sl<EditionStore>().translation(_item!.edition!);
      if (mounted) setState(() => _persian = text);
    } catch (_) {
      if (mounted) context.notice(context.l10n.libraryTranslationFailed);
    } finally {
      _fetching = false;
    }
  }

  void _reveal(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final anchor = _sections.elementAtOrNull(index)?.currentContext;
      if (anchor != null) {
        Scrollable.ensureVisible(
          anchor,
          alignment: .12,
          duration: context.motion,
        );
      }
    });
  }

  (double, double)? _bounds(int index) {
    final box = _sections
        .elementAtOrNull(index)
        ?.currentContext
        ?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return (
      RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset,
      box.size.height,
    );
  }

  @override
  ReadingPosition? currentPosition() {
    if (!_ready || !scroll.hasClients) return null;
    final offset = scroll.offset;
    var index = 0;
    var fraction = 0.0;
    for (var i = 0; i < _sections.length; i++) {
      final b = _bounds(i);
      if (b == null || b.$1 > offset + 1) break;
      index = i;
      if (b.$2 > 0) fraction = ((offset - b.$1) / b.$2).clamp(0, 1);
    }
    return ReadingPosition(
      uid: widget.storyUid,
      activity: Activity.read,
      part: index,
      scroll: fraction,
    );
  }

  @override
  void restore(ReadingPosition mark) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      final b = _bounds(mark.part);
      if (b != null) {
        scroll.jumpTo(
          (b.$1 + mark.scroll * b.$2).clamp(0, scroll.position.maxScrollExtent),
        );
      }
      setState(() => _ready = true);
      trackCursor();
    });
  }

  void _loaded(BuildContext context, StoryReaderState state) {
    if (state.audioNotice != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.storyAudioFailedNotice)),
      );
      _cubit.clearAudioNotice();
    }
    if (state.loading || _sections.isNotEmpty || state.sections.isEmpty) return;
    _sections.addAll(List.generate(state.sections.length, (_) => GlobalKey()));
    if (widget.initial != null) {
      restore(widget.initial!);
    } else {
      setState(() => _ready = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) trackCursor();
      });
    }
  }

  void _listen({int? part}) {
    final item = _item;
    if (item == null) return;
    final mode = _persian == null
        ? ReadingMode.english
        : context.reader.language;
    final narration = switch (mode) {
      ReadingMode.bilingual =>
        context.reader.persianFirst
            ? NarrationMode.persianFirst
            : NarrationMode.bilingual,
      ReadingMode.persian => NarrationMode.persian,
      ReadingMode.english =>
        item.canRecord ? NarrationMode.recording : NarrationMode.english,
    };
    _follow = true;
    _lastPart = null;
    listenItem(
      context,
      item,
      part: part ?? currentPosition()?.part ?? 0,
      mode: narration,
      expand: false,
      onlyThisPart: part != null,
    );
  }

  @override
  void dispose() {
    unawaited(_downloads?.cancel());
    unawaited(_playback?.cancel());
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final item = _item;
    final mode = _persian == null
        ? ReadingMode.english
        : context.reader.language;
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: context.paper,
        appBar: readerBar(ready: _ready, onListen: _listen),
        bottomNavigationBar: const LibraryMiniPlayer(),
        body: SafeArea(
          top: false,
          child: BlocConsumer<StoryReaderCubit, StoryReaderState>(
            listener: _loaded,
            buildWhen: (a, b) =>
                a.loading != b.loading ||
                a.sections != b.sections ||
                a.error != b.error,
            builder: (context, state) {
              if (state.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state.error != null || state.sections.isEmpty) {
                return Center(child: Text(l.libraryUnavailableItem));
              }
              final title = item?.title ?? state.summary!.title;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 790),
                  child: NotificationListener<ScrollStartNotification>(
                    onNotification: (event) {
                      if (event.dragDetails != null &&
                          _lastPart != null &&
                          _follow) {
                        setState(() => _follow = false);
                      }
                      return false;
                    },
                    child: ListView(
                      controller: scroll,
                      padding: const EdgeInsets.fromLTRB(22, 12, 22, 34),
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              title,
                              style: context.heading(27),
                              textDirection: TextDirection.ltr,
                            ),
                            if (item == null || item.author.isNotEmpty)
                              Text(
                                item?.author ?? state.summary!.author,
                                style: context.bodyCopy(16),
                                textDirection: TextDirection.ltr,
                              ),
                            if (item != null) ...[
                              const SizedBox(height: 12),
                              if (item.edition?.persian != null) ...[
                                const StoryNarrationBar(),
                                if (_persian == null &&
                                    context.reader.language !=
                                        ReadingMode.english)
                                  TransferPanel(item, translationOnly: true),
                              ] else
                                Text(
                                  l.libraryNoTranslation,
                                  style: context.bodyCopy(14),
                                ),
                              if (mode != ReadingMode.persian)
                                Text(
                                  l.libraryWordHint,
                                  style: context.bodyCopy(14),
                                ),
                              if (context.reader.highlightWords &&
                                  mode != ReadingMode.persian)
                                const StoryLegendBar(),
                              if (!_follow)
                                ReadingButton(
                                  l.libraryFollow,
                                  Icons.my_location_rounded,
                                  onPressed: () {
                                    setState(() => _follow = true);
                                    if (_lastPart != null) _reveal(_lastPart!);
                                  },
                                ),
                            ],
                            for (final (i, ts) in state.sections.indexed)
                              GuideTarget.when(
                                i == 0 && mode != ReadingMode.persian,
                                GuideId.reader,
                                0,
                                child: StoryParagraphView(
                                  key: _sections[i],
                                  tokenized: ts,
                                  item: item,
                                  mode: mode,
                                  persian: _persian?.elementAtOrNull(i),
                                  onPlay: () => item == null
                                      ? _cubit.playSection(i)
                                      : _listen(part: i),
                                ),
                              ),
                            if (item != null) StoryAttributionFooter(item),
                            if (item != null)
                              ReadingButton(
                                l.libraryFinish,
                                Icons.check_rounded,
                                primary: true,
                                onPressed: finish,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
