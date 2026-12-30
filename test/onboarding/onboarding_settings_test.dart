import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/onboarding/domain/entities/onboarding_stage.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('Onboarding settings', () {
    test('saved completion is distinct from the last resumable screen', () {
      final completed = AppSettings.fromJson({'onboardingStep': 99});
      expect(completed.onboardingStep, 5);
      expect(OnboardingStage.fromSavedStep(completed.onboardingStep),
          OnboardingStage.account);
      expect(OnboardingStage.fromSavedStep(-1), OnboardingStage.language);
      expect(OnboardingStage.fromSavedStep(2), OnboardingStage.hero);
    });

    test('persists language, world, step and completion across reloads', () async {
      final storage = FakeStorageService();
      final audio = FakeAudioService();
      final speech = FakeSpeechService();
      final cubit = SettingsCubit(
        storage: storage,
        audioService: audio,
        speechService: speech,
      );

      expect(cubit.state.hasCompletedOnboarding, isFalse);
      expect(cubit.state.onboardingStep, 0);
      // Persian → English is preselected as the default available path.
      expect(cubit.state.nativeLanguageCode, 'fa');
      expect(cubit.state.learningLanguageCode, 'en');
      expect(cubit.state.localeCode, 'fa');

      await cubit.selectNativeLanguage('fa');
      expect(cubit.state.nativeLanguageCode, 'fa');
      expect(cubit.state.localeCode, 'fa');
      await cubit.selectLearningLanguage('en');
      expect(cubit.state.learningLanguageCode, 'en');

      await cubit.chooseWorldForOnboarding(WorldMode.children);
      expect(cubit.state.worldMode, WorldMode.children);
      expect(cubit.state.darkMode, isFalse);
      // Picking a world inside onboarding must not finish the flow early.
      expect(cubit.state.hasSelectedWorld, isFalse);
      expect(cubit.state.hasCompletedOnboarding, isFalse);

      await cubit.setOnboardingStep(2);
      expect(cubit.state.onboardingStep, 2);

      await cubit.saveOnboardingDraft(
        name: 'سارا',
        adult: 'warden_eira',
        child: 'animal_owl',
      );
      expect(cubit.state.toJson().values, isNot(contains('سارا')));

      final reloaded = SettingsCubit(
        storage: storage,
        audioService: audio,
        speechService: speech,
      );
      expect(reloaded.state.nativeLanguageCode, 'fa');
      expect(reloaded.state.learningLanguageCode, 'en');
      expect(reloaded.state.localeCode, 'fa');
      expect(reloaded.state.worldMode, WorldMode.children);
      expect(reloaded.state.darkMode, isFalse);
      expect(reloaded.state.onboardingStep, 2);
      expect(reloaded.state.hasCompletedOnboarding, isFalse);

      expect(reloaded.onboardingDraft?.name, 'سارا');
      expect(reloaded.onboardingDraft?.adult, 'warden_eira');
      expect(reloaded.onboardingDraft?.child, 'animal_owl');
      expect(reloaded.canChooseFirstHero('animal_owl'), isFalse);
      await reloaded.setOnboardingStep(4);
      expect(reloaded.canChooseFirstHero('animal_owl'), isTrue);
      expect(reloaded.canChooseFirstHero('warden_eira'), isFalse);
      await reloaded.completeOnboarding();
      expect(reloaded.canChooseFirstHero('animal_owl'), isFalse);
      expect(storage.readString('onboarding_draft_v1'), isNull);
      expect(reloaded.state.hasCompletedOnboarding, isTrue);
      expect(reloaded.state.hasSelectedWorld, isTrue);
      expect(reloaded.state.hasCompletedPlacement, isTrue);
      expect(reloaded.state.onboardingStep, 5);

      await cubit.close();
      await reloaded.close();
    });

    test('ignores languages whose full course is not available yet', () async {
      final storage = FakeStorageService();
      final cubit = SettingsCubit(
        storage: storage,
        audioService: FakeAudioService(),
        speechService: FakeSpeechService(),
      );

      await cubit.selectNativeLanguage('ar');
      await cubit.selectNativeLanguage('en');
      await cubit.selectLearningLanguage('fr');
      await cubit.selectLearningLanguage('ja');

      expect(cubit.state.nativeLanguageCode, 'fa');
      expect(cubit.state.learningLanguageCode, 'en');
      expect(cubit.state.localeCode, 'fa');
      await cubit.close();
    });

    test('legacy saves that already picked a world skip onboarding', () {
      final legacy = AppSettings.fromJson({
        'localeCode': 'fa',
        'worldMode': 'adult',
        'hasSelectedWorld': true,
        'hasCompletedPlacement': true,
      });
      expect(legacy.hasCompletedOnboarding, isTrue);
      // The saved native language is now honoured instead of forced to English.
      expect(legacy.localeCode, 'fa');

      final pickedWorldOnly = AppSettings.fromJson({
        'hasSelectedWorld': true,
        'hasCompletedPlacement': false,
      });
      expect(pickedWorldOnly.hasCompletedOnboarding, isTrue);
      expect(pickedWorldOnly.hasCompletedPlacement, isFalse);

      final fresh = AppSettings.fromJson({'localeCode': 'fa'});
      expect(fresh.hasCompletedOnboarding, isFalse);
      expect(fresh.onboardingStep, 0);
      expect(fresh.localeCode, 'fa');
    });

    test('reopening placement keeps onboarding complete', () async {
      final cubit = SettingsCubit(
        storage: FakeStorageService(),
        audioService: FakeAudioService(),
        speechService: FakeSpeechService(),
      );
      await cubit.completeOnboarding();
      await cubit.reopenPlacement();
      expect(cubit.state.hasCompletedOnboarding, isTrue);
      expect(cubit.state.hasCompletedPlacement, isFalse);
      await cubit.close();
    });
  });
}
