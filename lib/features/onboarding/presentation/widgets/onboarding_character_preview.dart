import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/armory_labels.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/painters/foot_contact.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_ui.dart';

class OnboardingCharacterPreview extends StatelessWidget {
  const OnboardingCharacterPreview({
    super.key,
    required this.spec,
    required this.compact,
  });
  final CompanionSpec spec;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final size = compact ? 152.0 : 296.0;
    return Column(
      children: [
        JourneyScene(
          location: 'wildpaw_isle',
          height: size,
          child: Center(
            child: CompanionFigure(
              key: ValueKey(spec.id),
              companionId: spec.id,
              level: HeroVisualCatalog.starterLevel,
              size: size,
              contact: const FootContact(.1),
              animate: false,
              showPedestal: false,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(
            '${l.heroLabel(spec)} · ${l.heroRole(spec)}',
            textAlign: TextAlign.center,
            style: context.type.titleMedium,
          ),
        ),
      ],
    );
  }
}
