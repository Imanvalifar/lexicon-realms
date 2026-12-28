import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/app_theme.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/settings/presentation/widgets/parental_gate_dialog.dart';
import 'package:lexicon_realms/features/settings/presentation/widgets/settings_drawer.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../cloud/fakes.dart';
import '../helpers/test_fixtures.dart';

CloudSession _session() => CloudSession(
  accessToken: 'access-1',
  refreshToken: 'refresh-1',
  expiresAt: DateTime.now().add(const Duration(hours: 1)),
  user: const CloudUser(id: 'parent-1', email: 'parent@test.com'),
);

void main() {
  Future<
    ({SettingsCubit settings, CloudCubit cloud, FakeCloudAuthRepository auth})
  >
  pumpSettings(WidgetTester tester, {bool signedIn = false}) async {
    await sl.reset();
    sl.registerSingleton<AudioService>(FakeAudioService());
    addTearDown(sl.reset);
    final settings = SettingsCubit(
      storage: FakeStorageService(),
      audioService: FakeAudioService(),
      speechService: FakeSpeechService(),
    );
    await settings.selectWorld(WorldMode.children);
    final auth = FakeCloudAuthRepository();
    if (signedIn) auth.session = _session();
    final cloud = CloudCubit(
      auth: auth,
      sync: FakeCloudSyncRepository(),
      loginNotifier: FakeLoginNotifier(),
    );
    if (signedIn) {
      await tester.runAsync(() async {
        await cloud.restore();
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
    }

    addTearDown(settings.close);
    addTearDown(cloud.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<SettingsCubit>.value(value: settings),
          BlocProvider<CloudCubit>.value(value: cloud),
        ],
        child: MaterialApp(
          theme: AppTheme.themeFor(WorldMode.children, isDark: false),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            endDrawer: const SettingsDrawer(),
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => Scaffold.of(context).openEndDrawer(),
                  child: const Text('Open settings'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return (settings: settings, cloud: cloud, auth: auth);
  }

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Kid mode requires parent sign-in, then confirms with the account password',
    (tester) async {
      final env = await pumpSettings(tester);
      await openSettings(tester);
      expect(find.text('World Theme'), findsOneWidget);

      await tester.tap(find.text('Citadel'));
      await tester.pumpAndSettle();
      expect(find.byType(ParentalGateDialog), findsOneWidget);
      expect(find.text('Parent sign-in required'), findsOneWidget);
      expect(env.settings.state.worldMode, WorldMode.children);

      await tester.tap(find.byKey(const ValueKey('parental-gate-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Enter your email or phone number'), findsOneWidget);
      expect(env.settings.state.worldMode, WorldMode.children);

      env.auth.signInResult = const ErrorResult(
        CloudAuthFailure(
          'Invalid login credentials',
          code: 'invalid_credentials',
        ),
      );
      await tester.enterText(
        find.byKey(const ValueKey('parental-gate-identifier')),
        'parent@test.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('parental-gate-password')),
        'wrong12',
      );
      await tester.tap(find.byKey(const ValueKey('parental-gate-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Email/phone or password is incorrect'), findsOneWidget);
      expect(env.settings.state.worldMode, WorldMode.children);
      expect(env.cloud.state.isAuthenticated, isFalse);

      env.auth.signInResult = Success(_session());
      await tester.tap(find.byKey(const ValueKey('parental-gate-submit')));
      await tester.pumpAndSettle();
      expect(find.byType(ParentalGateDialog), findsNothing);
      expect(env.settings.state.worldMode, WorldMode.adult);
      expect(env.cloud.state.isAuthenticated, isTrue);

      await tester.tap(find.text('Kingdom'));
      await tester.pumpAndSettle();
      expect(find.byType(ParentalGateDialog), findsNothing);
      expect(env.settings.state.worldMode, WorldMode.children);

      await tester.tap(find.text('Citadel'));
      await tester.pumpAndSettle();
      expect(find.byType(ParentalGateDialog), findsOneWidget);
      expect(find.text('Parent confirmation'), findsOneWidget);
      expect(find.text('Signed in as parent@test.com'), findsOneWidget);

      env.auth.verifyPasswordResult = const ErrorResult(
        CloudAuthFailure(
          'Invalid login credentials',
          code: 'invalid_credentials',
        ),
      );
      await tester.enterText(
        find.byKey(const ValueKey('parental-gate-password')),
        'wrong12',
      );
      await tester.tap(find.byKey(const ValueKey('parental-gate-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Incorrect password. Try again.'), findsOneWidget);
      expect(env.settings.state.worldMode, WorldMode.children);

      env.auth.verifyPasswordResult = const Success(null);
      await tester.enterText(
        find.byKey(const ValueKey('parental-gate-password')),
        'secret1',
      );
      await tester.tap(find.byKey(const ValueKey('parental-gate-submit')));
      await tester.pumpAndSettle();
      expect(find.byType(ParentalGateDialog), findsNothing);
      expect(env.settings.state.worldMode, WorldMode.adult);
      expect(env.auth.calls, contains('verifyPassword'));
    },
  );

  testWidgets('Cancelling the parent gate keeps Kid mode active', (
    tester,
  ) async {
    final env = await pumpSettings(tester);
    await openSettings(tester);

    await tester.tap(find.text('Citadel'));
    await tester.pumpAndSettle();
    expect(find.byType(ParentalGateDialog), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(ParentalGateDialog),
        matching: find.byIcon(Icons.close_rounded),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ParentalGateDialog), findsNothing);
    expect(env.settings.state.worldMode, WorldMode.children);
  });

  testWidgets('An expired session switches the gate to parent sign-in', (
    tester,
  ) async {
    final env = await pumpSettings(tester, signedIn: true);
    await openSettings(tester);

    await tester.tap(find.text('Citadel'));
    await tester.pumpAndSettle();
    expect(find.text('Parent confirmation'), findsOneWidget);

    env.auth.verifyPasswordResult = const ErrorResult(
      CloudAuthFailure('Not signed in', code: 'not_authenticated'),
    );
    await tester.enterText(
      find.byKey(const ValueKey('parental-gate-password')),
      'secret1',
    );
    await tester.tap(find.byKey(const ValueKey('parental-gate-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Parent sign-in required'), findsOneWidget);
    expect(
      find.text('Your session expired. Sign in again to continue.'),
      findsOneWidget,
    );
    expect(env.cloud.state.isAuthenticated, isFalse);
    expect(env.settings.state.worldMode, WorldMode.children);
  });
}
