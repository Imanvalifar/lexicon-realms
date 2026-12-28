import 'package:lexicon_realms/app/theme/mode_visuals.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'map_scenery.dart';
import 'map_stage_state.dart';
import 'map_theme.dart';

/// The hero is a single separate overlay. Only its destination gets an
/// empty plinth, including when revisiting a fully completed island.
class StageMarker extends StatelessWidget {
  const StageMarker({
    super.key,
    required this.stage,
    required this.state,
    required this.theme,
    this.occupied = false,
    this.onTap,
  });

  final Stage stage;
  final MapStageState state;
  final TreasureMapTheme theme;
  final bool occupied;
  final VoidCallback? onTap;

  static const double width = 148;
  static const double maxHeight = 116;
  static const double groundOffset = 44;

  @override
  Widget build(BuildContext context) {
    final children = context.worldPalette.mode.isChildren;
    final l10n = context.l10n;
    final title = l10n.stageTitle(stage.id, fallback: stage.title);
    final game = l10n.modeLabel(stage.mode);
    final status = !state.unlocked
        ? l10n.mapStatusLocked
        : state.completed ? l10n.realmStars(state.stars, 3) : '';
    final focus = state.isNext;
    final base = occupied || (state.unlocked && !state.completed);
    final sprite = MapAssets.marker(
      children: children, occupied: base, completed: state.completed,
    );
    return Semantics(
      button: true,
      enabled: state.unlocked,
      onTap: onTap,
      excludeSemantics: true,
      label: '${state.index} · $title · $game $status',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width,
          height: state.completed ? maxHeight : 98,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              if (focus)
                const Positioned(
                  top: -50,
                  width: 140,
                  height: 140,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [Color(0xFFFFFCE1), Color(0xBCFFE376), Color(0x00FFBD35)],
                        stops: [0, 0.46, 1],
                      ),
                    ),
                  ),
                ),
              Positioned(
                top: 41,
                width: base ? 88 : 66,
                height: 22,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.elliptical(44, 11)),
                    color: Color(0x663B1A13),
                    boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 5)],
                  ),
                ),
              ),
              Positioned(
                top: base ? 27 : -6,
                width: base ? 82 : 63,
                height: base ? 42 : 64,
                child: Image.asset(sprite, fit: BoxFit.fill),
              ),
              Positioned(
                top: base ? 7 : 12,
                left: 10,
                child: _NumberBadge(
                  index: state.index,
                  background: focus ? theme.accentDark : const Color(0xFF223653),
                ),
              ),
              Positioned(
                top: 64,
                left: 2,
                right: 2,
                height: 30,
                child: _GameLabel(
                  stage: stage,
                  name: game,
                  focus: focus,
                  children: children,
                  locked: !state.unlocked,
                ),
              ),
              if (state.completed)
                Positioned(top: 92, child: _Stars(count: state.stars)),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge({required this.index, required this.background});
  final int index;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      padding: const EdgeInsets.all(3),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(background, Colors.white, 0.18)!, background],
        ),
        border: Border.all(color: const Color(0xFFFFDF91), width: 1.8),
        boxShadow: const [
          BoxShadow(color: Color(0xFF613715), spreadRadius: 1),
          BoxShadow(color: Colors.black45, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$index',
          style: const TextStyle(
            fontFamily: 'Fredoka', fontWeight: FontWeight.w700,
            fontSize: 14, color: Colors.white, height: 1,
          ),
        ),
      ),
    );
  }
}

class _GameLabel extends StatelessWidget {
  const _GameLabel({
    required this.stage,
    required this.name,
    required this.focus,
    required this.children,
    required this.locked,
  });

  final Stage stage;
  final String name;
  final bool focus;
  final bool children;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(children ? 16 : 9);
    final face = focus
        ? const [Color(0xFFFFF0A8), Color(0xFFFFBB42)]
        : children
        ? const [Color(0xFF267172), Color(0xFF123D4F)]
        : const [Color(0xFF334669), Color(0xFF14213B)];
    final ink = focus ? const Color(0xFF482415) : const Color(0xFFFFF7DE);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: face,
        ),
        border: Border.all(
          color: locked ? const Color(0xFFD8B67F) : const Color(0xFFFFE498),
          width: focus ? 2 : 1.4,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0xE555321D), spreadRadius: 1, offset: Offset(0, 1)),
          BoxShadow(color: Colors.black45, blurRadius: 5, offset: Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                focus ? Icons.play_arrow_rounded : stage.mode.icon,
                color: focus ? ink : Color.lerp(stage.mode.accentColor, Colors.white, 0.5),
                size: focus ? 19 : 15,
              ),
              const SizedBox(width: 4),
              Text(
                name,
                maxLines: 1,
                style: TextStyle(
                  color: ink, fontFamily: 'Fredoka', fontWeight: FontWeight.w700,
                  fontSize: focus ? 15 : 14, height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: const Color(0xFF19243D),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFFD889)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Icon(
              i < count ? Icons.star_rounded : Icons.star_outline_rounded,
              size: 17,
              color: i < count ? const Color(0xFFFFCB46) : Colors.white54,
            ),
        ],
      ),
    );
  }
}
