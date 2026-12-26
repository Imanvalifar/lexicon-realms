import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

class XpProgressBar extends StatelessWidget {
  const XpProgressBar({
    super.key,
    required this.progress,
    this.height = 12,
    this.color = AppColors.accent,
  });

  final double progress;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0);
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(height),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: AnimatedFractionallySizedBox(
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          widthFactor: value <= 0 ? 0.001 : value,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [color, Color.lerp(color, Colors.white, 0.35)!]),
              borderRadius: BorderRadius.circular(height),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: 8)],
            ),
          ),
        ),
      ),
    );
  }
}
