import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/onboarding_ui.dart';
import 'package:material_ui/material_ui.dart';

class PlacementOptionTile extends StatelessWidget {
  const PlacementOptionTile({
    super.key,
    required this.label,
    required this.index,
    required this.onTap,
  });
  final String label;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    const letters = ['A', 'B', 'C', 'D'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: palette.bgSurface,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(
                  letters[index % letters.length],
                  style: context.type.titleLarge?.copyWith(
                    color: context.emphasis,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    label,
                    textDirection: TextDirection.ltr,
                    style: context.type.bodyLarge,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
