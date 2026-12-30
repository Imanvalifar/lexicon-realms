import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/library_item.dart';
import '../cubit/playback_cubit.dart';
import '../cubit/playback_state.dart';
import '../library_actions.dart';
import 'edition_cover.dart';
import 'reading_theme.dart';

class LibraryMiniPlayer extends StatelessWidget {
  const LibraryMiniPlayer({this.safeArea = true, super.key});
  final bool safeArea;
  @override
  Widget build(BuildContext context) {
    if (!sl.isRegistered<PlaybackCubit>()) return const SizedBox.shrink();
    final player = sl<PlaybackCubit>();
    return ReadingTheme(
      child: BlocBuilder<PlaybackCubit, PlaybackState>(
        bloc: player,
        buildWhen: (a, b) =>
            a.uid != b.uid ||
            a.index != b.index ||
            a.status != b.status ||
            a.issue != b.issue ||
            a.unit != b.unit ||
            a.mode != b.mode,
        builder: (context, state) {
          final item = state.title?.item;
          if (item == null) return const SizedBox.shrink();
          if (!context.worldPalette.mode.isAdult &&
              !const CatalogPolicy(children: true).permits(item)) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (player.state.uid == item.uid) unawaited(player.dismiss());
            });
            return const SizedBox.shrink();
          }
          final l = context.l10n;
          final playing = state.playing || state.busy;
          return Material(
            color: context.panel,
            child: SafeArea(
              top: false,
              bottom: safeArea,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ValueListenableBuilder<int>(
                    valueListenable: player.positionMs,
                    builder: (context, _, _) {
                      if (player.checkpoint == null) {
                        return const SizedBox.shrink();
                      }
                      final total = player.totalMs;
                      final progress = total == 0
                          ? item.fraction(player.checkpoint!)
                          : (player.elapsedMs / total).clamp(0.0, 1.0);
                      return LinearProgressIndicator(
                        value: state.busy ? null : progress,
                        semanticsLabel: l.librarySeek,
                        color: context.accent,
                        backgroundColor: context.ink.withValues(alpha: .08),
                        minHeight: 2,
                      );
                    },
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 920),
                    child: Row(
                      children: [
                        Expanded(
                          child: GuideTarget(
                            GuideId.mini,
                            0,
                            child: Semantics(
                              label: l.libraryExpand,
                              button: true,
                              child: InkWell(
                                onTap: () => showPlayer(context),
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.fromSTEB(
                                    15,
                                    9,
                                    5,
                                    9,
                                  ),
                                  child: Row(
                                    children: [
                                      EditionCover(item, width: 37),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.title,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              textDirection: TextDirection.ltr,
                                              style: context.bodyCopy(
                                                15,
                                                context.ink,
                                                FontWeight.w900,
                                              ),
                                            ),
                                            _PositionLabel(player, state),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        GuideButton(GuideId.mini, ready: !state.busy),
                        IconButton(
                          tooltip: playing ? l.libraryPause : l.libraryPlay,
                          onPressed: player.toggle,
                          color: context.ink,
                          icon: Icon(
                            playing
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 31,
                          ),
                        ),
                        IconButton(
                          tooltip: l.libraryClose,
                          onPressed: player.dismiss,
                          color: context.muted,
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PositionLabel extends StatelessWidget {
  const _PositionLabel(this.player, this.state);
  final PlaybackCubit player;
  final PlaybackState state;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final part = context.partLabel(state.title!.item, state.part!.number);
    final message = switch (state.issue) {
      PlaybackIssue.noVoice => l.libraryVoiceMissing,
      PlaybackIssue.voice => l.libraryVoiceFailed,
      PlaybackIssue.disabled => l.libraryDisabled,
      PlaybackIssue.noPersian => l.libraryPersianUnavailable,
      PlaybackIssue.noEnglish => l.libraryEnglishUnavailable,
      PlaybackIssue.noPair => l.libraryPairUnavailable,
      null => null,
      _ => l.storyRetry,
    };
    Widget label(String text) => Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: context.bodyCopy(13, context.accent),
    );
    if (state.busy) {
      return label(state.playing ? l.libraryBuffering : l.libraryPreparing);
    }
    if (message != null) return label(message);
    if (state.status == PlayerStatus.complete) return label(l.libraryFinished);
    if (state.speaking) {
      return label(
        state.unitCount == 0
            ? part
            : '$part · ${l.librarySentence(state.unit + 1)}',
      );
    }
    final total = player.totalMs;
    if (total <= 0) return label(part);
    return ValueListenableBuilder<int>(
      valueListenable: player.positionMs,
      builder: (context, _, _) => label(
        '$part · \u2066${clockLabel(player.elapsedMs)} / ${clockLabel(total)}\u2069',
      ),
    );
  }
}
