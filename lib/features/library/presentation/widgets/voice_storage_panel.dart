import 'package:lexicon_realms/core/services/tts/voice_storage.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'reading_theme.dart';

class VoiceStoragePanel extends StatelessWidget {
  const VoiceStoragePanel(
    this.storage, {
    required this.stop,
    required this.refresh,
    super.key,
  });
  final VoiceStorage storage;
  final Future<void> Function() stop;
  final Future<void> Function() refresh;

  static String _size(int bytes) =>
      '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MiB';

  Future<void> _change(
    BuildContext context,
    Future<void> Function() change, {
    bool voices = false,
  }) async {
    try {
      if (voices) await stop();
      await change();
      if (context.mounted && voices) await refresh();
    } catch (_) {
      if (context.mounted) context.notice(context.l10n.libraryStorageError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListenableBuilder(
      listenable: storage,
      builder: (context, child) {
        final busy = storage.packs.any(
          (item) => item.status == PackStatus.installing,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            Text(l.voicePacks, style: context.heading(17)),
            if (storage.packs.any((p) => p.status != PackStatus.installed))
              Text(l.voicePackHint, style: context.bodyCopy(14)),
            for (final item in storage.packs) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: context.bodyCopy(15, context.ink, FontWeight.w800),
                      textAlign: Directionality.of(context) == TextDirection.rtl
                          ? TextAlign.right
                          : TextAlign.left,
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                  if (item.status == PackStatus.installed)
                    Icon(
                      Icons.offline_pin_rounded,
                      color: context.accent,
                      semanticLabel: l.librarySaved,
                    ),
                ],
              ),
              Text(
                item.status == PackStatus.installed
                    ? '${item.version} · ${_size(item.installedBytes)} ${l.voiceOnDisk}'
                    : '${item.version} · ${_size(item.bytes)}',
                style: context.bodyCopy(14),
              ),
              const SizedBox(height: 6),
              if (item.status == PackStatus.installing) ...[
                LinearProgressIndicator(
                  value: item.received < item.bytes
                      ? item.received / item.bytes
                      : null,
                  semanticsLabel: item.title,
                ),
                Text(
                  '${fileSize(item.received)} / ${fileSize(item.bytes)}',
                  style: context.bodyCopy(14),
                ),
                ReadingButton(
                  l.voicePauseDownload,
                  Icons.close_rounded,
                  onPressed: () => storage.cancel(item.id),
                ),
              ] else if (item.status != PackStatus.installed) ...[
                if (item.status == PackStatus.lowSpace)
                  Text(l.libraryStorageError, style: context.bodyCopy(14)),
                if (item.status == PackStatus.damaged ||
                    item.status == PackStatus.failed)
                  Text(l.voicePackFailed, style: context.bodyCopy(14)),
                ReadingButton(
                  switch (item.status) {
                    PackStatus.interrupted => l.voiceResume,
                    PackStatus.available => l.voiceInstall,
                    _ => l.retry,
                  },
                  Icons.save_alt_rounded,
                  onPressed: busy
                      ? null
                      : () => _change(
                          context,
                          () => storage.install(item.id),
                          voices: true,
                        ),
                ),
                if (item.status == PackStatus.interrupted ||
                    item.status == PackStatus.damaged ||
                    item.status == PackStatus.failed)
                  TextButton.icon(
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: Text(l.voiceDiscard),
                    onPressed: busy
                        ? null
                        : () => _change(
                            context,
                            () => storage.remove(item.id),
                            voices: true,
                          ),
                    style: TextButton.styleFrom(
                      foregroundColor: context.accent,
                    ),
                  ),
              ],
            ],
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              iconColor: context.accent,
              collapsedIconColor: context.muted,
              title: Text(
                '${l.voiceCache} · \u2066${fileSize(storage.cachedBytes)}\u2069',
                style: context.bodyCopy(16, context.ink, FontWeight.w700),
              ),
              children: [
                Wrap(
                  spacing: 6,
                  children: [
                    for (final n in [0, 32, 64, 128, 256])
                      ReadingChoice(
                        n == 0 ? l.voiceCacheOff : '$n MiB',
                        selected: n == storage.limitMiB,
                        onTap: () =>
                            _change(context, () => storage.setLimit(n)),
                      ),
                  ],
                ),
                ReadingButton(
                  l.voiceClear,
                  Icons.cleaning_services_outlined,
                  onPressed: storage.cachedBytes == 0
                      ? null
                      : () => _change(context, storage.clearCache),
                ),
                for (final item in storage.packs.where(
                  (p) => p.status == PackStatus.installed,
                ))
                  TextButton.icon(
                    icon: const Icon(Icons.delete_outline),
                    label: Text('${l.libraryRemove} · ${item.title}'),
                    onPressed: busy
                        ? null
                        : () => _change(
                            context,
                            () => storage.remove(item.id),
                            voices: true,
                          ),
                    style: TextButton.styleFrom(
                      foregroundColor: context.accent,
                    ),
                  ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: 'Lexicon Realms',
                    ),
                    icon: const Icon(Icons.info_outline_rounded),
                    label: Text(l.libraryCredits),
                    style: TextButton.styleFrom(
                      foregroundColor: context.accent,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
