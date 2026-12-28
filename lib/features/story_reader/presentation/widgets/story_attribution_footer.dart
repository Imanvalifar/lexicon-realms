import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/story_models.dart';

class StoryAttributionFooter extends StatelessWidget {
  const StoryAttributionFooter({super.key, required this.summary});
  final StorySummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.bgSurface.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l10n.storyLicenseLabel}: ${summary.license.code}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.accent,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            SelectableText(
              '${summary.attributionSummary}\n'
              '${summary.license.url}\n'
              '${summary.sourceUrl}',
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textMuted,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
