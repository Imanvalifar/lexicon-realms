import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/games/shared/components/floating_label.dart';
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

import 'components/hero_runner.dart';
import 'components/word_rune.dart';

class RuneBridgeGame extends FlameGame {
  RuneBridgeGame({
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
  late final HeroRunner hero;
  late final BridgeScenery scenery;

  final List<WordRune> _bankRunes = [];
  final List<WordRune?> _placed = [];
  final List<Vector2> _slotCenters = [];
  final List<double> _slotWidths = [];

  int _loadedIndex = -1;
  bool _submitted = false;
  bool bridgeConfirmed = false;
  List<String> _tokens = const [];
  List<String> get placedWords => [for (final r in _placed.whereType<WordRune>()) r.word];
  bool get _active => !_submitted && _loadedIndex == sessionBloc.state.currentIndex &&
      sessionBloc.state.phase == SessionPhase.playing;

  bool guideFor(String word) => memory.guide && _active &&
      memory.picks.length < _tokens.length &&
      word.toLowerCase() == _tokens[memory.picks.length].toLowerCase();

  void trace(Offset from, Offset to) {
    if (!_active) return;
    for (final rune in _bankRunes) {
      if (rune.isPlaced || rune.falling) continue;
      final bounds = Rect.fromCenter(
        center: Offset(rune.position.x, rune.position.y),
        width: rune.size.x * rune.scale.x * 0.9,
        height: rune.size.y * rune.scale.y * 0.86,
      );
      if (!bounds.contains(from) && bounds.contains(to)) {
        onRuneTapped(rune);
        return;
      }
    }
  }
  double _time = 0;

  /// World Y of the bridge deck, derived from the responsive layout.
  double get bridgeY =>
      layout.hudBottomY + layout.playHeight * (layout.isPortrait ? 0.36 : 0.40);

  double get heroStartX => layout.isPortrait ? 52.0 : layout.padX * 0.65;
  double get heroEndX =>
      size.x - (layout.isPortrait ? 52.0 : layout.padX * 0.65);
  double get bridgeStartX => layout.isPortrait ? 104.0 : size.x * 0.16;
  double get bridgeEndX => layout.isPortrait ? size.x - 104.0 : size.x * 0.84;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.position = Vector2.zero();

    await world.add(
      WorldBackdrop(
        stageId: sessionBloc.state.config.stageId,
        style: BackdropStyle.sky,
        layout: layout,
        worldMode: worldMode,
        priority: -1000,
      ),
    );
    scenery = BridgeScenery(game: this)..priority = -500;
    particles = ParticlePoolComponent();
    hero = HeroRunner(profile: playerProfile, worldMode: worldMode)
      ..position = Vector2(heroStartX, bridgeY + 40);
    await world.addAll([scenery, particles, hero]);
  }

  @override
  void update(double dt) {
    if (sessionBloc.state.phase == SessionPhase.paused) return;
    super.update(dt);
    _time += dt;

    final state = sessionBloc.state;
    if (state.phase == SessionPhase.playing &&
        _loadedIndex != state.currentIndex) {
      _setupChallenge(state.currentChallenge);
    }

    // Keep hero crossing animation running through feedback/won phases!
    if (hero.isWalking &&
        (state.phase == SessionPhase.playing ||
            state.phase == SessionPhase.feedback ||
            state.phase == SessionPhase.won)) {
      hero.position.x += 760 * dt;
      if (hero.position.x >= heroEndX) {
        hero.position.x = heroEndX;
        hero.isWalking = false;
        particles.burst(
          Vector2(heroEndX, bridgeY - 36),
          color: GamePalette.gold,
          count: 40,
          speed: 380,
        );
      } else {
        particles.burst(
          hero.position - Vector2(0, 30),
          color: GamePalette.cyan,
          count: 1,
          speed: 70,
          gravity: 20,
        );
      }
    } else if (state.phase == SessionPhase.playing &&
        !bridgeConfirmed &&
        hero.position.x != heroStartX) {
      hero.position = Vector2(heroStartX, bridgeY + 40);
    }
  }

  void _setupChallenge(Challenge? challenge) {
    _clearRunes();
    _loadedIndex = sessionBloc.state.currentIndex;
    memory.begin(_loadedIndex);
    _submitted = false;
    bridgeConfirmed = false;
    hero.isWalking = false;
    hero.position = Vector2(heroStartX, bridgeY + 40);
    if (challenge == null) return;

    final tokens = _tokens = challenge.correctAnswer.split(' ');
    final count = tokens.length;
    if (count == 0) return;

    final fontSize = layout.isPortrait ? 29.0 : 26.0;
    final baseWidths = [
      for (final t in tokens) WordRune.measureTileWidth(t, fontSize),
    ];
    const gap = 10.0;
    var totalWidth =
        baseWidths.fold<double>(0, (a, b) => a + b) + gap * (count - 1);

    final bridgeStart = bridgeStartX;
    final bridgeEnd = bridgeEndX;
    final maxBridgeWidth = bridgeEnd - bridgeStart;
    final bridgeScale = totalWidth > maxBridgeWidth
        ? maxBridgeWidth / totalWidth
        : 1.0;
    totalWidth *= bridgeScale;

    var cursor = bridgeStart + (maxBridgeWidth - totalWidth) / 2;
    for (var i = 0; i < count; i++) {
      _placed.add(null);
      final w = baseWidths[i] * bridgeScale;
      _slotWidths.add(w);
      _slotCenters.add(Vector2(cursor + w / 2, bridgeY));
      cursor += w + gap * bridgeScale;
    }

    final optionWords = [...challenge.options];
    final temp = <WordRune>[];
    for (var i = 0; i < optionWords.length; i++) {
      temp.add(
        WordRune(
          position: Vector2.zero(),
          word: optionWords[i],
          fontSize: fontSize,
        )..bankOrder = i,
      );
    }
    _layoutBank(temp, fontSize);

    for (final w in temp) {
      w.position.setFrom(w.bankHome);
      w.targetPosition.setFrom(w.bankHome);
      w.scale.setAll(w.bankScale);
      _bankRunes.add(w);
      final slot = memory.picks.indexOf(w.bankOrder);
      if (slot >= 0) {
        w.isPlaced = true;
        _placed[slot] = w;
        w.position.setFrom(_slotCenters[slot]);
        w.targetPosition.setFrom(w.position);
        w.scale.setAll(math.min(1.0, _slotWidths[slot] /
            WordRune.measureTileWidth(w.word, w.fontSize)));
      }
      unawaited(Future<void>.value(world.add(w)));
    }
  }

  void _layoutBank(List<WordRune> runes, double fontSize) {
    final n = runes.length;
    final rowCount = (n / (layout.isPortrait ? 3 : 6)).ceil().clamp(1, 4);
    final rows = <List<WordRune>>[
      for (var r = 0; r < rowCount; r++)
        runes.sublist(n * r ~/ rowCount, n * (r + 1) ~/ rowCount),
    ];
    final bankTop = bridgeY + 68;
    final rowHeight = math.max(1.0, size.y - layout.bottomInset - 10 - bankTop) / rowCount;
    const gap = 12.0;
    for (var r = 0; r < rows.length; r++) {
      final row = rows[r];
      final naturalWidths = [
        for (final w in row) WordRune.measureTileWidth(w.word, fontSize),
      ];
      final naturalTotal =
          naturalWidths.fold<double>(0, (a, b) => a + b) +
          gap * (row.length - 1);
      final maxBankWidth = layout.contentWidth;
      final s = math.min(math.min(rowHeight / 78, layout.isPortrait ? 1.36 : 1.20),
          maxBankWidth / math.max(1.0, naturalTotal));
      final scaledTotal = naturalTotal * s;
      var cursorX = (size.x - scaledTotal) / 2;
      final rowY = bankTop + rowHeight * (r + 0.5);
      for (var i = 0; i < row.length; i++) {
        final effW = naturalWidths[i] * s;
        row[i].bankHome = Vector2(cursorX + effW / 2, rowY);
        row[i].bankScale = s;
        cursorX += effW + gap * s;
      }
    }
  }

  void _clearRunes() {
    for (final r in _bankRunes) {
      if (r.isMounted) r.removeFromParent();
    }
    _bankRunes.clear();
    _placed.clear();
    _slotCenters.clear();
    _slotWidths.clear();
  }

  void onRuneTapped(WordRune rune) {
    if (!_active ||
        bridgeConfirmed ||
        rune.falling) {
      return;
    }


    if (!rune.isPlaced) {
      final emptyIndex = _placed.indexOf(null);
      if (emptyIndex < 0) return;
      if (!memory.accept(children: worldMode.isChildren,
          matches: rune.word.toLowerCase() == _tokens[emptyIndex].toLowerCase())) {
        audioService.playSfx(SoundEffect.tap);
        return;
      }
      rune.isPlaced = true;
      _placed[emptyIndex] = rune;
      final naturalW = WordRune.measureTileWidth(rune.word, rune.fontSize);
      final slotScale = (_slotWidths[emptyIndex] / naturalW).clamp(0.05, 1.0);
      rune.scale.setAll(slotScale);
      rune.targetPosition.setFrom(_slotCenters[emptyIndex]);
      particles.burst(
        _slotCenters[emptyIndex],
        color: GamePalette.cyan,
        count: 8,
        speed: 140,
      );
    } else {
      memory.clean = false;
      memory.guide = false;
      final idx = _placed.indexOf(rune);
      if (idx >= 0) _placed[idx] = null;
      rune.isPlaced = false;
      rune.scale.setAll(rune.bankScale);
      rune.targetPosition.setFrom(rune.bankHome);
    }

    audioService.playSfx(SoundEffect.bridge, volume: 0.65);
    _compactPlaced();

    if (!_placed.contains(null) && _placed.length == challengeWordCount) {
      _evaluateBridge();
    }
  }

  int get challengeWordCount =>
      sessionBloc.state.currentChallenge?.correctAnswer.split(' ').length ?? 0;

  void _compactPlaced() {
    final nonNull = _placed.whereType<WordRune>().toList();
    memory.picks
      ..clear()
      ..addAll(nonNull.map((r) => r.bankOrder));
    _placed
      ..clear()
      ..addAll(nonNull)
      ..addAll(List.filled(_slotCenters.length - nonNull.length, null));
    for (var i = 0; i < nonNull.length; i++) {
      nonNull[i].targetPosition.setFrom(_slotCenters[i]);
      final naturalW = WordRune.measureTileWidth(
        nonNull[i].word,
        nonNull[i].fontSize,
      );
      final slotScale = (_slotWidths[i] / naturalW).clamp(0.05, 1.0);
      nonNull[i].scale.setAll(slotScale);
    }
  }

  void _evaluateBridge() {
    final challenge = sessionBloc.state.currentChallenge;
    if (challenge == null) return;
    _submitted = true;
    final built = _placed.map((r) => r!.word).join(' ');
    final isCorrect =
        built.toLowerCase() == challenge.correctAnswer.toLowerCase();

    if (isCorrect) {
      bridgeConfirmed = true;
      hero.isWalking = true;
      audioService.playSfx(SoundEffect.correct, volume: 0.95);
      unawaited(speechService.speak(challenge.correctAnswer));
      for (final c in _slotCenters) {
        particles.burst(
          c,
          color: GamePalette.emerald,
          secondaryColor: GamePalette.cyan,
          count: 14,
          speed: 240,
        );
      }
      world.add(
        FloatingLabel(
          position: Vector2(size.x / 2, bridgeY - 80),
          text: _l10n.floatPerfectBridge(sessionBloc.state.multiplier * 100 + (memory.clean ? 35 : 0)),
          color: GamePalette.gold,
          fontSize: 34,
        ),
      );
      sessionBloc.add(AnswerSubmitted(
        isCorrect: true,
        challengeIndex: _loadedIndex,
        userAnswer: built,
        bonusPoints: memory.clean ? 35 : 0,
      ));
    } else {
      audioService.playSfx(SoundEffect.wrong, volume: 0.85);
      for (final r in _placed.whereType<WordRune>()) {
        r.startFalling();
      }
      particles.burst(
        Vector2(size.x / 2, bridgeY),
        color: GamePalette.coral,
        count: 36,
        speed: 360,
      );
      world.add(
        FloatingLabel(
          position: Vector2(size.x / 2, bridgeY - 90),
          text: _l10n.floatBridgeCollapsed,
          color: GamePalette.coral,
          fontSize: 32,
        ),
      );
      sessionBloc.add(AnswerSubmitted(
        isCorrect: false,
        challengeIndex: _loadedIndex,
        userAnswer: built,
      ));
    }
  }

  void clearAllPlaced() {
    if (!_active || bridgeConfirmed) {
      return;
    }
    for (final r in _placed.whereType<WordRune>()) {
      r.isPlaced = false;
      r.scale.setAll(r.bankScale);
      r.targetPosition.setFrom(r.bankHome);
    }
    for (var i = 0; i < _placed.length; i++) {
      _placed[i] = null;
    }
    memory.picks.clear();
    memory.clean = false;
    memory.guide = false;
    audioService.playSfx(SoundEffect.tap);
  }

  void useHint() {
    if (!_active || bridgeConfirmed) {
      return;
    }
    final target =
        sessionBloc.state.currentChallenge?.correctAnswer.split(' ') ?? [];
    for (var i = 0; i < target.length; i++) {
      final placedWord = i < _placed.length ? _placed[i]?.word : null;
      if (placedWord?.toLowerCase() != target[i].toLowerCase()) {
        if (placedWord != null) {
          final wrong = _placed.removeAt(i)!;
          wrong.isPlaced = false;
          wrong.scale.setAll(wrong.bankScale);
          wrong.targetPosition.setFrom(wrong.bankHome);
          _placed.add(null);
          _compactPlaced();
          return useHint();
        }
        for (final r in _bankRunes) {
          if (!r.isPlaced &&
              !r.falling &&
              r.word.toLowerCase() == target[i].toLowerCase()) {
            memory.clean = false;
            sessionBloc.add(const HintUsed());
            onRuneTapped(r);
            return;
          }
        }
      }
    }
  }
}

/// Renders cliffs, portal, nebula river, bridge ropes and slot outlines in
/// world coordinates below runes and hero components.
class BridgeScenery extends Component {
  BridgeScenery({required this.game});

  final RuneBridgeGame game;

  @override
  void render(Canvas canvas) {
    final w = game.size.x;
    final h = game.size.y;
    final deckY = game.bridgeY + 34;
    final leftEdge = game.bridgeStartX - 10;
    final rightEdge = game.bridgeEndX + 10;

    // Nebula river at bottom
    final riverTop = h - 54;
    final riverPaint = Paint()
      ..color = Color.lerp(
        const Color(0xFF4C1D95),
        const Color(0xFF7C3AED),
        (math.sin(game._time * 1.5) + 1) / 2,
      )!.withValues(alpha: 0.36);
    canvas.drawRect(Rect.fromLTWH(0, riverTop, w, 54), riverPaint);
    for (var i = 0; i < 14; i++) {
      final fx = ((i * 89 + game._time * 60) % w);
      final fy = riverTop + 18 + math.sin(game._time * 2 + i) * 10;
      canvas.drawCircle(
        Offset(fx, fy),
        3,
        Paint()..color = const Color(0xFFC4B5FD).withValues(alpha: 0.55),
      );
    }

    // Left & right cliffs aligned directly to deckY (zero aspect distortion)
    final cliffPaint = Paint()..color = const Color(0xFF1E1B4B);
    canvas.drawPath(
      Path()
        ..moveTo(0, deckY)
        ..lineTo(leftEdge, deckY)
        ..lineTo(leftEdge - 16, deckY + 90)
        ..lineTo(leftEdge - 50, h)
        ..lineTo(0, h)
        ..close(),
      cliffPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(rightEdge, deckY)
        ..lineTo(w, deckY)
        ..lineTo(w, h)
        ..lineTo(rightEdge + 50, h)
        ..lineTo(rightEdge + 16, deckY + 90)
        ..close(),
      cliffPaint,
    );

    // Emerald turf caps
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, deckY - 6, leftEdge + 2, 14),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFF10B981),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(rightEdge - 2, deckY - 6, w - rightEdge + 2, 14),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFF10B981),
    );

    // Circular glowing portal on right cliff (true aspect ratio)
    final portalCenter = Offset(game.heroEndX, deckY - 68);
    canvas.drawCircle(
      portalCenter,
      58,
      Paint()..color = const Color(0xFF22D3EE).withValues(alpha: 0.14),
    );
    canvas.drawCircle(
      portalCenter,
      40 + math.sin(game._time * 3) * 3,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.92),
            const Color(0xFF22D3EE).withValues(alpha: 0.85),
            const Color(0xFF4F46E5).withValues(alpha: 0.4),
            Colors.transparent,
          ],
          stops: const [0, 0.45, 0.8, 1],
        ).createShader(Rect.fromCircle(center: portalCenter, radius: 46)),
    );

    _renderBridgeOverlay(canvas);
  }

  void _renderBridgeOverlay(Canvas canvas) {
    final bridgeY = game.bridgeY;
    if (game._slotCenters.isNotEmpty) {
      final first = game._slotCenters.first;
      final last = game._slotCenters.last;
      final ropePaint = Paint()
        ..color = const Color(0xFF94A3B8)
            .withValues(alpha: game.bridgeConfirmed ? 0.8 : 0.35)
        ..strokeWidth = 3;
      canvas.drawLine(
        Offset(first.x - 36, bridgeY + 38),
        Offset(last.x + 36, bridgeY + 38),
        ropePaint,
      );
    }

    for (var i = 0; i < game._slotCenters.length; i++) {
      final c = game._slotCenters[i];
      final slotW = game._slotWidths[i];
      if (!game.bridgeConfirmed) {
        final r = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(c.x, bridgeY),
            width: slotW - 2,
            height: WordRune.tileHeight,
          ),
          const Radius.circular(14),
        );
        canvas.drawRRect(
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = const Color(0xFF38BDF8).withValues(alpha: 0.32),
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(c.x, bridgeY + 32),
              width: slotW - 4,
              height: 6,
            ),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFF34D399).withValues(alpha: 0.65),
        );
      }
    }
  }
}
