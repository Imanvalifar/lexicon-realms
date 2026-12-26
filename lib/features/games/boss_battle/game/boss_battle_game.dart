import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/games/shared/components/floating_label.dart';
import 'package:lexicon_realms/features/games/shared/components/glow_button.dart';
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

import 'components/babel_boss.dart';
import 'components/hero_mage.dart';

class BossBattleGame extends FlameGame {
  BossBattleGame({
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
  final AppLocalizations _l10n;
  final GameLayout layout;
  final WorldMode worldMode;
  final PlayerProfile playerProfile;

  /// World Y of the arena floor where hero and boss stand, cleanly below HUD
  /// and above the 2x2 answer grid.
  double get arenaFloorY {
    final answerTop = size.y - (layout.isPortrait ? 216.0 : 206.0);
    final mid = layout.hudBottomY + (answerTop - layout.hudBottomY) * 0.86;
    return mid.clamp(layout.hudBottomY + 130.0, answerTop - 16.0);
  }

  double get heroX => layout.isPortrait ? size.x * 0.24 : size.x * 0.16;
  double get bossX => layout.isPortrait ? size.x * 0.76 : size.x * 0.84;
  double get actorY => arenaFloorY + 4;

  late final ParticlePoolComponent particles;
  late final HeroMage hero;
  late final BabelBoss boss;
  late final _BoltLayer _boltLayer;

  final List<GlowButton> _buttons = [];
  final List<_SpellBolt> _bolts = [];

  int _loadedIndex = -1;
  bool _roundResolved = false;
  double _turnTimeLeft = 30;
  double _turnTimeTotal = 30;
  double _screenShake = 0;

  void triggerScreenShake([double strength = 0.45]) {
    _screenShake = math.max(_screenShake, strength);
  }

  double get turnSecondsLeft => _turnTimeLeft.clamp(0.0, _turnTimeTotal);
  double get turnSecondsTotal => _turnTimeTotal;
  double get turnProgressRatio =>
      (_turnTimeLeft / _turnTimeTotal).clamp(0.0, 1.0);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.position = Vector2.zero();

    await world.add(
      WorldBackdrop(
        stageId: sessionBloc.state.config.stageId,
        style: BackdropStyle.citadel,
        layout: layout,
        worldMode: worldMode,
        priority: -1000,
      ),
    );
    await world.add(_ArenaFloor(this)..priority = -400);
    await world.add(_TurnTimerBar(this)..priority = 90);
    particles = ParticlePoolComponent();
    _boltLayer = _BoltLayer(this)..priority = 95;
    hero = HeroMage(profile: playerProfile, worldMode: worldMode)
      ..position = Vector2(heroX, actorY);
    boss = BabelBoss(
      children: worldMode.isChildren,
      playerLevel: playerProfile.level,
      stageId: sessionBloc.state.config.stageId,
    )
      ..position = Vector2(bossX, actorY);
    await world.addAll([particles, _boltLayer, hero, boss]);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_screenShake > 0) {
      _screenShake = (_screenShake - dt * 2.4).clamp(0.0, 1.0);
      final mag = _screenShake * 12;
      camera.viewfinder.position = Vector2(
        math.sin(_screenShake * 70) * mag,
        math.cos(_screenShake * 55) * mag * 0.6,
      );
    } else if (camera.viewfinder.position != Vector2.zero()) {
      camera.viewfinder.position = Vector2.zero();
    }

    final state = sessionBloc.state;
    boss.hpRatio = state.bossHpRatio;

    // Sync button enabled state with phase
    final canInteract = state.phase == SessionPhase.playing && !_roundResolved;
    for (final b in _buttons) {
      if (!canInteract) b.enabled = false;
    }

    if (state.phase == SessionPhase.playing) {
      if (_loadedIndex != state.currentIndex) {
        _setupQuestion(state.currentChallenge);
      }
      _turnTimeLeft -= dt;
      if (_turnTimeLeft <= 0 && !_roundResolved) {
        _resolveAnswer('', timedOut: true);
      }
    }

    // Advance projectiles
    for (final bolt in List<_SpellBolt>.of(_bolts)) {
      bolt.elapsed += dt;
      final t = (bolt.elapsed / bolt.duration).clamp(0.0, 1.0);
      final curved = Curves.easeInQuad.transform(t);
      bolt.current =
          bolt.start +
          (bolt.end - bolt.start) * curved +
          Vector2(0, math.sin(t * math.pi) * bolt.arcHeight);
      // Trail particles
      if (math.Random().nextDouble() < 0.6) {
        particles.burst(
          bolt.current,
          color: bolt.color,
          count: 2,
          speed: 45,
          gravity: 0,
        );
      }
      if (t >= 1.0) {
        _bolts.remove(bolt);
        bolt.onArrive();
      }
    }
  }

  void _setupQuestion(Challenge? challenge) {
    for (final b in _buttons) {
      if (b.isMounted) b.removeFromParent();
    }
    _buttons.clear();
    _loadedIndex = sessionBloc.state.currentIndex;
    _roundResolved = false;
    _turnTimeTotal = sessionBloc.state.difficulty.turnSeconds.toDouble();
    _turnTimeLeft = _turnTimeTotal;
    if (challenge == null) return;

    final options = challenge.options.take(4).toList();
    final fontSize =
        challenge.kind == ChallengeKind.cloze &&
            options.any((o) => o.length > 18)
        ? (layout.isPortrait ? 18.0 : 20.0)
        : (layout.isPortrait ? 20.0 : 24.0);
    final w = size.x;
    final h = size.y;
    final gap = layout.isPortrait ? 16.0 : 40.0;
    final sidePad = layout.isPortrait ? 24.0 : 140.0;
    final btnW = (w - sidePad * 2 - gap) / 2;
    final btnH = layout.isPortrait ? 78.0 : 72.0;
    const rowGap = 14.0;
    final bottomPad = layout.bottomInset + 22.0;
    final row0Y = h - bottomPad - btnH * 2 - rowGap;
    final row1Y = h - bottomPad - btnH;
    final positions = [
      Vector2(sidePad, row0Y),
      Vector2(sidePad + btnW + gap, row0Y),
      Vector2(sidePad, row1Y),
      Vector2(sidePad + btnW + gap, row1Y),
    ];
    for (var i = 0; i < options.length && i < 4; i++) {
      final opt = options[i];
      final btn = GlowButton(
        position: positions[i].clone(),
        size: Vector2(btnW, btnH),
        label: opt,
        fontSize: fontSize,
        color: const Color(0xFF2E1065),
        borderRadius: 20,
        onPressed: () {
          if (i < _buttons.length) onOptionPressed(i);
        },
      );
      _buttons.add(btn);
      unawaited(Future<void>.value(world.add(btn)));
    }
  }

  void onOptionPressed(int index) {
    if (index < 0 || index >= _buttons.length) return;
    final btn = _buttons[index];
    if (!btn.enabled ||
        sessionBloc.state.phase != SessionPhase.playing ||
        _roundResolved) {
      return;
    }
    _resolveAnswer(btn.label, pressedButton: btn);
  }

  void _resolveAnswer(
    String answer, {
    GlowButton? pressedButton,
    bool timedOut = false,
  }) {
    final challenge = sessionBloc.state.currentChallenge;
    if (challenge == null || _roundResolved) return;
    _roundResolved = true;
    for (final b in _buttons) {
      b.enabled = false;
    }

    final isCorrect = !timedOut && answer == challenge.correctAnswer;
    for (final b in _buttons) {
      if (b.label == challenge.correctAnswer) {
        b.highlightCorrect = true;
      }
    }
    if (pressedButton != null && !isCorrect) {
      pressedButton.highlightWrong = true;
      pressedButton.shake();
    }

    final heroOrigin = Vector2(hero.position.x + 60, hero.position.y - 150);
    final bossOrigin = Vector2(boss.position.x - 70, boss.position.y - 170);
    final bossTarget = Vector2(boss.position.x - 10, boss.position.y - 140);
    final heroTarget = Vector2(hero.position.x + 10, hero.position.y - 110);

    if (isCorrect) {
      hero.cast();
      audioService.playSfx(SoundEffect.spellCast, volume: 0.95);
      unawaited(speechService.speak(challenge.spokenText));
      _bolts.add(
        _SpellBolt(
          start: heroOrigin,
          end: bossTarget,
          color: GamePalette.cyan,
          secondaryColor: GamePalette.gold,
          arcHeight: -80,
          onArrive: () {
            boss.takeHit();
            triggerScreenShake(0.45);
            audioService.playSfx(SoundEffect.bossHit, volume: 0.95);
            particles.burst(
              bossTarget,
              color: GamePalette.gold,
              secondaryColor: GamePalette.cyan,
              count: 52,
              speed: 460,
            );
            world.add(
              FloatingLabel(
                position: Vector2(boss.position.x, boss.position.y - 260),
                text: _l10n.floatCrit(1200 * sessionBloc.state.multiplier),
                color: GamePalette.gold,
                fontSize: 38,
              ),
            );
          },
        ),
      );
    } else {
      boss.performAttack();
      audioService.playSfx(SoundEffect.wrong, volume: 0.85);
      _bolts.add(
        _SpellBolt(
          start: bossOrigin,
          end: heroTarget,
          color: GamePalette.coral,
          secondaryColor: const Color(0xFF7F1D1D),
          arcHeight: -50,
          onArrive: () {
            hero.takeDamage();
            triggerScreenShake(0.35);
            audioService.playSfx(SoundEffect.bossHit, volume: 0.7);
            particles.burst(
              heroTarget,
              color: GamePalette.coral,
              count: 34,
              speed: 340,
            );
            world.add(
              FloatingLabel(
                position: Vector2(hero.position.x, hero.position.y - 210),
                text: timedOut ? _l10n.floatTimeUp : _l10n.floatHeartLost,
                color: GamePalette.coral,
                fontSize: 32,
              ),
            );
          },
        ),
      );
    }

    sessionBloc.add(AnswerSubmitted(isCorrect: isCorrect));
  }

  /// Hint removes up to two incorrect answer runes from the board.
  void useHint() {
    if (sessionBloc.state.phase != SessionPhase.playing || _roundResolved) {
      return;
    }
    final challenge = sessionBloc.state.currentChallenge;
    if (challenge == null) return;
    var removed = 0;
    for (final b in _buttons) {
      if (b.enabled && b.label != challenge.correctAnswer && removed < 2) {
        b.enabled = false;
        particles.burst(
          b.position + Vector2(b.size.x / 2, b.size.y / 2),
          color: GamePalette.violet,
          count: 18,
          speed: 200,
        );
        removed++;
      }
    }
    if (removed > 0) {
      sessionBloc.add(const HintUsed());
      audioService.playSfx(SoundEffect.coin, volume: 0.85);
      unawaited(speechService.speak(challenge.spokenText));
    }
  }
}

class _ArenaFloor extends Component {
  _ArenaFloor(this.game);

  final BossBattleGame game;

  @override
  void render(Canvas canvas) {
    final y = game.arenaFloorY;
    final w = game.size.x;
    canvas.drawRect(
      Rect.fromLTWH(0, y, w, 26),
      Paint()..color = const Color(0xFF3B0764).withValues(alpha: 0.55),
    );
    canvas.drawLine(
      Offset(0, y + 1),
      Offset(w, y + 1),
      Paint()
        ..color = const Color(0xFF8B5CF6).withValues(alpha: 0.6)
        ..strokeWidth = 3,
    );
  }
}

class _TurnTimerBar extends Component {
  _TurnTimerBar(this.game);

  final BossBattleGame game;

  @override
  void render(Canvas canvas) {
    final barWidth = game.layout.isPortrait ? game.size.x * 0.54 : 520.0;
    final left = (game.size.x - barWidth) / 2;
    // Place timer bar cleanly just below HUD, above the characters.
    final top = game.layout.hudBottomY + 12;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, barWidth, 12),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = const Color(0xFF1E1B4B).withValues(alpha: 0.85),
    );
    final ratio = game.turnProgressRatio;
    if (ratio > 0.005) {
      final fillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barWidth * ratio, 12),
        const Radius.circular(6),
      );
      final color = ratio > 0.5
          ? GamePalette.cyan
          : ratio > 0.25
          ? GamePalette.gold
          : GamePalette.coral;
      canvas.drawRRect(fillRect, Paint()..color = color);
    }
  }
}

class _BoltLayer extends Component {
  _BoltLayer(this.game);

  final BossBattleGame game;

  @override
  void render(Canvas canvas) {
    for (final b in game._bolts) {
      canvas.drawCircle(
        Offset(b.current.x, b.current.y),
        32,
        Paint()..color = b.color.withValues(alpha: 0.22),
      );
      canvas.drawCircle(
        Offset(b.current.x, b.current.y),
        19,
        Paint()..color = b.color,
      );
      canvas.drawCircle(
        Offset(b.current.x, b.current.y),
        9,
        Paint()..color = Colors.white,
      );
    }
  }
}

class _SpellBolt {
  _SpellBolt({
    required this.start,
    required this.end,
    required this.color,
    required this.secondaryColor,
    required this.arcHeight,
    required this.onArrive,
  }) : current = start.clone();

  final Vector2 start;
  final Vector2 end;
  final Color color;
  final Color secondaryColor;
  final double arcHeight;
  final VoidCallback onArrive;
  final double duration = 0.44;

  double elapsed = 0;
  Vector2 current;
}
