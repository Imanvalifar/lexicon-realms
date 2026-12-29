import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/auth_page.dart';
import 'package:lexicon_realms/features/onboarding/domain/entities/onboarding_stage.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/onboarding_language_catalog.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/account_step.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/hero_step.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/language_step.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/onboarding_backdrop.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/onboarding_header.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/onboarding_step_viewport.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/placement_step.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/world_step.dart';
import 'package:lexicon_realms/features/placement/presentation/pages/placement_exam_page.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_state.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// First-launch, five-step start flow:
/// 1. mother tongue + learning language, 2. adult/children world,
/// 3. hero name + free character, 4. optional placement exam, 5. optional
/// account. Every choice is persisted so an interrupted launch resumes at the
/// same step, and the optional steps are always skippable.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _englishNames = [
    'Aria',
    'Kian',
    'Nova',
    'Dara',
    'Sara',
    'Ari',
    'Luna',
    'Reza',
  ];
  static const _persianNames = [
    'آریا',
    'کیان',
    'نوا',
    'دارا',
    'سارا',
    'آرش',
    'لونا',
    'رضا',
  ];

  late final TextEditingController _nameController;
  StreamSubscription<ProgressionState>? _profileSubscription;

  late OnboardingStage _stage;
  String? _nativeCode;
  String? _learningCode;
  WorldMode? _world;
  String? _characterId;
  bool _characterTouched = false;
  int _reactionTick = 0;
  int _ideaIndex = -1;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsCubit>().state;
    final profile = context.read<ProgressionBloc>().state.profile;
    _stage = OnboardingStage.fromSavedStep(settings.onboardingStep);
    // Default to Persian → English when a save predates the language step.
    _nativeCode =
        settings.nativeLanguageCode ??
        OnboardingLanguageCatalog.defaultNativeCode;
    _learningCode =
        settings.learningLanguageCode ??
        OnboardingLanguageCatalog.defaultLearningCode;
    // The world is only pre-selected when the player is already past step 2;
    // arriving at the world step should still require an explicit choice.
    _world = _stage.index >= OnboardingStage.hero.index
        ? settings.worldMode
        : null;
    _characterId = profile.activeCompanionIdFor(_world ?? settings.worldMode);
    var profileReady =
        profile.name != PlayerProfile.defaultName || profile.totalXp > 0;
    _nameController = TextEditingController(
      text: profile.name == PlayerProfile.defaultName ? '' : profile.name,
    );
    _profileSubscription = context.read<ProgressionBloc>().stream.listen((
      state,
    ) {
      if (!mounted) return;
      // The profile loads asynchronously on cold start. Backfill the name and
      // active character if the player already saved them in a previous run.
      if (state.status == ProgressionStatus.ready) {
        var changed = false;
        if (_nameController.text.trim().isEmpty &&
            state.profile.name != PlayerProfile.defaultName) {
          _nameController.text = state.profile.name;
          changed = true;
        }
        if (!profileReady &&
            !_characterTouched &&
            _stage.index <= OnboardingStage.hero.index) {
          _characterId = state.profile.activeCompanionIdFor(
            _world ?? settings.worldMode,
          );
          changed = true;
        }
        profileReady = true;
        if (changed) setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _profileSubscription?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  void _sfx(SoundEffect effect) {
    if (sl.isRegistered<AudioService>()) {
      sl<AudioService>().playSfx(effect);
    }
  }

  void _goToStage(OnboardingStage next) {
    if (next == _stage) return;
    FocusScope.of(context).unfocus();
    setState(() => _stage = next);
    unawaited(context.read<SettingsCubit>().setOnboardingStep(next.savedStep));
  }

  void _handleBack() {
    final previous = _stage.previous;
    if (previous == null) return;
    _sfx(SoundEffect.tap);
    _goToStage(previous);
  }

  void _selectNative(String code) {
    if (_nativeCode == code) return;
    _sfx(SoundEffect.tap);
    setState(() => _nativeCode = code);
    unawaited(context.read<SettingsCubit>().selectNativeLanguage(code));
  }

  void _selectLearning(String code) {
    if (_learningCode == code) return;
    _sfx(SoundEffect.tap);
    setState(() => _learningCode = code);
    unawaited(context.read<SettingsCubit>().selectLearningLanguage(code));
  }

  void _continueLanguage() {
    if (!OnboardingLanguageCatalog.supports(_nativeCode, _learningCode)) return;
    _sfx(SoundEffect.tap);
    final settings = context.read<SettingsCubit>();
    const native = OnboardingLanguageCatalog.defaultNativeCode;
    const learning = OnboardingLanguageCatalog.defaultLearningCode;
    if (settings.state.nativeLanguageCode != native ||
        settings.state.localeCode != native) {
      unawaited(settings.selectNativeLanguage(native));
    }
    if (settings.state.learningLanguageCode != learning) {
      unawaited(settings.selectLearningLanguage(learning));
    }
    _goToStage(OnboardingStage.world);
  }

  void _selectWorld(WorldMode mode) {
    if (_world == mode) return;
    _sfx(SoundEffect.tap);
    final profile = context.read<ProgressionBloc>().state.profile;
    setState(() {
      _world = mode;
      _characterTouched = false;
      _characterId = profile.activeCompanionIdFor(mode);
    });
    unawaited(context.read<SettingsCubit>().chooseWorldForOnboarding(mode));
  }

  void _continueWorld() {
    if (_world == null) return;
    _sfx(SoundEffect.tap);
    _goToStage(OnboardingStage.hero);
  }

  void _selectCharacter(String id) {
    _sfx(SoundEffect.pop);
    setState(() {
      _characterId = id;
      _characterTouched = true;
      _reactionTick++;
    });
  }

  void _suggestName() {
    final names = context.l10n.isPersian ? _persianNames : _englishNames;
    _ideaIndex = (_ideaIndex + 1) % names.length;
    final name = names[_ideaIndex];
    _nameController
      ..text = name
      ..selection = TextSelection.collapsed(offset: name.length);
    _sfx(SoundEffect.pop);
    setState(() {});
  }

  void _continueHero() {
    final name = _nameController.text.trim();
    if (name.length < 2 || _characterId == null) return;
    _sfx(SoundEffect.tap);
    final progression = context.read<ProgressionBloc>();
    progression
      ..add(PlayerNameChanged(name))
      ..add(CompanionSelected(_characterId!));
    _goToStage(OnboardingStage.placement);
  }

  Future<void> _startPlacementExam() async {
    _sfx(SoundEffect.tap);
    FocusScope.of(context).unfocus();
    final finished = await Navigator.of(context).push<bool>(
      PageRouteBuilder<bool>(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, _, _) => const PlacementExamPage(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.05),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
    if (!mounted) return;
    if (finished == true) _goToStage(OnboardingStage.account);
  }

  Future<void> _skipPlacement() async {
    _sfx(SoundEffect.tap);
    await context.read<SettingsCubit>().completePlacement('A1');
    if (!mounted) return;
    _goToStage(OnboardingStage.account);
  }

  Future<void> _openAuth(AuthMode mode) async {
    _sfx(SoundEffect.tap);
    final cloud = context.read<CloudCubit>();
    await showAuthPage(context, mode: mode);
    if (!mounted) return;
    // AuthPage closes itself after a successful sign-in, sign-up or OTP
    // verification. If the player backed out, they stay on this step.
    if (cloud.state.isAuthenticated) unawaited(_finishOnboarding());
  }

  Future<void> _finishOnboarding() async {
    if (_finishing) return;
    _finishing = true;
    _sfx(SoundEffect.levelUp);
    await context.read<SettingsCubit>().completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final settings = context.watch<SettingsCubit>().state;

    return PopScope(
      canPop: _stage == OnboardingStage.language,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Scaffold(
        backgroundColor: palette.bgDeep,
        // Keep the fitted layout stable while the phone keyboard is open; the
        // name field stays above the keyboard in the two-column hero step.
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            const Positioned.fill(child: OnboardingBackdrop()),
            SafeArea(
              child: Column(
                children: [
                  OnboardingHeader(
                    currentStep: _stage.index,
                    onBack: _stage == OnboardingStage.language
                        ? null
                        : _handleBack,
                  ),
                  Expanded(
                    child: OnboardingStepViewport(
                      stage: _stage,
                      child: _buildStep(settings),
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

  Widget _buildStep(AppSettings settings) {
    switch (_stage) {
      case OnboardingStage.language:
        return LanguageStep(
          nativeCode: _nativeCode,
          learningCode: _learningCode,
          onNativeSelected: _selectNative,
          onLearningSelected: _selectLearning,
          onContinue: _continueLanguage,
        );
      case OnboardingStage.world:
        return WorldStep(
          selectedWorld: _world,
          onSelected: _selectWorld,
          onContinue: _continueWorld,
        );
      case OnboardingStage.hero:
        return HeroStep(
          world: _world ?? settings.worldMode,
          nameController: _nameController,
          name: _nameController.text,
          selectedCompanionId: _characterId,
          unlockedCompanionIds: context
              .watch<ProgressionBloc>()
              .state
              .profile
              .unlockedCompanionIds,
          reactionTick: _reactionTick,
          onNameChanged: (_) => setState(() {}),
          onIdea: _suggestName,
          onCharacterSelected: _selectCharacter,
          onContinue: _continueHero,
        );
      case OnboardingStage.placement:
        return PlacementStep(
          currentLevel: settings.userCefrLevel,
          placementDone: settings.hasCompletedPlacement,
          onStartExam: _startPlacementExam,
          onSkip: _skipPlacement,
          onContinue: () => _goToStage(OnboardingStage.account),
        );
      case OnboardingStage.account:
        return AccountStep(
          onCreateAccount: () => _openAuth(AuthMode.signUp),
          onSignIn: () => _openAuth(AuthMode.signIn),
          onSkip: _finishOnboarding,
        );
    }
  }
}
