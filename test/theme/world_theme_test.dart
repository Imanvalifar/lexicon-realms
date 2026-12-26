import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/app_theme.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('WorldPalette dark/light independence', () {
    test('both worlds expose dark and light palettes', () {
      final adultDark = WorldPalette.of(WorldMode.adult, isDark: true);
      final adultLight = WorldPalette.of(WorldMode.adult, isDark: false);
      final childrenDark = WorldPalette.of(WorldMode.children, isDark: true);
      final childrenLight = WorldPalette.of(WorldMode.children, isDark: false);

      expect(adultDark.isDark, isTrue);
      expect(adultDark.mode, WorldMode.adult);
      expect(adultLight.isDark, isFalse);
      expect(adultLight.mode, WorldMode.adult);
      expect(childrenDark.isDark, isTrue);
      expect(childrenDark.mode, WorldMode.children);
      expect(childrenLight.isDark, isFalse);
      expect(childrenLight.mode, WorldMode.children);

      // Brightness is not tied to the world mode any more.
      expect(adultDark, isNot(adultLight));
      expect(childrenDark, isNot(childrenLight));
      expect(adultDark.textPrimary, isNot(adultLight.textPrimary));
      expect(childrenDark.textPrimary, isNot(childrenLight.textPrimary));
    });

    test('AppTheme follows explicit brightness for both worlds', () {
      for (final mode in WorldMode.values) {
        for (final isDark in [true, false]) {
          final theme = AppTheme.themeFor(mode, isDark: isDark);
          final palette = theme.extension<WorldPalette>()!;
          expect(theme.brightness, isDark ? Brightness.dark : Brightness.light);
          expect(palette.mode, mode);
          expect(palette.isDark, isDark);
          expect(
            palette.primary,
            WorldPalette.of(mode, isDark: isDark).primary,
          );
        }
      }
    });
  });

  group('AppSettings darkMode', () {
    test('persists independent dark/light choice for either world', () {
      const childrenLight = AppSettings(
        sfxEnabled: true,
        musicEnabled: true,
        ttsEnabled: true,
        persianHintsEnabled: true,
        worldMode: WorldMode.children,
        darkMode: false,
      );
      final decoded = AppSettings.fromJson(childrenLight.toJson());
      expect(decoded.worldMode, WorldMode.children);
      expect(decoded.darkMode, isFalse);

      const adultDark = AppSettings(
        sfxEnabled: true,
        musicEnabled: true,
        ttsEnabled: true,
        persianHintsEnabled: true,
        worldMode: WorldMode.adult,
        darkMode: true,
      );
      expect(AppSettings.fromJson(adultDark.toJson()).darkMode, isTrue);
    });

    test('legacy saves without darkMode keep previous world default', () {
      final adult = AppSettings.fromJson({
        'worldMode': 'adult',
      });
      final children = AppSettings.fromJson({
        'worldMode': 'children',
      });
      expect(adult.darkMode, isTrue);
      expect(children.darkMode, isFalse);
    });

    test('SettingsCubit.setDarkMode persists for both worlds', () async {
      final storage = FakeStorageService();
      final audio = FakeAudioService();
      final speech = FakeSpeechService();
      final cubit = SettingsCubit(
        storage: storage,
        audioService: audio,
        speechService: speech,
      );

      await cubit.selectWorld(WorldMode.children);
      expect(cubit.state.darkMode, isTrue);
      await cubit.setDarkMode(false);
      expect(cubit.state.darkMode, isFalse);

      final reloaded = SettingsCubit(
        storage: storage,
        audioService: audio,
        speechService: speech,
      );
      expect(reloaded.state.worldMode, WorldMode.children);
      expect(reloaded.state.darkMode, isFalse);

      await cubit.close();
      await reloaded.close();
    });
  });
}
