import 'dart:async';

import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:lexicon_realms/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:lexicon_realms/features/vocabulary/domain/services/vocabulary_sync.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the installed offline vocabulary dataset (Openjam) and lets the
/// player check for a newer release on demand. Local-first: the current
/// dataset is always usable offline; updates only replace dictionary tables.
class VocabularyDataSection extends StatefulWidget {
  const VocabularyDataSection({super.key});

  @override
  State<VocabularyDataSection> createState() => _VocabularyDataSectionState();
}

class _VocabularyDataSectionState extends State<VocabularyDataSection> {
  DatasetInfo? _info;
  SyncStatus? _status;
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!sl.isRegistered<VocabularyRepository>()) return;
    try {
      final info = await sl<VocabularyRepository>().getDatasetInfo();
      SyncStatus? status;
      if (sl.isRegistered<VocabularySync>()) {
        status = await sl<VocabularySync>().getStatus();
      }
      if (!mounted) return;
      setState(() {
        _info = info;
        _status = status;
      });
    } catch (_) {
      // Keep the section hidden if the dataset cannot be inspected.
    }
  }

  Future<void> _checkForUpdates() async {
    if (_busy || !sl.isRegistered<VocabularySync>()) return;
    final l10n = context.l10n;
    final sync = sl<VocabularySync>();
    setState(() {
      _busy = true;
      _message = l10n.datasetUpdating;
    });
    try {
      final message = await _updateMessage(sync, l10n);
      if (mounted) setState(() => _message = message);
    } catch (_) {
      if (mounted) setState(() => _message = l10n.datasetUpdateFailed);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        await _load();
      }
    }
  }

  Future<String> _updateMessage(VocabularySync sync, AppLocalizations l10n) async {
    final check = await sync.checkForUpdate(force: true);
    if (!check.checked) {
      final status = await sync.getStatus();
      return status.code == VocabularySyncCode.offline
          ? l10n.datasetOffline
          : l10n.datasetUpdateFailed;
    }
    if (!check.updateAvailable) return l10n.datasetUpToDate;

    final outcome = await sync.syncIfNeeded(force: true);
    if (!outcome.success) {
      return outcome.code == VocabularySyncCode.offline
          ? l10n.datasetOffline
          : l10n.datasetUpdateFailed;
    }
    if (outcome.code != VocabularySyncCode.updated) return l10n.datasetUpToDate;
    return l10n.datasetUpdated(outcome.toVersion ?? check.remoteVersion);
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    if (info == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final status = _status;
    final lastSyncTime = (status?.lastSuccessAt ?? status?.lastAttemptAt)
        ?.toLocal();
    final lastSync = lastSyncTime != null
        ? '${lastSyncTime.year}-${lastSyncTime.month.toString().padLeft(2, '0')}-${lastSyncTime.day.toString().padLeft(2, '0')} '
              '${lastSyncTime.hour.toString().padLeft(2, '0')}:${lastSyncTime.minute.toString().padLeft(2, '0')}'
        : l10n.neverSynced;
    final canUpdate = sl.isRegistered<VocabularySync>();
    final palette = context.worldPalette;
    return Material(
      color: palette.bgElevated.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.storage_rounded, color: palette.accent, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.vocabularyData,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 32, top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.datasetVersionLabel(info.datasetVersion)} • ${l10n.wordsAvailable(info.wordCount)}',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.lastSyncLabel(lastSync),
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 11,
                      color: palette.textMuted,
                    ),
                  ),
                  if (_message != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _message!,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        color: palette.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  if (canUpdate) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: _busy ? null : _checkForUpdates,
                        icon: _busy
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.sync_rounded, size: 16),
                        label: Text(
                          l10n.checkForUpdates,
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
