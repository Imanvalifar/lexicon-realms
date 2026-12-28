import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:material_ui/material_ui.dart';

/// Direction-aware "next" icon: forward points left in Persian RTL layouts.
IconData onboardingForwardIcon(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? Icons.arrow_back_rounded
    : Icons.arrow_forward_rounded;

/// Consistent heading block used at the top of every onboarding step.
class OnboardingStepIntro extends StatelessWidget {
  const OnboardingStepIntro({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.icon = Icons.auto_awesome_rounded,
    this.center = false,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final compact = MediaQuery.sizeOf(context).width < 620;
    return Column(
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 9 : 11,
            vertical: compact ? 4 : 6,
          ),
          decoration: BoxDecoration(
            color: palette.primary.withValues(
              alpha: palette.isDark ? 0.2 : 0.12,
            ),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: palette.primary.withValues(alpha: 0.32)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: compact ? 12 : 14, color: palette.accent),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  eyebrow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: compact ? 10.5 : 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                    color: palette.isDark ? palette.accent : palette.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: compact ? 9 : 14),
        Text(
          title,
          textAlign: center ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: compact ? 25 : 36,
            fontWeight: FontWeight.w700,
            height: 1.12,
            color: palette.textPrimary,
          ),
        ),
        SizedBox(height: compact ? 6 : 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Text(
            subtitle,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: compact ? 13 : 15.5,
              fontWeight: FontWeight.w600,
              height: compact ? 1.42 : 1.5,
              color: palette.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// Frosted-looking surface without a BackdropFilter, so it stays cheap on web.
class OnboardingPanel extends StatelessWidget {
  const OnboardingPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 26,
    this.borderColor,
    this.gradient,
    this.backgroundColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? borderColor;
  final Gradient? gradient;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient != null
            ? null
            : (backgroundColor ??
                  palette.cardSurface.withValues(
                    alpha: palette.isDark ? 0.74 : 0.9,
                  )),
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? palette.borderSubtle,
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.isDark
                ? Colors.black.withValues(alpha: 0.28)
                : const Color(0xFF0F172A).withValues(alpha: 0.07),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

class OnboardingHint extends StatelessWidget {
  const OnboardingHint({
    super.key,
    required this.text,
    this.icon = Icons.info_outline_rounded,
    this.color,
    this.center = true,
    this.fontSize = 12.5,
  });

  final String text;
  final IconData icon;
  final Color? color;
  final bool center;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final tint = color ?? palette.textMuted;
    return Row(
      mainAxisAlignment: center
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: fontSize + 2, color: tint),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              height: 1.35,
              color: tint,
            ),
          ),
        ),
      ],
    );
  }
}

/// Small rounded label used for "Free", "Ready", step hints, etc.
class OnboardingTag extends StatelessWidget {
  const OnboardingTag({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.filled = false,
    this.textColor,
    this.dense = false,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final bool filled;
  final Color? textColor;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final fg = textColor ?? (filled ? Colors.white : color);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 7 : 9,
        vertical: dense ? 2.5 : 4,
      ),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: filled ? color : color.withValues(alpha: 0.34),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 10.5 : 12, color: fg),
            SizedBox(width: dense ? 3 : 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: dense ? 9.5 : 10.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.2,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared bottom action row: optional hint on the start side and the primary
/// "Continue" button on the end side (full width on phones).
class OnboardingContinueBar extends StatelessWidget {
  const OnboardingContinueBar({
    super.key,
    required this.ready,
    required this.hint,
    required this.label,
    required this.onPressed,
    this.icon,
    this.width = 300,
    this.buttonKey,
  });

  final bool ready;
  final String hint;
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double width;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 560;
        final button = JuicyButton(
          key: buttonKey,
          label: label,
          icon: icon ?? onboardingForwardIcon(context),
          width: compact ? double.infinity : width,
          height: compact ? 50 : 56,
          fontSize: compact ? 15.5 : 17,
          color: palette.primary,
          shadowColor: palette.primaryDark,
          enabled: ready && onPressed != null,
          onPressed: onPressed,
        );
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!ready) ...[
                OnboardingHint(
                  text: hint,
                  icon: Icons.lock_clock_rounded,
                  color: palette.textMuted,
                ),
                const SizedBox(height: 10),
              ],
              button,
            ],
          );
        }
        return Row(
          children: [
            Expanded(
              child: ready
                  ? const SizedBox.shrink()
                  : OnboardingHint(
                      text: hint,
                      icon: Icons.lock_clock_rounded,
                      color: palette.textMuted,
                      center: false,
                    ),
            ),
            button,
          ],
        );
      },
    );
  }
}
