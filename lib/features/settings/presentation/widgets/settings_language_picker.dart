import 'package:lexicon_realms/app/theme/app_theme.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class SettingsLanguagePicker extends StatelessWidget {
  const SettingsLanguagePicker({super.key, required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.worldPalette;
    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.language_rounded, color: palette.accent, size: 22),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            l10n.language,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTheme.bodyFont,
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: palette.textPrimary,
            ),
          ),
        ),
      ],
    );

    return Material(
      color: palette.bgElevated.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Stack the picker under the label when the drawer is narrow so
            // neither the label nor the segmented buttons overflow.
            final stacked = constraints.maxWidth < 360;
            final picker = SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'en',
                  label: Text(
                    l10n.languageEnglish,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ButtonSegment(
                  value: 'fa',
                  label: Text(
                    l10n.languagePersian,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              selected: {value},
              onSelectionChanged: (s) => onChanged(s.first),
              showSelectedIcon: false,
              expandedInsets: stacked ? EdgeInsets.zero : null,
              style: const ButtonStyle(
                visualDensity: VisualDensity.compact,
                side: WidgetStatePropertyAll(BorderSide.none),
              ),
            );

            if (stacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [label, const SizedBox(height: 10), picker],
              );
            }

            return Row(
              children: [
                Expanded(child: label),
                const SizedBox(width: 10),
                picker,
              ],
            );
          },
        ),
      ),
    );
  }
}
