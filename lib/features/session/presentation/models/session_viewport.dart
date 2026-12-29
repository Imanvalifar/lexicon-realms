import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/games/shared/game_layout.dart';
import 'package:material_ui/material_ui.dart';

class SessionViewport {
  const SessionViewport._({
    required this.playfield,
    required this.topClearance,
    required this.compact,
    required this.shortLandscape,
    required this.cardMaxWidth,
  });

  factory SessionViewport.fromSize(
    Size size,
    EdgeInsets safePadding,
    GameMode mode,
  ) {
    final portrait = size.height > size.width;
    final compact = size.shortestSide < _compactBreakpoint;
    final shortLandscape = !portrait && size.height < _shortLandscapeHeight;
    final bossBattle = mode == GameMode.bossBattle;
    final topBarHeight = shortLandscape ? 48.0 : (compact ? 66.0 : 74.0);
    final bossBarHeight = bossBattle
        ? (shortLandscape ? 36.0 : (compact ? 48.0 : 56.0))
        : 0.0;
    final promptHeight = shortLandscape
        ? _shortCardHeight
        : (compact && !portrait ? _compactCardHeight : _standardCardHeight);
    final instructionHeight = portrait && !bossBattle
        ? _portraitInstructionHeight
        : 0.0;
    final topClearance =
        safePadding.top +
        topBarHeight +
        bossBarHeight +
        promptHeight +
        _promptPadding +
        instructionHeight;
    final playfield = GameLayout.fromViewport(
      size,
      hudTopDp: topClearance,
      bottomSafeDp:
          safePadding.bottom + (portrait || shortLandscape ? 0 : _bottomStrip),
      horizontalSafeDp: safePadding.left > safePadding.right
          ? safePadding.left
          : safePadding.right,
    );
    return SessionViewport._(
      playfield: playfield,
      topClearance: topClearance,
      compact: compact,
      shortLandscape: shortLandscape,
      cardMaxWidth: playfield.isPortrait
          ? double.infinity
          : (bossBattle ? _bossCardMaxWidth : _standardCardMaxWidth),
    );
  }

  static const _compactBreakpoint = 600.0;
  static const _shortLandscapeHeight = 500.0;
  static const _compactTopBarWidth = 820.0;
  static const _shortCardHeight = 78.0;
  static const _compactCardHeight = 104.0;
  static const _standardCardHeight = 132.0;
  static const _promptPadding = 12.0;
  static const _portraitInstructionHeight = 32.0;
  static const _bottomStrip = 30.0;
  static const _bossCardMaxWidth = 660.0;
  static const _standardCardMaxWidth = 900.0;
  static const _sizeTolerance = 0.5;
  static const _insetTolerance = 1.0;

  final GameLayout playfield;
  final double topClearance;
  final bool compact;
  final bool shortLandscape;
  final double cardMaxWidth;

  bool get compactTopBar =>
      compact || playfield.viewport.width < _compactTopBarWidth;

  double cardHeight({required bool feedback}) {
    if (shortLandscape) return _shortCardHeight;
    if (playfield.isPortrait) return feedback ? 168.0 : _standardCardHeight;
    if (compact) return feedback ? 118.0 : _compactCardHeight;
    return feedback ? 142.0 : _standardCardHeight;
  }

  bool needsNewPlayfield(GameLayout? current) =>
      current == null ||
      (current.width - playfield.width).abs() > _sizeTolerance ||
      (current.height - playfield.height).abs() > _sizeTolerance ||
      (current.hudBottomY - playfield.hudBottomY).abs() > _insetTolerance ||
      (current.bottomInset - playfield.bottomInset).abs() > _insetTolerance ||
      (current.padX - playfield.padX).abs() > _insetTolerance;
}
