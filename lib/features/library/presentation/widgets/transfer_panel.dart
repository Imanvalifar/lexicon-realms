import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/library_item.dart';
import '../cubit/download_cubit.dart';
import '../cubit/library_cubit.dart';
import '../cubit/playback_cubit.dart';
import 'reading_theme.dart';

Future<void> removeDownloads(
  BuildContext context,
  List<LibraryItem> items,
) async {
  final labels = context.l10n;
  final confirm = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(
        items.length > 1 ? labels.libraryRemoveAll : labels.libraryRemoveTitle,
      ),
      content: Text(labels.libraryRemoveHint),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog),
          child: Text(labels.libraryCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(labels.libraryRemove),
        ),
      ],
    ),
  );
  if (confirm != true || !context.mounted) return;
  final player = sl<PlaybackCubit>();
  final downloads = sl<DownloadCubit>();
  var failed = false;
  for (final item in items) {
    if (player.state.uid == item.uid) await player.dismiss();
    if (!await downloads.start(item, DownloadKind.remove)) failed = true;
  }
  await sl<LibraryCubit>().refreshLocal();
  if (failed && context.mounted) context.notice(labels.libraryRemoveFailed);
}

class TransferPanel extends StatelessWidget {
  const TransferPanel(
    this.item, {
    this.statusOnly = false,
    this.translationOnly = false,
    super.key,
  });
  final LibraryItem item;
  final bool statusOnly;
  final bool translationOnly;

  @override
  Widget build(
    BuildContext context,
  ) => BlocSelector<DownloadCubit, Map<String, Transfer>, Transfer?>(
    bloc: sl<DownloadCubit>(),
    selector: (entries) => entries[item.uid],
    builder: (context, t) {
      final labels = context.l10n;
      final downloads = sl<DownloadCubit>();
      final busy = t?.busy == true;
      final failed = t?.retryable == true;
      ReadingButton download(DownloadKind type, String label, IconData icon) =>
          ReadingButton(
            label,
            icon,
            onPressed: () => unawaited(downloads.start(item, type)),
          );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (t != null && (busy || failed)) ...[
            if (busy)
              LinearProgressIndicator(
                semanticsLabel: labels.storyDownload,
                value: t.progress,
                backgroundColor: context.panel,
                color: context.accent,
              ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(
                  failed
                      ? (t.status == TransferStatus.cancelled
                            ? labels.libraryCancelled
                            : t.kind == DownloadKind.remove
                            ? labels.libraryRemoveFailed
                            : labels.storyDownloadFailed)
                      : t.status == TransferStatus.cancelling
                      ? labels.libraryCancelling
                      : [
                          if (t.progress != null)
                            '${(t.progress! * 100).round()}%',
                          if (t.bytes > 0) fileSize(t.bytes),
                          if (t.total != null) '/ ${fileSize(t.total!)}',
                        ].join(' '),
                  style: context.bodyCopy(
                    14,
                    failed ? context.accent : context.ink,
                  ),
                ),
                if (t.status == TransferStatus.running &&
                    t.kind != DownloadKind.remove)
                  TextButton(
                    onPressed: () => downloads.cancel(t),
                    child: Text(
                      labels.libraryCancel,
                      style: context.bodyCopy(15, context.accent),
                    ),
                  ),
                if (failed)
                  TextButton.icon(
                    onPressed: () => downloads.retry(t),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(labels.retry),
                    style: TextButton.styleFrom(
                      foregroundColor: context.accent,
                    ),
                  ),
              ],
            ),
          ],
          if (!statusOnly && !busy) ...[
            Wrap(
              spacing: 8,
              runSpacing: 9,
              children: [
                if (!translationOnly && !item.savedText && !item.included)
                  download(
                    DownloadKind.text,
                    [
                      labels.libraryDownloadText,
                      if (item.edition != null)
                        fileSize(item.edition!.english.bytes),
                    ].join(' · '),
                    Icons.download_rounded,
                  ),
                if (!translationOnly && item.canRecord && !item.savedAudio)
                  download(
                    DownloadKind.recording,
                    '${labels.storyDownloadAudio} · ${fileSize(item.audioBytes)}',
                    Icons.headphones_rounded,
                  ),
                if (!item.hasPersian && item.edition?.persian != null)
                  download(
                    DownloadKind.persian,
                    '${labels.libraryDownloadPersian} · ${fileSize(item.edition!.persian!.bytes)}',
                    Icons.translate_rounded,
                  ),
              ],
            ),
            if (!translationOnly && item.downloaded)
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(
                    [
                      if (item.included)
                        labels.libraryIncluded
                      else ...[
                        if (item.savedText) labels.librarySaved,
                        if (item.hasPersian) labels.libraryPersian,
                        if (item.savedAudio) labels.libraryOfflineAudio,
                        if (item.storedBytes > 0) fileSize(item.storedBytes),
                      ],
                    ].join(' · '),
                    style: context.bodyCopy(14),
                  ),
                  TextButton.icon(
                    onPressed: () => removeDownloads(context, [item]),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: Text(labels.libraryRemove),
                    style: TextButton.styleFrom(
                      foregroundColor: context.accent,
                    ),
                  ),
                ],
              ),
          ],
        ],
      );
    },
  );
}
