import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/billing/presentation/pages/store_page.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_center.dart';
import 'package:lexicon_realms/features/library/presentation/pages/reader_settings_page.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/settings/presentation/widgets/parental_gate_dialog.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'environment_quality_picker.dart';
import 'segmented_setting.dart';
import 'setting_switch.dart';
import 'settings_labels.dart';
import 'settings_language_picker.dart';
import 'settings_tile.dart';
import 'vocabulary_data_section.dart';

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
                  const GuideButton(GuideId.settings),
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
              // Keep the small set of preferences mounted so the guide can
              // return to the first tile after scrolling to Language.
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (GuideScope.maybeOf(context) != null) ...[
                      GuideTarget(
                        GuideId.settings,
                        3,
                        child: SettingsTile(
                          icon: Icons.explore_rounded,
                          iconColor: palette.accent,
                          title: context.l10n.guideCenter,
                          subtitle: context.l10n.guideIntro,
                          onTap: () {
                            final navigator = Navigator.of(context);
                            navigator.pop();
                            navigator.push(
                              MaterialPageRoute<void>(
                                builder: (_) => const GuideCenter(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    GuideTarget(
                      GuideId.settings,
                      0,
                      child: SegmentedSetting<WorldMode>(
                        title: SettingsLabels.worldTheme,
                        icon: settings.worldMode.isAdult
                            ? Icons.shield_rounded
                            : Icons.pets_rounded,
                        segments: const [
                          ButtonSegment(
                            value: WorldMode.adult,
                            icon: Icon(Icons.shield_rounded, size: 16),
                            label: Text(SettingsLabels.citadel),
                          ),
                          ButtonSegment(
                            value: WorldMode.children,
                            icon: Icon(Icons.pets_rounded, size: 16),
                            label: Text(SettingsLabels.kingdom),
                          ),
                        ],
                        value: settings.worldMode,
                        onChanged: (mode) =>
                            unawaited(requestWorldModeChange(context, mode)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SegmentedSetting<bool>(
                      title: SettingsLabels.appearance,
                      icon: settings.darkMode
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      segments: const [
                        ButtonSegment(
                          value: true,
                          icon: Icon(Icons.dark_mode_rounded, size: 16),
                          label: Text(SettingsLabels.dark),
                        ),
                        ButtonSegment(
                          value: false,
                          icon: Icon(Icons.light_mode_rounded, size: 16),
                          label: Text(SettingsLabels.light),
                        ),
                      ],
                      value: settings.darkMode,
                      onChanged: settingsCubit.setDarkMode,
                    ),
                    const SizedBox(height: 10),
                    EnvironmentQualityPicker(
                      value: settings.environmentQuality,
                      onChanged: settingsCubit.setEnvironmentQuality,
                    ),
                    const SizedBox(height: 10),
                    SettingsTile(
                      icon: Icons.school_rounded,
                      iconColor: palette.gold,
                      title: SettingsLabels.englishLevel(
                        settings.userCefrLevel,
                      ),
                      subtitle: SettingsLabels.retakePlacement,
                      onTap: () {
                        Navigator.of(context).pop();
                        settingsCubit.reopenPlacement();
                      },
                    ),
                    const SizedBox(height: 10),
                    GuideTarget(
                      GuideId.settings,
                      1,
                      child: SettingsLanguagePicker(
                        value: settings.localeCode,
                        onChanged: settingsCubit.setLocale,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SettingsTile(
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
                    SettingSwitch(
                      icon: Icons.volume_up_rounded,
                      title: context.l10n.soundEffects,
                      subtitle: context.l10n.soundEffectsSub,
                      value: settings.sfxEnabled,
                      onChanged: (_) => settingsCubit.toggleSfx(),
                    ),
                    SettingSwitch(
                      icon: Icons.music_note_rounded,
                      title: context.l10n.backgroundMusic,
                      subtitle: context.l10n.backgroundMusicSub,
                      value: settings.musicEnabled,
                      onChanged: (_) => settingsCubit.toggleMusic(),
                    ),
                    SettingSwitch(
                      icon: Icons.record_voice_over_rounded,
                      title: context.l10n.pronunciationTts,
                      subtitle: context.l10n.pronunciationTtsSub,
                      value: settings.ttsEnabled,
                      onChanged: (_) => settingsCubit.toggleTts(),
                    ),
                    SettingsTile(
                      icon: Icons.headphones_rounded,
                      iconColor: palette.gold,
                      title: context.l10n.librarySettings,
                      subtitle: context.l10n.librarySettingsHint,
                      onTap: () {
                        final navigator = Navigator.of(context);
                        navigator.pop();
                        showReaderSettings(navigator.context);
                      },
                    ),
                    SettingSwitch(
                      icon: Icons.translate_rounded,
                      title: context.l10n.persianHints,
                      subtitle: context.l10n.persianHintsSub,
                      value: settings.persianHintsEnabled,
                      onChanged: (_) => settingsCubit.togglePersianHints(),
                    ),
                    const SizedBox(height: 4),
                    const GuideTarget(
                      GuideId.settings,
                      2,
                      child: VocabularyDataSection(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
