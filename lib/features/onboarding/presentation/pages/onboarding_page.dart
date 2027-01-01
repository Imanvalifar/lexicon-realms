import 'dart:async';
import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_cubit.dart';
import 'package:lexicon_realms/features/cloud/presentation/cubit/cloud_state.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/auth_page.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/onboarding/domain/entities/onboarding_stage.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/guest_first_play.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/onboarding_language_catalog.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/account_step.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/hero_step.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/language_step.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/onboarding_backdrop.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/onboarding_header.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/onboarding_name_editor.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/onboarding_step_viewport.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/onboarding_ui.dart';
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
  const OnboardingPage({super.key, this.guestFirstPlay});

  final GuestFirstPlay? guestFirstPlay;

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

  late final GuestFirstPlay? _firstPlay;
  late final TextEditingController _nameController;
  late OnboardingStage _stage;
  final _choices = <WorldMode, String>{};
  final _random = Random();
  WorldMode? _world;
  bool _nameEdited = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsCubit>();
    final profile = context.read<ProgressionBloc>().state.profile;
    final draft = settings.onboardingDraft;
    _stage = OnboardingStage.fromSavedStep(settings.state.onboardingStep);
    _firstPlay = widget.guestFirstPlay;
    if (_stage != OnboardingStage.language ||
        draft != null ||
        settings.state.hasCompletedPlacement ||
        settings.state.hasSelectedWorld) {
      _firstPlay?.cancel();
    }
    if (_stage.index >= OnboardingStage.hero.index || draft != null) {
      _world = settings.state.worldMode;
    }
    for (final mode in WorldMode.values) {
      final id = mode.isAdult ? draft?.adult : draft?.child;
      if (id != null &&
          CompanionCatalog.companionsFor(mode).any((hero) => hero.id == id)) {
        _choices[mode] = id;
      }
    }
    _nameEdited = draft?.name != null;
    _nameController = TextEditingController(
      text:
          draft?.name ??
          (profile.name == PlayerProfile.defaultName ? '' : profile.name),
    );
  }

  @override
  void dispose() {
    if (_firstPlay?.guestChoiceSaved != true) _firstPlay?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  void _sfx(SoundEffect effect) {
    if (sl.isRegistered<AudioService>()) sl<AudioService>().playSfx(effect);
  }

  void _error() {
    _firstPlay?.cancel();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.onboardingSaveError)));
  }

  // Stale taps cannot open two routes or commit the profile twice.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy || !mounted) return;
    setState(() => _busy = true);
    FocusScope.of(context).unfocus();
    _sfx(SoundEffect.tap);
    try {
      await action();
    } catch (_) {
      _error();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _goToStage(OnboardingStage next) async {
    if (!mounted || next == _stage) return;
    await context.read<SettingsCubit>().setOnboardingStep(next.savedStep);
    if (mounted) setState(() => _stage = next);
  }

  void _handleBack() {
    final previous = _stage.previous;
    if (previous != null) unawaited(_run(() => _goToStage(previous)));
  }

  Future<void> _saveDraft() =>
      context.read<SettingsCubit>().saveOnboardingDraft(
        name: _nameEdited ? _nameController.text : null,
        adult: _choices[WorldMode.adult],
        child: _choices[WorldMode.children],
      );

  void _rememberDraft() {
    unawaited(_saveDraft().catchError((Object error) => _error()));
  }

  void _selectWorld(WorldMode mode) {
    if (_world == mode || _busy) return;
    _sfx(SoundEffect.tap);
    setState(() => _world = mode);
    unawaited(
      context
          .read<SettingsCubit>()
          .chooseWorldForOnboarding(mode)
          .catchError((Object error) => _error()),
    );
    _rememberDraft();
  }

  void _nameChanged(String name) {
    setState(() => _nameEdited = true);
    _rememberDraft();
  }

  void _suggestName() {
    final names = context.l10n.isPersian ? _persianNames : _englishNames;
    final options = names.where((n) => n != _nameController.text).toList();
    final name = options[_random.nextInt(options.length)];
    _nameController.value = TextEditingValue(
      text: name,
      selection: TextSelection.collapsed(offset: name.length),
    );
    _nameChanged(name);
    _sfx(SoundEffect.pop);
  }

  Future<void> _continueHero(WorldMode world, String id) async {
    if (!OnboardingNameEditor.valid(_nameController.text)) return;
    _choices[world] = id;
    _nameEdited = true;
    await _saveDraft();
    await _goToStage(OnboardingStage.placement);
  }

  Future<void> _startPlacementExam() async {
    _firstPlay?.cancel();
    final reduced = context.reduceMotion;
    final finished = await Navigator.of(context).push<bool>(
      PageRouteBuilder<bool>(
        transitionDuration: reduced
            ? Duration.zero
            : const Duration(milliseconds: 220),
        reverseTransitionDuration: reduced
            ? Duration.zero
            : const Duration(milliseconds: 160),
        pageBuilder: (_, _, _) => const PlacementExamPage(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
    if (finished == true) await _goToStage(OnboardingStage.account);
  }

  Future<void> _skipPlacement() async {
    await context.read<SettingsCubit>().completePlacement('A1');
    await _goToStage(OnboardingStage.account);
    if (mounted) _firstPlay?.placementSkipped();
  }

  Future<void> _openAuth(AuthMode mode) async {
    _firstPlay?.cancel();
    final cloud = context.read<CloudCubit>();
    final before = context.read<ProgressionBloc>().state.profile;
    await showAuthPage(context, mode: mode);
    if (!mounted || !cloud.state.isAuthenticated) return;
    // A profile restored at sign-in takes precedence over a local draft.
    await _finishOnboarding(beforeAuth: before);
  }

  Future<void> _finishOnboarding({
    PlayerProfile? beforeAuth,
    bool choseGuest = false,
  }) async {
    final settings = context.read<SettingsCubit>();
    final bloc = context.read<ProgressionBloc>();
    final cloud = context.read<CloudCubit>();
    final state = bloc.state.status == ProgressionStatus.ready
        ? bloc.state
        : await bloc.stream.firstWhere(
            (s) => s.status == ProgressionStatus.ready,
          );
    if (!mounted || settings.state.hasCompletedOnboarding) return;
    final id = _choices[settings.state.worldMode];
    final firstPlay = _firstPlay;
    if (firstPlay != null &&
        (!choseGuest ||
            beforeAuth != null ||
            id == null ||
            !_nameEdited ||
            _stage != OnboardingStage.account ||
            !settings.state.hasCompletedPlacement ||
            settings.state.userCefrLevel != 'A1' ||
            state.saveFailures != 0 ||
            state.profile != PlayerProfile.initial() ||
            cloud.state != const CloudState())) {
      firstPlay.cancel();
    }
    // Legacy resumes already committed their hero before placement.
    if (id != null &&
        _nameEdited &&
        (beforeAuth == null || beforeAuth == state.profile)) {
      final choice = FirstHeroChosen(id, _nameController.text);
      bloc.add(choice);
      if (!await choice.completion.future) {
        _error();
        return;
      }
    }
    if (!mounted) return;
    _sfx(SoundEffect.levelUp);
    await settings.completeOnboarding();
    if (firstPlay != null &&
        mounted &&
        identical(firstPlay, widget.guestFirstPlay) &&
        settings.state.hasCompletedOnboarding &&
        settings.state.userCefrLevel == 'A1' &&
        cloud.state == const CloudState()) {
      firstPlay.guestSaved();
    } else {
      firstPlay?.cancel();
    }
    if (cloud.state.isAuthenticated) cloud.scheduleAutoSync();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>();
    final progress = context.watch<ProgressionBloc>().state;
    final first = _stage == OnboardingStage.language;
    final waiting =
        _busy ||
        (_stage == OnboardingStage.hero &&
            progress.status != ProgressionStatus.ready);
    return BlocListener<ProgressionBloc, ProgressionState>(
      listenWhen: (a, b) =>
          a.status != ProgressionStatus.ready &&
          b.status == ProgressionStatus.ready,
      listener: (_, state) {
        if (!_nameEdited && state.profile.name != PlayerProfile.defaultName) {
          _nameController.text = state.profile.name;
        }
      },
      child: PopScope(
        canPop: first && !_busy,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _handleBack();
        },
        child: Scaffold(
          backgroundColor: context.worldPalette.bgDeep,
          body: Stack(
            children: [
              const Positioned.fill(child: OnboardingBackdrop()),
              SafeArea(
                child: AbsorbPointer(
                  absorbing: _busy,
                  child: Column(
                    children: [
                      if (MediaQuery.sizeOf(context).height -
                              MediaQuery.viewInsetsOf(context).bottom -
                              MediaQuery.paddingOf(context).vertical >=
                          140)
                        OnboardingHeader(
                          currentStep: _stage.index,
                          onBack: first ? null : _handleBack,
                          onLocale: () => _run(
                            () => settings.setLocale(
                              settings.state.localeCode == 'fa' ? 'en' : 'fa',
                            ),
                          ),
                        ),
                      if (waiting)
                        LinearProgressIndicator(
                          minHeight: 2,
                          semanticsLabel: context.l10n.loadingAdventure,
                        ),
                      Expanded(
                        child: OnboardingStepViewport(
                          stage: _stage,
                          child: _buildStep(settings, progress),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(SettingsCubit settings, ProgressionState progress) {
    final state = settings.state;
    switch (_stage) {
      case OnboardingStage.language:
        final native =
            state.nativeLanguageCode ??
            OnboardingLanguageCatalog.defaultNativeCode;
        final learning =
            state.learningLanguageCode ??
            OnboardingLanguageCatalog.defaultLearningCode;
        return LanguageStep(
          nativeCode: native,
          learningCode: learning,
          onNativeSelected: (code) =>
              _run(() => settings.selectNativeLanguage(code)),
          onLearningSelected: (code) =>
              _run(() => settings.selectLearningLanguage(code)),
          onContinue: () => _run(() async {
            if (!OnboardingLanguageCatalog.supports(native, learning)) return;
            if (state.nativeLanguageCode == null) {
              await settings.selectNativeLanguage(native);
            }
            if (state.learningLanguageCode == null) {
              await settings.selectLearningLanguage(learning);
            }
            await _goToStage(OnboardingStage.world);
          }),
        );
      case OnboardingStage.world:
        return WorldStep(
          selectedWorld: _world,
          onSelected: _selectWorld,
          onContinue: () => _run(() => _goToStage(OnboardingStage.hero)),
        );
      case OnboardingStage.hero:
        final world = _world ?? state.worldMode;
        final id =
            _choices[world] ?? progress.profile.activeCompanionIdFor(world);
        return HeroStep(
          world: world,
          nameController: _nameController,
          selectedCompanionId: id,
          onNameChanged: _nameChanged,
          onIdea: _suggestName,
          onCharacterSelected: (next) {
            _sfx(SoundEffect.pop);
            setState(() => _choices[world] = next);
            _rememberDraft();
          },
          onContinue: progress.status != ProgressionStatus.ready
              ? null
              : () => _run(() => _continueHero(world, id)),
        );
      case OnboardingStage.placement:
        return PlacementStep(
          currentLevel: state.userCefrLevel,
          placementDone: state.hasCompletedPlacement,
          onStartExam: () => _run(_startPlacementExam),
          onSkip: () => _run(_skipPlacement),
          onContinue: () => _run(() => _goToStage(OnboardingStage.account)),
        );
      case OnboardingStage.account:
        return AccountStep(
          onCreateAccount: () => _run(() => _openAuth(AuthMode.signUp)),
          onSignIn: () => _run(() => _openAuth(AuthMode.signIn)),
          onSkip: () => _run(() => _finishOnboarding(choseGuest: true)),
        );
    }
  }
}
