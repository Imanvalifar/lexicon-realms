import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/games/shared/components/floating_label.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/games/shared/components/particle_system_component.dart';
import 'package:lexicon_realms/features/games/shared/components/world_backdrop.dart';
import 'package:lexicon_realms/features/games/shared/game_layout.dart';
import 'package:lexicon_realms/features/games/shared/game_theme.dart';
import 'package:lexicon_realms/features/games/shared/round_memory.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'components/anvil_board.dart';
import 'components/letter_crystal.dart';

class SpellForgeGame extends FlameGame {
  SpellForgeGame({
    required this.sessionBloc,
    required this.audioService,
    required this.speechService,
    AppLocalizations? l10n,
    GameLayout? layout,
    this.worldMode = WorldMode.adult,
    PlayerProfile? playerProfile,
    RoundMemory? memory,
  }) : memory = memory ?? RoundMemory(),
       playerProfile = playerProfile ?? PlayerProfile.initial(),
       layout = layout ?? GameLayout.landscape(),
       _l10n = l10n ?? lookupAppLocalizations(const Locale('en')),
       super(
         camera: CameraComponent.withFixedResolution(
           width: (layout ?? GameLayout.landscape()).width,
           height: (layout ?? GameLayout.landscape()).height,
         ),
       );

  final GameSessionBloc sessionBloc;
  final AudioService audioService;
  final SpeechService speechService;
  final AppLocalizations _l10n;
  final GameLayout layout;
  final WorldMode worldMode;
  final PlayerProfile playerProfile;
  final RoundMemory memory;

  late final ParticlePoolComponent particles;
  late final AnvilBoard anvilBoard;
  late final LayeredHeroActor forgeHero;

  final List<LetterCrystal> _crystals = [];
  final List<LetterCrystal?> _slots = [];
  final List<Vector2> _slotCenters = [];

  int _loadedIndex = -1;
  bool _submitted = false;
  double _shakeTime = 0;
  double _errorFlash = 0;
  double _successGlow = 0;

  /// World Y for the anvil slots, sitting cleanly below the Flutter HUD.
  double hudBottomForForge(double h) =>
      layout.hudBottomY + math.min(88.0, _available * 0.21);

  double get _available =>
      math.max(1.0, size.y - layout.bottomInset - layout.hudBottomY);

  bool get showAnvil => _available >= 520;

  double get forgeShakeOffset =>
      _shakeTime > 0 ? math.sin(_shakeTime * 65) * 18 * _shakeTime : 0;
  double get forgeErrorFlash => _errorFlash;
  double get forgeSuccessGlow => _successGlow;

  /// Dynamic slot size so even 10+ letter words fit without overlapping.
  double get slotWidth {
    final len = math.max(1, _slotCenters.length);
    final maxAllowed = layout.contentWidth / len - 5;
    return math.max(10.0, math.min(84.0, math.min(maxAllowed, _available * 0.22)));
  }

  /// Slot centers in game-world coordinates.
  List<Vector2> get slotCenters => List.unmodifiable(_slotCenters);

  List<String> get currentLetters => [
    for (final c in _slots)
      if (c != null) c.char,
  ];

  static const List<Color> _gemColors = [
    Color(0xFF8B5CF6),
    Color(0xFF06B6D4),
    Color(0xFFEC4899),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
  ];

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.position = Vector2.zero();

    await world.add(
      WorldBackdrop(
        stageId: sessionBloc.state.config.stageId,
        style: BackdropStyle.crystal,
        layout: layout,
        worldMode: worldMode,
        priority: -1000,
      ),
    );
    particles = ParticlePoolComponent();
    anvilBoard = AnvilBoard();
    forgeHero = LayeredHeroActor(
      profile: playerProfile,
      worldMode: worldMode,
      actorSize: Vector2(96, 114),
    )..position = Vector2(size.x / 2 + 110, hudBottomForForge(size.y) + 132);
    await world.addAll([particles, anvilBoard, forgeHero]);
  }

  @override
  void update(double dt) {
    if (sessionBloc.state.phase == SessionPhase.paused) return;
    super.update(dt);
    if (_shakeTime > 0) _shakeTime = (_shakeTime - dt * 2.2).clamp(0.0, 1.0);
    if (_errorFlash > 0) _errorFlash = (_errorFlash - dt * 2).clamp(0.0, 1.0);
    if (_successGlow > 0) {
      _successGlow = (_successGlow - dt * 1.4).clamp(0.0, 1.0);
    }

    final state = sessionBloc.state;
    if (state.phase == SessionPhase.playing &&
        _loadedIndex != state.currentIndex) {
      _setupChallenge(state.currentChallenge);
    }
  }

  void _setupChallenge(Challenge? challenge) {
    _clearLetterComponents();
    _loadedIndex = sessionBloc.state.currentIndex;
    memory.begin(_loadedIndex);
    _submitted = false;
    _shakeTime = 0;
    _errorFlash = 0;
    if (challenge == null) return;

    final w = size.x;
    final h = size.y;
    final answerLen = challenge.correctAnswer.length;
    final maxSlotStep = layout.contentWidth / math.max(1, answerLen);
    final slotSpacing = math.min(answerLen >= 9 ? 88.0 : 102.0, maxSlotStep);
    final halfSpan = (answerLen - 1) * slotSpacing / 2;
    final startX = w / 2 - halfSpan;
    final slotY = hudBottomForForge(h);
    forgeHero.scale.setAll(0.74);
    forgeHero.position = Vector2(w / 2 + 110, showAnvil ? slotY + 152 : -160);

    for (var i = 0; i < answerLen; i++) {
      _slots.add(null);
      _slotCenters.add(Vector2(startX + i * slotSpacing, slotY));
    }

    final letters = challenge.options;
    final n = letters.length;
    final poolAreaTop = slotY + (showAnvil ? 158.0 : slotWidth * 0.95);
    final poolAreaHeight = math.max(1.0, h - layout.bottomInset - poolAreaTop);
    final columns = math.max(1, (layout.contentWidth / 102).floor());
    final rows = (n / columns).ceil().clamp(1, layout.isPortrait ? 4 : 2);
    final rowHeight = poolAreaHeight / rows;
    var letterIdx = 0;
    for (var r = 0; r < rows; r++) {
      final countInRow = ((n - letterIdx) / (rows - r)).ceil();
      final spacing = math.min(114.0, layout.contentWidth / math.max(1, countInRow));
      final rowStart = w / 2 - (countInRow - 1) * spacing / 2;
      final rowY = poolAreaTop + rowHeight * (r + 0.5);
      final crystalScale = math.min(1.08, math.min(spacing / 101, rowHeight / 117));

      for (var c = 0; c < countInRow; c++) {
        final ch = letterIdx < letters.length ? letters[letterIdx] : '';
        final home = Vector2(rowStart + c * spacing, rowY);
        final crystal = LetterCrystal(
          position: home,
          homePosition: home.clone(),
          char: ch,
          crystalColor: _gemColors[(letterIdx + r) % _gemColors.length],
        )..scale.setAll(crystalScale);
        _homePositions[crystal] = home.clone();
        _crystals.add(crystal);
        unawaited(Future<void>.value(world.add(crystal)));
        letterIdx++;
      }
    }
    for (final index in memory.picks) {
      final c = _crystals[index];
      final next = _slots.indexOf(null);
      _slots[next] = c;
      c.isConsumed = true;
      c.snapToSocket(_slotCenters[next]);
    }
  }

  bool get _active => !_submitted && _loadedIndex == sessionBloc.state.currentIndex &&
      sessionBloc.state.phase == SessionPhase.playing;

  bool guideFor(String char) {
    if (!memory.guide || !_active) return false;
    final index = _slots.indexOf(null);
    return index >= 0 && sessionBloc.state.currentChallenge!.correctAnswer[index] == char;
  }

  void trace(Offset from, Offset to) {
    if (!_active) return;
    for (final c in _crystals) {
      if (c.isConsumed) continue;
      final bounds = Rect.fromCenter(
        center: Offset(c.position.x, c.position.y),
        width: c.size.x * c.scale.x * 0.78,
        height: c.size.y * c.scale.y * 0.75,
      );
      if (!bounds.contains(from) && bounds.contains(to)) {
        onCrystalTapped(c);
        return;
      }
    }
  }

  void _clearLetterComponents() {
    for (final c in _crystals) {
      if (c.isMounted) c.removeFromParent();
    }
    _crystals.clear();
    _homePositions.clear();
    _slots.clear();
    _slotCenters.clear();
  }

  void onCrystalTapped(LetterCrystal crystal) {
    if (!_active || crystal.isConsumed) {
      return;
    }
    final freeIndex = _slots.indexOf(null);
    if (freeIndex < 0) return;

    final answer = sessionBloc.state.currentChallenge!.correctAnswer;
    if (!memory.accept(children: worldMode.isChildren,
        matches: answer[freeIndex] == crystal.char)) {
      audioService.playSfx(SoundEffect.tap);
      return;
    }
    memory.picks.add(_crystals.indexOf(crystal));
    _slots[freeIndex] = crystal;
    crystal.isConsumed = true;
    crystal.homePosition.setFrom(_slotCenters[freeIndex]);
    audioService.playSfx(SoundEffect.pop, volume: 0.75);
    particles.burst(
      _slotCenters[freeIndex],
      color: crystal.crystalColor,
      count: 10,
      speed: 150,
    );

    if (!_slots.contains(null)) {
      _evaluateWord();
    }
  }

  void onSocketTapped(int index) {
    if (!_active) return;
    if (index < 0 || index >= _slots.length) return;
    final crystal = _slots[index];
    if (crystal == null) return;

    crystal.isConsumed = false;
    crystal.resetHome(_originalHome(crystal));
    _slots.removeAt(index);
    _slots.add(null);
    _compactSlots();
    audioService.playSfx(SoundEffect.tap, volume: 0.8);
  }

  void _compactSlots() {
    memory.clean = false;
    memory.guide = false;
    memory.picks
      ..clear()
      ..addAll(_slots.whereType<LetterCrystal>().map((c) => _crystals.indexOf(c)));
    final nonNull = _slots.whereType<LetterCrystal>().toList();
    _slots
      ..clear()
      ..addAll(nonNull)
      ..addAll(List.filled(currentAnswerLength - nonNull.length, null));
    for (var i = 0; i < nonNull.length && i < _slotCenters.length; i++) {
      nonNull[i].homePosition.setFrom(_slotCenters[i]);
    }
  }

  int get currentAnswerLength =>
      sessionBloc.state.currentChallenge?.correctAnswer.length ?? 0;

  void _evaluateWord() {
    final challenge = sessionBloc.state.currentChallenge;
    if (challenge == null) return;
    _submitted = true;
    final built = currentLetters.join('');

    if (built == challenge.correctAnswer) {
      _successGlow = 1.0;
      forgeHero.celebrate();
      audioService.playSfx(SoundEffect.forge, volume: 0.95);
      audioService.playSfx(SoundEffect.correct, volume: 0.9);
      unawaited(speechService.speak(challenge.correctAnswer));
      for (final center in _slotCenters) {
        particles.burst(
          center,
          color: GamePalette.gold,
          secondaryColor: GamePalette.cyan,
          count: 22,
          speed: 420,
        );
      }
      world.add(
        FloatingLabel(
          position: Vector2(size.x / 2, hudBottomForForge(size.y) + 60),
          text: _l10n.floatForged(sessionBloc.state.multiplier * 100 + (memory.clean ? 35 : 0)),
          color: GamePalette.gold,
          fontSize: 42,
        ),
      );
      // Brief visual pause via feedback phase in bloc
      sessionBloc.add(AnswerSubmitted(
        isCorrect: true,
        challengeIndex: _loadedIndex,
        userAnswer: built,
        bonusPoints: memory.clean ? 35 : 0,
      ));
    } else {
      _shakeTime = worldMode.isChildren ? 0 : 0.5;
      _errorFlash = 1.0;
      audioService.playSfx(SoundEffect.wrong, volume: 0.85);
      particles.burst(
        Vector2(size.x / 2, hudBottomForForge(size.y)),
        color: GamePalette.coral,
        count: 30,
        speed: 320,
      );
      // Return placed letters cleanly to the crystal pool during feedback
      for (final c in _slots.whereType<LetterCrystal>()) {
        c.resetHome(_originalHome(c));
      }
      for (var i = 0; i < _slots.length; i++) {
        _slots[i] = null;
      }
      sessionBloc.add(AnswerSubmitted(
        isCorrect: false,
        challengeIndex: _loadedIndex,
        userAnswer: built,
      ));
    }
  }

  void backspace() {
    if (!_active) return;
    for (var i = _slots.length - 1; i >= 0; i--) {
      final c = _slots[i];
      if (c != null) {
        c.isConsumed = false;
        c.resetHome(_originalHome(c));
        _slots.removeAt(i);
        _slots.add(null);
        _compactSlots();
        audioService.playSfx(SoundEffect.tap, volume: 0.7);
        return;
      }
    }
  }

  final Map<LetterCrystal, Vector2> _homePositions = {};

  Vector2 _originalHome(LetterCrystal c) => _homePositions[c] ?? c.homePosition;

  void typeLetterFromKeyboard(String char) {
    if (!_active) return;
    final lower = char.toLowerCase();
    for (final crystal in _crystals) {
      if (!crystal.isConsumed && crystal.char == lower) {
        onCrystalTapped(crystal);
        return;
      }
    }
  }

  void useHint() {
    if (!_active) return;
    final answer =
        sessionBloc.state.currentChallenge?.correctAnswer.toLowerCase() ?? '';
    if (answer.isEmpty) return;

    // Find first slot that does not match target character
    for (var i = 0; i < answer.length; i++) {
      final placed = _slots[i]?.char;
      if (placed != answer[i]) {
        if (placed != null) {
          final wrongCrystal = _slots[i]!;
          wrongCrystal.isConsumed = false;
          wrongCrystal.resetHome(_originalHome(wrongCrystal));
          _slots.removeAt(i);
          _slots.add(null);
          _compactSlots();
          // Retry search after removal shifted subsequent slots
          return useHint();
        }
        for (final crystal in _crystals) {
          if (!crystal.isConsumed && crystal.char == answer[i]) {
            memory.clean = false;
            sessionBloc.add(const HintUsed());
            audioService.playSfx(SoundEffect.coin, volume: 0.85);
            onCrystalTapped(crystal);
            return;
          }
        }
      }
    }
  }
}
