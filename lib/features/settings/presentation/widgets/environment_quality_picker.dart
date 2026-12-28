import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/environment/environment_quality.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class EnvironmentQualityPicker extends StatelessWidget {
  const EnvironmentQualityPicker({super.key, required this.value, required this.onChanged});
  final EnvironmentQuality value;
  final ValueChanged<EnvironmentQuality> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final labels = context.l10n;
    String label(EnvironmentQuality quality) => switch (quality) {
      EnvironmentQuality.automatic => labels.qualityAutomatic,
      EnvironmentQuality.low => labels.qualityLow,
      EnvironmentQuality.medium => labels.qualityMedium,
      EnvironmentQuality.high => labels.qualityHigh,
      EnvironmentQuality.ultra => labels.qualityUltra,
    };
    return DropdownButtonFormField<EnvironmentQuality>(
      key: ValueKey(value),
      initialValue: value,
      dropdownColor: palette.bgElevated,
      isExpanded: true,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: palette.textPrimary,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: palette.bgElevated,
        labelText: labels.environmentQuality,
        labelStyle: TextStyle(color: palette.textSecondary),
        prefixIcon: Icon(Icons.landscape_rounded, color: palette.accent),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
      ),
      items: [
        for (final item in EnvironmentQuality.values)
          DropdownMenuItem(value: item, child: Text(label(item))),
      ],
      onChanged: (item) { if (item != null) onChanged(item); },
    );
  }
}
