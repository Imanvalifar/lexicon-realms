import 'package:flutter/services.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class OnboardingNameEditor extends StatelessWidget {
  const OnboardingNameEditor({
    super.key,
    required this.controller,
    required this.name,
    required this.showError,
    required this.onChanged,
    required this.onIdea,
    required this.compact,
  });

  final TextEditingController controller;
  final String name;
  final bool showError;
  final ValueChanged<String> onChanged;
  final VoidCallback onIdea;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.badge_rounded,
              size: compact ? 13 : 18,
              color: palette.accent,
            ),
            SizedBox(width: compact ? 4 : 7),
            Expanded(
              child: Text(
                l10n.onboardingNameLabel,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: compact ? 12 : 17,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ),
            Text(
              '${name.length}/20',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: compact ? 9 : 11.5,
                fontWeight: FontWeight.w800,
                color: palette.textMuted,
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 4 : 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('onboarding-name-field'),
                controller: controller,
                onChanged: onChanged,
                maxLength: 20,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [LengthLimitingTextInputFormatter(20)],
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: compact ? 13 : 16,
                  fontWeight: FontWeight.w800,
                  color: palette.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: l10n.onboardingNameHint,
                  hintStyle: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: compact ? 10.5 : 14.5,
                    fontWeight: FontWeight.w600,
                    color: palette.textMuted,
                  ),
                  counterText: '',
                  filled: true,
                  fillColor: palette.bgElevated.withValues(
                    alpha: palette.isDark ? 0.72 : 0.86,
                  ),
                  prefixIcon: compact
                      ? null
                      : Icon(
                          Icons.edit_rounded,
                          size: 19,
                          color: palette.textMuted,
                        ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: compact ? 8 : 14,
                    vertical: compact ? 11 : 16,
                  ),
                  errorText: showError ? l10n.onboardingNameError : null,
                  errorStyle: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: palette.danger,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                    borderSide: BorderSide(
                      color: showError
                          ? palette.danger.withValues(alpha: 0.7)
                          : palette.borderSubtle,
                      width: 1.4,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                    borderSide: BorderSide(color: palette.primary, width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                    borderSide: BorderSide(color: palette.danger, width: 1.5),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                    borderSide: BorderSide(color: palette.danger, width: 2),
                  ),
                ),
              ),
            ),
            SizedBox(width: compact ? 5 : 9),
            Tooltip(
              message: l10n.onboardingNameIdea,
              child: Material(
                color: palette.accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(compact ? 12 : 17),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const ValueKey('onboarding-name-idea'),
                  onTap: onIdea,
                  child: Container(
                    height: compact ? 40 : 54,
                    width: compact ? 38 : null,
                    padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(compact ? 12 : 17),
                      border: Border.all(
                        color: palette.accent.withValues(alpha: 0.34),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.casino_rounded,
                          size: compact ? 17 : 19,
                          color: palette.accent,
                        ),
                        if (!compact) ...[
                          const SizedBox(width: 6),
                          Text(
                            l10n.onboardingNameIdea,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w900,
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
