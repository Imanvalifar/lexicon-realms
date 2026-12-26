import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/games/shared/components/floating_label.dart';
import 'package:lexicon_realms/features/games/shared/components/particle_system_component.dart';
import 'package:lexicon_realms/features/games/shared/components/world_backdrop.dart';
import 'package:lexicon_realms/features/games/shared/game_layout.dart';
import 'package:lexicon_realms/features/games/shared/game_theme.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'components/player_catcher.dart';
import 'components/word_bubble.dart';

class WordCatcherGame extends FlameGame
    with HasCollisionDetection, DragCallbacks {
  WordCatcherGame({
    required this.sessionBloc,
    required this.audioService,
    required this.speechService,
    AppLocalizations? l10n,
    GameLayout? layout,
    this.worldMode = WorldMode.adult,
    PlayerProfile? playerProfile,
  }) : playerProfile = playerProfile ?? PlayerProfile.initial(),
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
  final GameLayout layout;
  final AppLocalizations _l10n;
  final WorldMode worldMode;
  final PlayerProfile playerProfile;

  late final PlayerCatcher player;
  late final ParticlePoolComponent particles;
  final List<WordBubble> _activeBubbles = [];

  int _scheduledIndex = -1;
  double _spawnTimer = -1;
  bool _acceptingCollisions = false;
  int _colorSeed = 0;
  final math.Random _rng = math.Random();

  static const List<Color> _bubbleColors = [
    Color(0xFF7C3AED),
    Color(0xFF0891B2),
    Color(0xFFDB2777),
    Color(0xFFD97706),
    Color(0xFF059669),
  ];

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.position = Vector2.zero();

    await world.add(
      WorldBackdrop(
        stageId: sessionBloc.state.config.stageId,
        style: BackdropStyle.woods,
        layout: layout,
        worldMode: worldMode,
        priority: -1000,
      ),
    );
    particles = ParticlePoolComponent();
    await world.add(particles);
    player = PlayerCatcher(profile: playerProfile, worldMode: worldMode)
      ..position = Vector2(size.x / 2, layout.groundY)
      ..targetX = size.x / 2;
    await world.add(player);
  }

  @override
  void update(double dt) {
    super.update(dt);
    final state = sessionBloc.state;

    if (state.phase != SessionPhase.playing) {
      if (state.phase == SessionPhase.feedback ||
          state.phase == SessionPhase.countdown) {
        _acceptingCollisions = false;
      }
      return;
    }

    if (_scheduledIndex != state.currentIndex) {
      _clearBubbles();
      _scheduledIndex = state.currentIndex;
      _acceptingCollisions = false;
      _spawnTimer = 0.45; // Brief breather before the new wave enters
    }

    if (_spawnTimer >= 0) {
      _spawnTimer -= dt;
      if (_spawnTimer <= 0) {
        _spawnTimer = -1;
        _spawnWave(state.currentChallenge);
        _acceptingCollisions = true;
      }
    }
  }

  void _clearBubbles() {
    for (final b in List<WordBubble>.of(_activeBubbles)) {
      if (b.isMounted) b.removeFromParent();
    }
    _activeBubbles.clear();
  }

  void _spawnWave(Challenge? challenge) {
    if (challenge == null) return;
    final options = [...challenge.options];
    final count = options.length.clamp(2, 4);
    final padX = layout.isPortrait ? 88.0 : 140.0;
    final usableWidth = math.max(240.0, size.x - padX * 2);
    final laneWidth = usableWidth / count;
    for (var i = options.length - 1; i > 0; i--) {
      final j = _rng.nextInt(i + 1);
      final tmp = options[i];
      options[i] = options[j];
      options[j] = tmp;
    }

    final lanes = List.generate(count, (i) => i)..shuffle(_rng);
    // Start just above the visible playfield (below HUD) so bubbles enter
    // immediately in view rather than falling invisibly behind the PromptCard.
    final spawnTopY = layout.hudBottomY - 24;
    final verticalGap = layout.isPortrait ? 145.0 : 118.0;
    final playSpan = math.max(320.0, layout.groundY - layout.hudBottomY);
    final heightScale = (playSpan / 460.0).clamp(0.75, 1.8);

    for (var i = 0; i < count; i++) {
      final option = options[i];
      final lane = lanes[i];
      final cx = padX + laneWidth * lane + laneWidth / 2;
      final rank = lanes.indexOf(i);
      final cy = spawnTopY - rank * verticalGap - _rng.nextDouble() * 24;
      final speed = (108.0 + _rng.nextDouble() * 20.0) * heightScale;
      final color = _bubbleColors[(_colorSeed + i) % _bubbleColors.length];
      final bubble = WordBubble(
        position: Vector2(cx, cy),
        word: option,
        baseFallSpeed: speed,
        tint: color,
      );
      _activeBubbles.add(bubble);
      unawaited(Future<void>.value(world.add(bubble)));
    }
    _colorSeed += 3;
  }

  void handleBubbleCaught(WordBubble bubble) {
    if (!_acceptingCollisions ||
        sessionBloc.state.phase != SessionPhase.playing) {
      return;
    }
    _acceptingCollisions = false;
    _activeBubbles.remove(bubble);

    final isCorrect =
        bubble.word == sessionBloc.state.currentChallenge?.correctAnswer;
    audioService.playSfx(SoundEffect.pop, volume: 0.85);
    particles.burst(
      bubble.position,
      color: bubble.tint,
      secondaryColor: Colors.white,
      count: 22,
      speed: 300,
    );

    if (isCorrect) {
      player.celebrate();
      final answer =
          sessionBloc.state.currentChallenge?.correctAnswer ?? bubble.word;
      unawaited(speechService.speak(answer));
      audioService.playSfx(SoundEffect.correct, volume: 0.9);
      particles.burst(
        player.position - Vector2(0, 40),
        color: GamePalette.gold,
        secondaryColor: GamePalette.cyan,
        count: 38,
        speed: 420,
      );
      world.add(
        FloatingLabel(
          position: Vector2(bubble.position.x, bubble.position.y - 20),
          text: '+${sessionBloc.state.multiplier * 100}',
          color: GamePalette.gold,
        ),
      );
    } else {
      audioService.playSfx(SoundEffect.wrong, volume: 0.8);
      particles.burst(
        bubble.position,
        color: GamePalette.coral,
        count: 26,
        speed: 280,
      );
    }

    _clearBubbles();
    sessionBloc.add(AnswerSubmitted(isCorrect: isCorrect));
  }

  void handleBubbleMissed(WordBubble bubble) {
    _activeBubbles.remove(bubble);
    if (!_acceptingCollisions ||
        sessionBloc.state.phase != SessionPhase.playing) {
      return;
    }
    final challenge = sessionBloc.state.currentChallenge;
    if (challenge == null) return;
    final isCorrectBubble = bubble.word == challenge.correctAnswer;
    if (isCorrectBubble) {
      _acceptingCollisions = false;
      audioService.playSfx(SoundEffect.wrong, volume: 0.8);
      world.add(
        FloatingLabel(
          position: Vector2(size.x / 2, size.y - 220),
          text: _l10n.floatMissed,
          color: GamePalette.coral,
        ),
      );
      _clearBubbles();
      sessionBloc.add(const AnswerSubmitted(isCorrect: false));
    } else {
      particles.burst(
        Vector2(bubble.position.x, size.y - 20),
        color: bubble.tint,
        count: 10,
        speed: 160,
      );
    }
  }

  void useHintRevealCorrect() {
    final challenge = sessionBloc.state.currentChallenge;
    if (challenge == null || sessionBloc.state.phase != SessionPhase.playing) {
      return;
    }
    if (_activeBubbles.isEmpty) {
      // If still in the 0.45s breather, spawn immediately so the hint is never wasted.
      _spawnTimer = -1;
      _spawnWave(challenge);
      _acceptingCollisions = true;
    }
    sessionBloc.add(const HintUsed());
    audioService.playSfx(SoundEffect.coin, volume: 0.8);
    unawaited(speechService.speak(challenge.correctAnswer));
    for (final b in _activeBubbles) {
      if (b.word == challenge.correctAnswer) {
        b.markHinted();
        particles.burst(
          b.position,
          color: GamePalette.gold,
          count: 44,
          speed: 260,
          gravity: 40,
        );
        world.add(
          FloatingLabel(
            position: b.position - Vector2(0, 70),
            text: _l10n.floatCatchThis,
            color: GamePalette.gold,
            fontSize: 30,
          ),
        );
      }
    }
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    player.targetX = camera.globalToLocal(event.canvasPosition).x;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    player.targetX = camera.globalToLocal(event.canvasEndPosition).x;
  }

  void setKeyboardDirection(int direction) {
    player.keyboardDirection = direction;
  }
}
