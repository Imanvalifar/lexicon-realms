import 'dart:async';

import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/app/theme/mode_visuals.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Self-contained 3-2-1 countdown widget that notifies the session bloc when done.
class CountdownOverlay extends StatefulWidget {
  const CountdownOverlay({
    super.key,
    required this.mode,
    required this.onCompleted,
  });

  final GameMode mode;

  final VoidCallback onCompleted;

  @override
  State<CountdownOverlay> createState() => _CountdownOverlayState();
}

class _CountdownOverlayState extends State<CountdownOverlay> {
  int _count = 3;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 750), (t) {
      if (!mounted) return;
      if (_count <= 1) {
        t.cancel();
        widget.onCompleted();
      } else {
        setState(() => _count--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = widget.mode;
    final kids = context.worldPalette.mode.isChildren;
    final still = MediaQuery.disableAnimationsOf(context);
    return ColoredBox(
      color: const Color(0xB5111028),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              width: 340,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kids ? const Color(0xFF245772) : const Color(0xFF1E1C39),
                borderRadius: BorderRadius.circular(kids ? 42 : 26),
                border: Border.all(color: mode.accentColor, width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.modeLabel(mode),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 26,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.modeInstruction(mode),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 17,
                      color: Color(0xFFE0EEFF),
                      height: 1.28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(mode.icon, size: 28, color: AppColors.gold),
                      const SizedBox(width: 8),
                      Text(
                        context.l10n.getReady,
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 19,
                          color: AppColors.gold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      AnimatedSwitcher(
                        duration: still
                            ? Duration.zero
                            : const Duration(milliseconds: 175),
                        transitionBuilder: (child, anim) =>
                            ScaleTransition(scale: anim, child: child),
                        child: Text(
                          '$_count',
                          key: ValueKey(_count),
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 34,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
