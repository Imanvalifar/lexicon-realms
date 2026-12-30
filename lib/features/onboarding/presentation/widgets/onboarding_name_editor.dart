import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_ui.dart';

class OnboardingNameEditor extends StatelessWidget {
  const OnboardingNameEditor({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onIdea,
    this.onSubmit,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onIdea;
  final VoidCallback? onSubmit;

  static bool valid(String text) =>
      text.trim().characters.length >= 2 && text.characters.length <= 20;

  @override
  Widget build(BuildContext context) {
    final p = context.worldPalette;
    final l = context.l10n;
    final invalid = controller.text.isNotEmpty && !valid(controller.text);
    return TextField(
      key: const ValueKey('onboarding-name-field'),
      controller: controller,
      onChanged: onChanged,
      maxLength: 20,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => onSubmit?.call(),
      textCapitalization: TextCapitalization.words,
      style: context.type.titleMedium,
      decoration: InputDecoration(
        labelText: l.onboardingNameLabel,
        hintText: l.onboardingNameHint,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        fillColor: p.bgSurface,
        filled: true,
        errorText: invalid ? l.onboardingNameError : null,
        errorMaxLines: 3,
        counterText: '',
        suffixIcon: IconButton(
          key: const ValueKey('onboarding-name-idea'),
          tooltip: l.onboardingNameIdea,
          onPressed: onIdea,
          icon: Icon(Icons.casino_rounded, color: context.emphasis),
        ),
      ),
    );
  }
}
