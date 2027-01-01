import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/guest_starter.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/guest_starter_gate.dart';
import 'package:lexicon_realms/app/router/app_router.dart';
import 'package:lexicon_realms/app/theme/app_theme.dart';
import 'package:lexicon_realms/core/constants/app_constants.dart';
import 'package:lexicon_realms/core/environment/environment_quality.dart';
import 'package:lexicon_realms/features/billing/presentation/cubit/billing_cubit.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/guides/domain/guide.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_host.dart';
import 'package:lexicon_realms/features/home/presentation/pages/root_shell_page.dart';
import 'package:lexicon_realms/features/library/presentation/player_navigation.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/guest_first_play.dart';
import 'package:lexicon_realms/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:lexicon_realms/features/placement/presentation/pages/placement_intro_page.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_state.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/features/story_reader/data/services/story_knowledge_store.dart';
import 'package:lexicon_realms/features/vocabulary/data/datasources/local_vocabulary_data_source.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Root widget providing single shared instances of app-wide BLoCs/Cubits.
class LexiconRealmsApp extends StatefulWidget {
  const LexiconRealmsApp({super.key, this.guestFirstPlay});

  final GuestFirstPlay? guestFirstPlay;

  @override
  State<LexiconRealmsApp> createState() => _LexiconRealmsAppState();
}

class _LexiconRealmsAppState extends State<LexiconRealmsApp> {
  final _playerNavigation = PlayerNavigation();
  late final SettingsCubit _settingsCubit;
  late final ProgressionBloc _progressionBloc;
  late final CurriculumCubit _curriculumCubit;
  GuestStarter? _starter;
  late final SrsCubit _srsCubit;
  late final BillingCubit _billingCubit;
  late final AppLifecycleListener _billingLifecycle;
  late final CloudCubit _cloudCubit;
  StreamSubscription<void>? _cloudLocalSubscription;
  StreamSubscription<ProgressionState>? _progressionSubscription;
  Object? _lastRewardResult;

  @override
  void initState() {
    super.initState();
    _settingsCubit = sl<SettingsCubit>();
    _playerNavigation.connect(_settingsCubit);
    _progressionBloc = sl<ProgressionBloc>()..add(const ProgressionStarted());
    _curriculumCubit = sl<CurriculumCubit>();
    if (widget.guestFirstPlay != null && sl.isRegistered<GuestStarter>()) {
      final starter = sl<GuestStarter>();
      _starter = starter;
      unawaited(_releaseHome(starter));
    } else {
      unawaited(_curriculumCubit.load());
    }
    _srsCubit = sl<SrsCubit>()..load();
    _billingCubit = sl<BillingCubit>();
    _billingLifecycle = AppLifecycleListener(onResume: _billingCubit.resume);
    unawaited(_billingCubit.initialize());
    _cloudCubit = sl<CloudCubit>();
    final guest = widget.guestFirstPlay;
    if (guest != null) {
      if (_settingsCubit.state.hasCompletedOnboarding ||
          _cloudCubit.state.isAuthenticated) {
        guest.cancel();
      }
      // An authenticated restore can start a sync that needs SQLite before
      // the account screen. Release the same pending connection immediately.
      final auth = _cloudCubit.stream.listen(
        (state) {
          if (state.isAuthenticated || state.isSubmittingAuth) guest.cancel();
        },
        onError: (Object _) => guest.cancel(),
        onDone: guest.cancel,
      );
      unawaited(guest.settled.then((_) => auth.cancel()));
    }
    _cloudLocalSubscription = _cloudCubit.localDataChanged.listen((_) {
      _progressionBloc.add(const ProgressionStarted());
      unawaited(_srsCubit.load());
      _settingsCubit.reloadFromStorage();
      if (sl.isRegistered<StoryKnowledgeStore>()) {
        sl<StoryKnowledgeStore>().invalidate();
      }
    });
    _progressionSubscription = _progressionBloc.stream.listen((state) {
      final reward = state.lastUpdateResult;
      if (reward != null && !identical(reward, _lastRewardResult)) {
        _lastRewardResult = reward;
        _cloudCubit.scheduleAutoSync();
      }
    });
    unawaited(_cloudCubit.restore());
  }

  Future<void> _releaseHome(GuestStarter starter) async {
    await starter.full;
    if (!mounted) return;
    sl<LocalVocabularyDataSource>().invalidateGameWordCache();
    setState(() => _starter = null);
    await _curriculumCubit.load();
    final bundle = _curriculumCubit.state.bundle;
    if (bundle != null) starter.onCurriculumReady?.call(bundle.words.length);
  }

  @override
  void didUpdateWidget(LexiconRealmsApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.guestFirstPlay != widget.guestFirstPlay) {
      // A proof belongs to the original launch and cannot follow a remount.
      oldWidget.guestFirstPlay?.cancel();
      widget.guestFirstPlay?.cancel();
    }
  }

  @override
  void dispose() {
    widget.guestFirstPlay?.cancel();
    _billingLifecycle.dispose();
    _playerNavigation.dispose();
    _cloudLocalSubscription?.cancel();
    _progressionSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsCubit>.value(value: _settingsCubit),
        BlocProvider<ProgressionBloc>.value(value: _progressionBloc),
        BlocProvider<CurriculumCubit>.value(value: _curriculumCubit),
        BlocProvider<SrsCubit>.value(value: _srsCubit),
        BlocProvider<BillingCubit>.value(value: _billingCubit),
        BlocProvider<CloudCubit>.value(value: _cloudCubit),
      ],
      child: BlocBuilder<SettingsCubit, AppSettings>(
        builder: (context, settings) {
          return MaterialApp(
            navigatorObservers: [_playerNavigation],
            title: AppConstants.appName,
            builder: (_, child) => EnvironmentSettings(
              quality: settings.environmentQuality,
              child: GuideHost(
                repository: sl<GuideRepository>(),
                enabled: settings.hasCompletedOnboarding,
                world: settings.worldMode,
                child: child!,
              ),
            ),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.themeFor(
              settings.worldMode,
              isDark: settings.darkMode,
            ),
            themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
            locale: settings.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: _AppGate(
              settings: settings,
              guestFirstPlay: widget.guestFirstPlay,
              starter: _starter,
            ),
            onGenerateRoute: AppRouter.onGenerateRoute,
          );
        },
      ),
    );
  }
}

/// Routes between the start flow, a requested placement retake and the main
/// shell. The switcher gives the hand-off a soft fade/scale instead of a hard
/// screen cut once onboarding completes.
class _AppGate extends StatelessWidget {
  const _AppGate({
    required this.settings,
    required this.guestFirstPlay,
    required this.starter,
  });

  final GuestStarter? starter;
  final AppSettings settings;
  final GuestFirstPlay? guestFirstPlay;

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (!settings.hasCompletedOnboarding) {
      child = OnboardingPage(
        key: const ValueKey('onboarding'),
        guestFirstPlay: guestFirstPlay,
      );
    } else if (!settings.hasCompletedPlacement) {
      child = const PlacementIntroPage(key: ValueKey('placement'));
    } else if (starter != null) {
      child = GuestStarterGate(starter: starter!);
    } else {
      child = const RootShellPage(key: ValueKey('shell'));
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 520),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.985, end: 1).animate(animation),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
