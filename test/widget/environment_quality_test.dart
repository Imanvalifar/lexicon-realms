import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/environment/environment_quality.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';

void main() {
  test(
    'quality round trips and does not invalidate older player preferences',
    () {
      final prior = AppSettings.defaults().copyWith(
        hasCompletedPlacement: true,
        localeCode: 'fa',
        sfxEnabled: false,
      );
      for (final preset in EnvironmentQuality.values) {
        final settings = prior.copyWith(environmentQuality: preset);
        expect(AppSettings.fromJson(settings.toJson()), settings);
      }
      expect(
        AppSettings.fromJson(prior.toJson()..remove('environmentQuality')),
        prior,
      );
      expect(
        AppSettings.fromJson(prior.toJson()..['environmentQuality'] = 7),
        prior,
      );
    },
  );
}
