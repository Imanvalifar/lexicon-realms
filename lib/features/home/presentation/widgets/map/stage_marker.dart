import 'package:lexicon_realms/app/theme/mode_visuals.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'map_stage_state.dart';
import 'map_theme.dart';

/// Compact game-map lesson marker standing on a stone platform. Completed
/// lessons earn an animated golden star seal; every lesson carries a small
/// wooden signboard naming its exact mini-game. The player hero is drawn once
/// by the map canvas so it can run along the road between platforms.
class StageMarker extends StatelessWidget {
  const StageMarker({
    super.key,
    required this.stage,
    required this.state,
    required this.theme,
    this.onTap,
  });

  final Stage stage;
  final MapStageState state;
  final TreasureMapTheme theme;
  final VoidCallback? onTap;

  static const double width = 144;

  /// Distance from the marker's top edge to the platform ground point.
  static const double groundOffset = 44;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gameName = l10n.modeLabel(stage.mode);
    final locked = !state.unlocked;

    return Semantics(
      button: !locked,
      label: '${l10n.stageTitle(stage.id, fallback: stage.title)} · $gameName',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: StageMarker.width,
          height: 100,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (!state.isNext)
                Positioned(
                  top: 2,
                  left: 0,
                  right: 0,
                  child: Center(child: _buildSeal(context)),
                )
              else
                Positioned(
                  top: -14,
                  left: 12,
                  child: _LevelChip(
                    index: state.index,
                    accent: theme.accent,
                    dark: theme.accentDark,
                  ),
                ),
              Positioned(
                top: 58,
                left: 10,
                right: 10,
                child: _WoodPlaque(
                  modeIcon: stage.mode.icon,
                  modeColor: stage.mode.accentColor,
                  gameName: gameName,
                  locked: locked,
                  highlight: state.isNext,
                ),
              ),
              Positioned(
                top: 83,
                left: 0,
                right: 0,
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var s = 1; s <= 3; s++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: Icon(
                            s <= state.stars
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 11.5,
                            color: s <= state.stars
                                ? const Color(0xFFFFC93C)
                                : Colors.white.withValues(
                                    alpha: locked ? 0.38 : 0.62,
                                  ),
                            shadows: const [
                              Shadow(color: Colors.black54, blurRadius: 3),
                            ],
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

  Widget _buildSeal(BuildContext context) {
    final locked = !state.unlocked;
    if (state.completed) {
      return _CompletedSeal(accent: theme.accent, isBoss: stage.isBossStage);
    }
    if (locked) {
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF78746B), Color(0xFF4C4943)],
          ),
          border: Border.all(color: const Color(0xFF35322D), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(Icons.lock_rounded, size: 17, color: Colors.white70),
      );
    }
    if (stage.isBossStage) {
      return Container(
        width: 44,
        height: 44,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFB83A3A), Color(0xFF7A1D1D)],
          ),
          border: Border.all(color: const Color(0xFFFFE3C2), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black38,
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: SvgAsset(context.worldPalette.mode.isChildren
            ? GameSvgAssets.star
            : GameSvgAssets.skull),
      );
    }
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF8E7), Color(0xFFEED6A8)],
        ),
        border: Border.all(color: theme.ink, width: 2),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Text(
        '${state.index}',
        style: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1,
          color: theme.ink,
        ),
      ),
    );
  }
}

/// Animated golden star seal for completed lessons: glowing breathing aura,
/// gentle star bob/tilt and two twinkling sparkles — never a plain number.
class _CompletedSeal extends StatefulWidget {
  const _CompletedSeal({required this.accent, required this.isBoss});

  final Color accent;
  final bool isBoss;

  @override
  State<_CompletedSeal> createState() => _CompletedSealState();
}

class _CompletedSealState extends State<_CompletedSeal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        final v = Curves.easeInOut.transform(_anim.value);
        final scale = 0.95 + v * 0.09;
        return SizedBox(
          width: 52,
          height: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: 0.92 + v * 0.22,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFD166)
                        .withValues(alpha: 0.18 + 0.18 * (1 - v)),
                  ),
                ),
              ),
              Transform.rotate(
                angle: (v - 0.5) * 0.12,
                child: Transform.scale(scale: scale, child: child),
              ),
              Positioned(
                top: 0,
                right: 1,
                child: Opacity(
                  opacity: 0.45 + 0.55 * v,
                  child: const Icon(
                    Icons.star_rounded,
                    size: 10,
                    color: Color(0xFFFFF3B0),
                  ),
                ),
              ),
              Positioned(
                bottom: 2,
                left: 0,
                child: Opacity(
                  opacity: 0.45 + 0.55 * (1 - v),
                  child: const Icon(
                    Icons.star_rounded,
                    size: 8,
                    color: Color(0xFFFFD166),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: Transform.rotate(
        angle: 0,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFE08A), Color(0xFFE59B1E), Color(0xFFB86B0B)],
            ),
            border: Border.all(color: const Color(0xFFFFF5D6), width: 1.8),
            boxShadow: const [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.all(3.5),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  widget.isBoss
                      ? const Color(0xFF2D8A68)
                      : const Color(0xFF2BA67A),
                  widget.isBoss
                      ? const Color(0xFF195744)
                      : const Color(0xFF167052),
                ],
              ),
            ),
            padding: const EdgeInsets.all(4),
            child: const SvgAsset(GameSvgAssets.star, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}

class _LevelChip extends StatelessWidget {
  const _LevelChip({
    required this.index,
    required this.accent,
    required this.dark,
  });

  final int index;
  final Color accent;
  final Color dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 25,
      height: 25,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [accent, dark],
        ),
        border: Border.all(color: Colors.white, width: 1.6),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4)],
      ),
      child: Text(
        '$index',
        style: const TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          height: 1,
        ),
      ),
    );
  }
}

class _WoodPlaque extends StatelessWidget {
  const _WoodPlaque({
    required this.modeIcon,
    required this.modeColor,
    required this.gameName,
    required this.locked,
    required this.highlight,
  });

  final IconData modeIcon;
  final Color modeColor;
  final String gameName;
  final bool locked;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final woodTop = locked ? const Color(0xFF5A5148) : const Color(0xFF865529);
    final woodBottom = locked
        ? const Color(0xFF3E3832)
        : const Color(0xFF5A3417);
    final border = highlight
        ? const Color(0xFFFFD166)
        : const Color(0xFF3B2310);

    return Container(
      height: 23,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [woodTop, woodBottom],
        ),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: border, width: highlight ? 1.8 : 1.3),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            modeIcon,
            size: 12,
            color: locked
                ? Colors.white60
                : Color.lerp(modeColor, Colors.white, 0.4),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              gameName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
                height: 1.1,
                color: locked ? Colors.white70 : const Color(0xFFFFF4D9),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
