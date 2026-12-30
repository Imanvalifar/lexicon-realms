import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/games/shared/components/floating_label.dart';
import 'package:lexicon_realms/features/games/shared/components/glow_button.dart';
import 'package:lexicon_realms/features/games/shared/components/particle_system_component.dart';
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

  // The HUD, buttons and actors share one budget, even in a short window.
  double get _room => math.max(1.0, size.y - layout.bottomInset - layout.hudBottomY);
  bool get _singleRow => layout.isLandscape && layout.contentWidth > 900 && _room < 470;
  double get _buttonH => math.min(_singleRow ? 102.0 : 90.0,
      _room * (_singleRow ? 0.30 : 0.20));
  double get _answerTop => size.y - layout.bottomInset - 14 -
      (_singleRow ? _buttonH : _buttonH * 2 + 12);
  double get arenaFloorY => layout.hudBottomY +
      math.max(1.0, _answerTop - layout.hudBottomY - 20) * 0.92;
  double get _actorScale =>
      ((arenaFloorY - layout.hudBottomY - 26) / 265).clamp(0.1, 1.0);

  double get heroX => layout.isPortrait ? size.x * 0.24 : size.x * 0.16;
  double get bossX => layout.isPortrait ? size.x * 0.76 : size.x * 0.84;
  double get actorY => arenaFloorY + 4;

  late final ParticlePoolComponent particles;
  late final HeroMage hero;
  late final BabelBoss boss;
  late final _BoltLayer _boltLayer;

  final List<GlowButton> _buttons = [];
  final List<_SpellBolt> _bolts = [];

  final _random = math.Random();
  int _loadedIndex = -1;
  bool get _active => sessionBloc.state.phase == SessionPhase.playing &&
      sessionBloc.state.currentIndex == _loadedIndex && !_roundResolved;

  double get pulse => (math.cos(memory.rhythm * math.pi * 2) + 1) * 0.5;
  bool get inWindow => pulse >= (worldMode.isChildren ? 0.50 : 0.85);
  int get focusBonus => memory.charged == true && memory.hidden.isEmpty ? 50 : 0;

  void focusStar() {
    if (!_active || memory.charged != null || memory.hidden.isNotEmpty) return;
    if (inWindow) {
      memory.charged = true;
      audioService.playSfx(SoundEffect.coin);
      particles.burst(Vector2(size.x / 2, (arenaFloorY + layout.hudBottomY) / 2),
          color: GamePalette.gold, count: 18, speed: 160);
    } else {
      if (!worldMode.isChildren) memory.charged = false;
      audioService.playSfx(SoundEffect.tap);
    }
  }

  bool _roundResolved = false;
  double _turnTimeLeft = 30;
  double _turnTimeTotal = 30;
  double _screenShake = 0;

  void triggerScreenShake([double strength = 0.45]) {
    if (!worldMode.isChildren) _screenShake = math.max(_screenShake, strength);
  }

  double get turnSecondsLeft => _turnTimeLeft.clamp(0.0, _turnTimeTotal);
  double get turnSecondsTotal => _turnTimeTotal;
  double get turnProgressRatio =>
      (_turnTimeLeft / _turnTimeTotal).clamp(0.0, 1.0);

  // The host paints the cached landscape below this transparent playfield.
  @override
  Color backgroundColor() => Colors.transparent;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.position = Vector2.zero();

    await world.add(_ArenaFloor(this)..priority = -400);
    if (!sessionBloc.isPractice) {
      await world.add(_TurnTimerBar(this)..priority = 90);
    }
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
    hero.scale.setAll(_actorScale);
    boss.scale.setAll(_actorScale);
    await world.addAll([particles, _boltLayer, hero, boss, _FocusStar(this)]);
  }

  @override
  void update(double dt) {
    if (sessionBloc.state.phase == SessionPhase.paused) return;
    super.update(dt);

    if (_screenShake > 0) {
      _screenShake = (_screenShake - dt * 2.4).clamp(0.0, 1.0);
      final mag = _screenShake * 12;
      camera.viewfinder.position = Vector2(
        math.sin(_screenShake * 70) * mag,
        math.cos(_screenShake * 55) * mag * 0.6,
      );
    } else if (camera.viewfinder.position.length2 > 0) {
      camera.viewfinder.position.setZero();
    }

    final state = sessionBloc.state;
    boss.hpRatio = state.bossHpRatio;

    if (state.phase == SessionPhase.playing && _loadedIndex != state.currentIndex) {
      _setupQuestion(state.currentChallenge);
    }
    for (var i = 0; i < _buttons.length; i++) {
      _buttons[i].enabled = _active && !memory.hidden.contains(i);
    }
    if (_active) {
      final period = worldMode.isChildren ? 4.0 : (boss.hpRatio < 0.5 ? 1.55 : 2.2);
      memory.rhythm = (memory.rhythm + dt / period) % 1;
      if (!sessionBloc.isPractice && _turnTimeLeft > 0) {
        _turnTimeLeft = math.max(0.0, _turnTimeLeft - dt);
        memory.seconds = _turnTimeLeft;
        if (_turnTimeLeft == 0) {
          if (worldMode.isChildren) {
            useHint();
          } else {
            _resolveAnswer('', timedOut: true);
          }
        }
      }
    }

    for (var i = _bolts.length - 1; i >= 0; i--) {
      final bolt = _bolts[i];
      bolt.elapsed += dt;
      final t = (bolt.elapsed / bolt.duration).clamp(0.0, 1.0);
      final curved = Curves.easeInQuad.transform(t);
      bolt.current =
          bolt.start +
          (bolt.end - bolt.start) * curved +
          Vector2(0, math.sin(t * math.pi) * bolt.arcHeight);
      // Trail particles
      if (_random.nextDouble() < 0.6) {
        particles.burst(
          bolt.current,
          color: bolt.color,
          count: 2,
          speed: 45,
          gravity: 0,
        );
      }
      if (t >= 1.0) {
        _bolts.removeAt(i);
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
    memory.begin(_loadedIndex);
    _roundResolved = false;
    _turnTimeTotal = sessionBloc.state.difficulty.turnSeconds.toDouble();
    _turnTimeLeft = memory.seconds ?? _turnTimeTotal;
    if (challenge == null) return;

    final options = challenge.options.take(4).toList();
    if (options.isNotEmpty && !options.contains(challenge.correctAnswer)) {
      options.last = challenge.correctAnswer;
    }
    final long = options.any((o) => o.length > 18);
    final fontSize = long ? 22.0 : 29.0;
    final columns = _singleRow ? math.max(1, options.length) : 2;
    const gap = 14.0;
    final btnW = (layout.contentWidth - gap * (columns - 1)) / columns;
    final btnH = _buttonH;
    for (var i = 0; i < options.length && i < 4; i++) {
      final opt = options[i];
      final btn = GlowButton(
        position: Vector2(
          layout.padX + i % columns * (btnW + gap),
          _answerTop + (i ~/ columns) * (btnH + 12),
        ),
        size: Vector2(btnW, btnH),
        label: opt,
        fontSize: fontSize,
        color: worldMode.isChildren ? const Color(0xFF247982) : const Color(0xFF2E1065),
        borderRadius: 20,
        onPressed: () {
          if (i < _buttons.length) onOptionPressed(i);
        },
      );
      btn.enabled = !memory.hidden.contains(i);
      _buttons.add(btn);
      unawaited(Future<void>.value(world.add(btn)));
    }
  }

  void onOptionPressed(int index) {
    if (index < 0 || index >= _buttons.length) return;
    final btn = _buttons[index];
    if (!btn.enabled || !_active) {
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
    final charged = focusBonus > 0;
    for (final b in _buttons) {
      if (b.label == challenge.correctAnswer) {
        b.highlightCorrect = true;
      }
    }
    if (pressedButton != null && !isCorrect) {
      pressedButton.highlightWrong = true;
      if (!worldMode.isChildren) pressedButton.shake();
    }

    final heroOrigin = Vector2(hero.position.x + 60, hero.position.y - 150 * _actorScale);
    final bossOrigin = Vector2(boss.position.x - 70, boss.position.y - 170 * _actorScale);
    final bossTarget = Vector2(boss.position.x - 10, boss.position.y - 140 * _actorScale);
    final heroTarget = Vector2(hero.position.x + 10, hero.position.y - 110 * _actorScale);

    if (isCorrect) {
      hero.cast();
      audioService.playSfx(SoundEffect.spellCast, volume: 0.95);
      if (!sessionBloc.isPractice) {
        unawaited(speechService.speak(challenge.spokenText));
      }
      _bolts.add(
        _SpellBolt(
          start: heroOrigin,
          end: bossTarget,
          color: charged ? GamePalette.gold : GamePalette.cyan,
          secondaryColor: GamePalette.gold,
          arcHeight: -80 * _actorScale,
          onArrive: () {
            boss.takeHit();
            triggerScreenShake(0.45);
            audioService.playSfx(SoundEffect.bossHit, volume: 0.95);
            particles.burst(
              bossTarget,
              color: GamePalette.gold,
              secondaryColor: GamePalette.cyan,
              count: charged ? 52 : 30,
              speed: 460,
            );
            world.add(
              FloatingLabel(
                position: Vector2(
                  boss.position.x,
                  boss.position.y - 260 * _actorScale,
                ),
                text: sessionBloc.isPractice
                    ? challenge.correctAnswer
                    : _l10n.floatCrit(1200 * sessionBloc.state.multiplier),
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
          arcHeight: -50 * _actorScale,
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
                position: Vector2(
                  hero.position.x,
                  hero.position.y - 210 * _actorScale,
                ),
                text: sessionBloc.isPractice
                    ? _l10n.guideAgain
                    : timedOut
                    ? _l10n.floatTimeUp
                    : _l10n.floatHeartLost,
                color: GamePalette.coral,
                fontSize: 32,
              ),
            );
          },
        ),
      );
    }

    sessionBloc.add(AnswerSubmitted(
      isCorrect: isCorrect,
      userAnswer: answer,
      challengeIndex: _loadedIndex,
      bonusPoints: focusBonus,
    ));
  }

  /// Hint removes up to two incorrect answer runes from the board.
  void useHint() {
    if (!_active || memory.hidden.isNotEmpty) {
      return;
    }
    final challenge = sessionBloc.state.currentChallenge;
    if (challenge == null) return;
    var removed = 0;
    for (final b in _buttons) {
      if (b.enabled && b.label != challenge.correctAnswer && removed < 2) {
        b.enabled = false;
        memory.hidden.add(_buttons.indexOf(b));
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
      if (!sessionBloc.isPractice) {
        unawaited(speechService.speak(challenge.spokenText));
      }
    }
  }
}

/// An optional timing challenge. The ring contracts onto the star. Children
/// can try again on the next pulse. Adults have one attempt per question.
class _FocusStar extends PositionComponent with TapCallbacks {
  _FocusStar(this.arena)
      : super(
          anchor: Anchor.center,
          priority: 52,
          position: Vector2(arena.size.x / 2,
              (arena.layout.hudBottomY + 25 + arena.arenaFloorY) / 2),
          size: Vector2.all(math.min(132.0, math.max(1.0,
              arena.arenaFloorY - arena.layout.hudBottomY - 26))),
        );

  final BossBattleGame arena;
  final _brush = Paint();
  final _symbol = Path()..addPolygon([
    for (var n = 0; n < 10; n++)
      Offset.fromDirection((n / 5 - 0.5) * math.pi, n.isEven ? 24 : 12),
  ], true);
  final _points = GamePalette.text(26);

  @override
  void onTapDown(TapDownEvent event) => arena.focusStar();

  @override
  void render(Canvas canvas) {
    if (!arena._active || arena.memory.hidden.isNotEmpty) return;
    final ready = arena.inWindow;
    final charged = arena.memory.charged;
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    canvas.scale(size.x / 120);
    canvas.drawCircle(Offset.zero, 38, _brush
      ..color = const Color(0xDD24193C)
      ..style = PaintingStyle.fill);
    if (charged == true) {
      _points.render(canvas, '+50', Vector2.zero(), anchor: Anchor.center);
    } else {
      canvas.drawPath(_symbol, _brush
        ..color = charged == false ? Colors.white30
            : ready ? GamePalette.gold : GamePalette.softBlue);
    }
    if (charged == null) {
      canvas.drawCircle(Offset.zero, 55 - 20 * arena.pulse, _brush
        ..style = PaintingStyle.stroke
        ..strokeWidth = ready ? 6 : 3
        ..color = ready ? GamePalette.gold : Colors.white54);
    }
    canvas.restore();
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
