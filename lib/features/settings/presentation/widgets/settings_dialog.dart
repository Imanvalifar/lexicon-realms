import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/billing/presentation/pages/store_page.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/cloud_account_section.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/hero_part_views.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/vocabulary/data/services/vocabulary_sync_service.dart';
import 'package:lexicon_realms/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:lexicon_realms/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showAppSettingsDialog(BuildContext context) {
  final settingsCubit = context.read<SettingsCubit>();
  final progressionBloc = context.read<ProgressionBloc>();

  return showDialog<void>(
    context: context,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider<SettingsCubit>.value(value: settingsCubit),
        BlocProvider<ProgressionBloc>.value(value: progressionBloc),
      ],
      child: const SettingsDialog(),
    ),
  );
}

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({super.key});

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: context.read<ProgressionBloc>().state.profile.name,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final settingsCubit = context.read<SettingsCubit>();
    final progression = context.read<ProgressionBloc>();

    final palette = context.worldPalette;

    return AlertDialog(
      backgroundColor: palette.bgSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: Row(
        children: [
          Icon(Icons.tune_rounded, color: palette.accent),
          const SizedBox(width: 10),
          Text(
            context.l10n.settings,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.close_rounded, color: palette.textSecondary),
          ),
        ],
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                maxLength: 20,
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                ),
                decoration: InputDecoration(
                  labelText: context.l10n.heroName,
                  counterText: '',
                  filled: true,
                  fillColor: palette.bgElevated,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      Icons.check_rounded,
                      color: palette.success,
                    ),
                    onPressed: () {
                      progression.add(PlayerNameChanged(_nameController.text));
                      FocusScope.of(context).unfocus();
                    },
                  ),
                ),
                onSubmitted: (value) =>
                    progression.add(PlayerNameChanged(value)),
              ),
              const SizedBox(height: 12),
              const _HeroPicker(),
              const SizedBox(height: 12),
              _WorldModePicker(
                value: settings.worldMode,
                onChanged: settingsCubit.selectWorld,
              ),
              const SizedBox(height: 10),
              _ThemeBrightnessPicker(
                isDark: settings.darkMode,
                onChanged: settingsCubit.setDarkMode,
              ),
              const SizedBox(height: 10),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                tileColor: palette.bgElevated.withValues(alpha: 0.7),
                leading: Icon(Icons.school_rounded, color: palette.gold),
                title: Text(
                  'English Level: ${settings.userCefrLevel}',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
                subtitle: Text(
                  'Tap to retake placement exam',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    color: palette.textSecondary,
                  ),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () {
                  Navigator.of(context).pop();
                  settingsCubit.reopenPlacement();
                },
              ),
              const SizedBox(height: 12),
              _LanguagePicker(
                value: settings.localeCode,
                onChanged: settingsCubit.setLocale,
              ),
              const SizedBox(height: 12),
              const CloudAccountSection(),
              const SizedBox(height: 12),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                tileColor: palette.bgElevated.withValues(alpha: 0.7),
                leading: Icon(Icons.shopping_bag_outlined, color: palette.gold),
                title: Text(
                  context.l10n.storeOpen,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w800,
                    color: palette.textPrimary,
                  ),
                ),
                subtitle: Text(
                  context.l10n.storeOpenSub,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    color: palette.textSecondary,
                  ),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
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
              const SizedBox(height: 16),
              JuicyButton(
                label: context.l10n.done,
                width: double.infinity,
                onPressed: () {
                  progression.add(PlayerNameChanged(_nameController.text));
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Character gender selector placed directly below the player name.
/// Switching gender switches the active hero's look across Home, Armory and
/// every game while keeping the player's own name and progress.
class _HeroPicker extends StatelessWidget {
  const _HeroPicker();

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final activeId = context.select(
      (ProgressionBloc b) => b.state.profile.activeCompanionIdFor(palette.mode),
    );
    final selected = CompanionCatalog.resolveId(activeId);
    final owned = context.select(
      (ProgressionBloc b) => b.state.profile.unlockedCompanionIds,
    );
    final progression = context.read<ProgressionBloc>();

    return Material(
      color: palette.bgElevated.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.person_rounded, color: palette.accent, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    palette.mode.isChildren ? 'My Buddy' : 'Active Hero',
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
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) => Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final hero in CompanionCatalog.companionsFor(palette.mode))
                    if (owned.contains(hero.id))
                      SizedBox(
                        width: (constraints.maxWidth - 10) / 2,
                        child: _HeroOption(
                          label: hero.name,
                          subtitle: hero.title,
                          companionId: hero.id,
                          selected: selected == hero.id,
                          accent: hero.primaryColor,
                          onTap: () => progression.add(CompanionSelected(hero.id)),
                        ),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroOption extends StatelessWidget {
  const _HeroOption({
    required this.label,
    required this.subtitle,
    required this.companionId,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final String companionId;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Material(
      color: selected ? accent.withValues(alpha: 0.16) : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? accent : palette.borderSubtle,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  HeroBustAvatar(
                    companionId: companionId,
                    size: 46,
                    borderColor: selected
                        ? accent
                        : accent.withValues(alpha: 0.45),
                  ),
                  if (selected)
                    Positioned(
                      right: -3,
                      bottom: -3,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: palette.bgSurface,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: selected ? accent : palette.textPrimary,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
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
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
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
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w800,
              fontSize: 15,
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
            // Stack the picker under the label on narrow phones so neither the
            // label nor the segmented buttons get squeezed into overflow.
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
