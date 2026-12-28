import 'package:lexicon_realms/app/theme/app_theme.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:material_ui/material_ui.dart';

class SegmentedSetting<T extends Object> extends StatelessWidget {
  const SegmentedSetting({
    super.key,
    required this.title,
    required this.icon,
    required this.segments,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final IconData icon;
  final List<ButtonSegment<T>> segments;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Material(
      color: palette.bgElevated.withValues(alpha: 0.8),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: palette.accent, size: 20),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: AppTheme.bodyFont,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: palette.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SegmentedButton<T>(
              segments: segments,
              selected: {value},
              onSelectionChanged: (selected) => onChanged(selected.first),
            ),
          ],
        ),
      ),
    );
  }
}
