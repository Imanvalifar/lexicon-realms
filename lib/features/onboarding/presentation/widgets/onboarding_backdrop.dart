import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:material_ui/material_ui.dart';

class OnboardingBackdrop extends StatelessWidget {
  const OnboardingBackdrop({super.key});
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: context.worldPalette.backgroundGradient,
    ),
  );
}
