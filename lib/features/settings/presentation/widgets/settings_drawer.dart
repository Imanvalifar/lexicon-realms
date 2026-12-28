import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/environment/environment_quality.dart';
import 'package:lexicon_realms/features/billing/presentation/pages/store_page.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/settings/presentation/widgets/parental_gate_dialog.dart';
import 'package:lexicon_realms/features/vocabulary/data/services/vocabulary_sync_service.dart';
import 'package:lexicon_realms/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:lexicon_realms/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the app settings as a side drawer on the scaffold that owns [context].
void openAppSettingsDrawer(BuildContext context) {
  final scaffold = Scaffold.maybeOf(context);
  if (scaffold != null && scaffold.hasEndDrawer) {
    scaffold.openEndDrawer();
  }
}

/// End drawer with every app preference. Player identity (name, hero, account)
/// lives in the profile sheet, not here.
class SettingsDrawer extends StatelessWidget {
  const SettingsDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final settings = context.watch<SettingsCubit>().state;
    final settingsCubit = context.read<SettingsCubit>();
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Drawer(
      width: screenWidth < 460 ? screenWidth * 0.88 : 400,
      backgroundColor: palette.bgSurface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.horizontal(
          start: Radius.circular(26),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 8, 10),
              child: Row(
                children: [
                  Icon(Icons.tune_rounded, color: palette.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.l10n.settings,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: palette.borderSubtle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  _WorldModePicker(
                    value: settings.worldMode,
                    onChanged: (mode) =>
                        unawaited(requestWorldModeChange(context, mode)),
                  ),
                  const SizedBox(height: 10),
                  _ThemeBrightnessPicker(
                    isDark: settings.darkMode,
                    onChanged: settingsCubit.setDarkMode,
                  ),
                  const SizedBox(height: 10),
                  _QualityPicker(
                    value: settings.environmentQuality,
                    onChanged: settingsCubit.setEnvironmentQuality,
                  ),
                  const SizedBox(height: 10),
                  _SettingsTile(
                    icon: Icons.school_rounded,
                    iconColor: palette.gold,
                    title: 'English Level: ${settings.userCefrLevel}',
                    subtitle: 'Tap to retake placement exam',
                    onTap: () {
                      Navigator.of(context).pop();
                      settingsCubit.reopenPlacement();
                    },
                  ),
                  const SizedBox(height: 10),
                  _LanguagePicker(
                    value: settings.localeCode,
                    onChanged: settingsCubit.setLocale,
                  ),
                  const SizedBox(height: 10),
                  _SettingsTile(
                    icon: Icons.shopping_bag_outlined,
                    iconColor: palette.gold,
                    title: context.l10n.storeOpen,
                    subtitle: context.l10n.storeOpenSub,
                    onTap: () {
                      final navigator = Navigator.of(context);
                      navigator.pop();
                      showStorePage(navigator.context);
                    },
                  ),
                  const SizedBox(height: 12),
                  _SettingSwitch(
                    icon: Icons.volume_up_rounded,
                    title: context.l10n.soundEffects,
                    subtitle: context.l10n.soundEffectsSub,
                    value: settings.sfxEnabled,
                    onChanged: (_) => settingsCubit.toggleSfx(),
                  ),
                  _SettingSwitch(
                    icon: Icons.music_note_rounded,
                    title: context.l10n.backgroundMusic,
                    subtitle: context.l10n.backgroundMusicSub,
                    value: settings.musicEnabled,
                    onChanged: (_) => settingsCubit.toggleMusic(),
                  ),
                  _SettingSwitch(
                    icon: Icons.record_voice_over_rounded,
                    title: context.l10n.pronunciationTts,
                    subtitle: context.l10n.pronunciationTtsSub,
                    value: settings.ttsEnabled,
                    onChanged: (_) => settingsCubit.toggleTts(),
                  ),
                  _SettingSwitch(
                    icon: Icons.translate_rounded,
                    title: context.l10n.persianHints,
                    subtitle: context.l10n.persianHintsSub,
                    value: settings.persianHintsEnabled,
                    onChanged: (_) => settingsCubit.togglePersianHints(),
                  ),
                  const SizedBox(height: 4),
                  const _VocabularyDataSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QualityPicker extends StatelessWidget {
  const _QualityPicker({required this.value, required this.onChanged});
  final EnvironmentQuality value;
  final ValueChanged<EnvironmentQuality> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final labels = context.l10n;
    String label(EnvironmentQuality quality) => switch (quality) {
      EnvironmentQuality.automatic => labels.qualityAutomatic,
      EnvironmentQuality.low => labels.qualityLow,
      EnvironmentQuality.medium => labels.qualityMedium,
      EnvironmentQuality.high => labels.qualityHigh,
      EnvironmentQuality.ultra => labels.qualityUltra,
    };
    return DropdownButtonFormField<EnvironmentQuality>(
      key: ValueKey(value),
      initialValue: value,
      dropdownColor: palette.bgElevated,
      isExpanded: true,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: palette.textPrimary,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: palette.bgElevated,
        labelText: labels.environmentQuality,
        labelStyle: TextStyle(color: palette.textSecondary),
        prefixIcon: Icon(Icons.landscape_rounded, color: palette.accent),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
      ),
      items: [
        for (final item in EnvironmentQuality.values)
          DropdownMenuItem(value: item, child: Text(label(item))),
      ],
      onChanged: (item) { if (item != null) onChanged(item); },
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Material(
      color: palette.bgElevated.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(icon, color: iconColor),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
            color: palette.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 12,
            color: palette.textSecondary,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        onTap: onTap,
      ),
    );
  }
}

class _WorldModePicker extends StatelessWidget {
  const _WorldModePicker({required this.value, required this.onChanged});

  final WorldMode value;
  final ValueChanged<WorldMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Material(
      color: palette.bgElevated.withValues(alpha: 0.8),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  value.isAdult ? Icons.shield_rounded : Icons.pets_rounded,
                  color: palette.accent,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  'World Theme',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: palette.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SegmentedButton<WorldMode>(
              segments: const [
                ButtonSegment(
                  value: WorldMode.adult,
                  icon: Icon(Icons.shield_rounded, size: 16),
                  label: Text('Citadel'),
                ),
                ButtonSegment(
                  value: WorldMode.children,
                  icon: Icon(Icons.pets_rounded, size: 16),
                  label: Text('Kingdom'),
                ),
              ],
              selected: {value},
              onSelectionChanged: (s) => onChanged(s.first),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dark / Light appearance toggle that works for BOTH worlds independently
/// of the selected world theme.
class _ThemeBrightnessPicker extends StatelessWidget {
  const _ThemeBrightnessPicker({
    required this.isDark,
    required this.onChanged,
  });

  final bool isDark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Material(
      color: palette.bgElevated.withValues(alpha: 0.8),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  isDark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  color: palette.accent,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  'Appearance',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: palette.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.dark_mode_rounded, size: 16),
                  label: Text('Dark'),
                ),
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.light_mode_rounded, size: 16),
                  label: Text('Light'),
                ),
              ],
              selected: {isDark},
              onSelectionChanged: (s) => onChanged(s.first),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.worldPalette;
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.language_rounded, color: palette.accent, size: 22),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            l10n.language,
            maxLines: 2,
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
    );

    return Material(
      color: palette.bgElevated.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Stack the picker under the label when the drawer is narrow so
            // neither the label nor the segmented buttons overflow.
            final stacked = constraints.maxWidth < 360;
            final picker = SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'en',
                  label: Text(
                    l10n.languageEnglish,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ButtonSegment(
                  value: 'fa',
                  label: Text(
                    l10n.languagePersian,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              selected: {value},
              onSelectionChanged: (s) => onChanged(s.first),
              showSelectedIcon: false,
              expandedInsets: stacked ? EdgeInsets.zero : null,
              style: const ButtonStyle(
                visualDensity: VisualDensity.compact,
                side: WidgetStatePropertyAll(BorderSide.none),
              ),
            );

            if (stacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [label, const SizedBox(height: 10), picker],
              );
            }

            return Row(
              children: [
                Expanded(child: label),
                const SizedBox(width: 10),
                picker,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: palette.bgElevated.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: SwitchListTile(
          value: value,
          onChanged: onChanged,
          activeThumbColor: palette.accent,
          activeTrackColor: palette.accent.withValues(alpha: 0.35),
          secondary: Icon(
            icon,
            color: value ? palette.accent : palette.textMuted,
          ),
          title: Text(
            title,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: palette.textPrimary,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              color: palette.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows the installed offline vocabulary dataset (Openjam) and lets the
/// player check for a newer release on demand. Local-first: the current
/// dataset is always usable offline; updates only replace dictionary tables.
class _VocabularyDataSection extends StatefulWidget {
  const _VocabularyDataSection();

  @override
  State<_VocabularyDataSection> createState() => _VocabularyDataSectionState();
}

class _VocabularyDataSectionState extends State<_VocabularyDataSection> {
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
      if (sl.isRegistered<VocabularySyncService>()) {
        status = await sl<VocabularySyncService>().getStatus();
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
    if (_busy || !sl.isRegistered<VocabularySyncService>()) return;
    final l10n = context.l10n;
    final sync = sl<VocabularySyncService>();
    setState(() {
      _busy = true;
      _message = l10n.datasetUpdating;
    });
    try {
      final check = await sync.checkForUpdate(force: true);
      if (!check.checked) {
        final status = (await sync.getStatus()).status;
        if (!mounted) return;
        setState(
          () => _message = status == 'offline'
              ? l10n.datasetOffline
              : l10n.datasetUpdateFailed,
        );
      } else if (!check.updateAvailable) {
        if (!mounted) return;
        setState(() => _message = l10n.datasetUpToDate);
      } else {
        final outcome = await sync.syncIfNeeded(force: true);
        if (!mounted) return;
        setState(() {
          if (outcome.success && outcome.status == 'updated') {
            _message = l10n.datasetUpdated(
              outcome.toVersion ?? check.remoteVersion,
            );
          } else if (outcome.success) {
            _message = l10n.datasetUpToDate;
          } else if (outcome.status == 'offline') {
            _message = l10n.datasetOffline;
          } else {
            _message = l10n.datasetUpdateFailed;
          }
        });
      }
    } catch (_) {
      if (mounted) setState(() => _message = l10n.datasetUpdateFailed);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        await _load();
      }
    }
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
    final canUpdate = sl.isRegistered<VocabularySyncService>();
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
                Icon(
                  Icons.storage_rounded,
                  color: palette.accent,
                  size: 22,
                ),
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
