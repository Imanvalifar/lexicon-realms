import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_ui.dart';

/// Step 5 — optional account. Signing in, creating an account and continuing
/// as a guest are all first-class, visible choices.
class AccountStep extends StatelessWidget {
  const AccountStep({
    super.key,
    required this.onCreateAccount,
    required this.onSignIn,
    required this.onSkip,
  });

  final VoidCallback onCreateAccount;
  final VoidCallback onSignIn;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;

    final benefits = [
      (
        Icons.cloud_done_rounded,
        palette.accent,
        l10n.onboardingAccountBenefit1Title,
        l10n.onboardingAccountBenefit1Body,
      ),
      (
        Icons.devices_rounded,
        palette.primary,
        l10n.onboardingAccountBenefit2Title,
        l10n.onboardingAccountBenefit2Body,
      ),
      (
        Icons.shield_rounded,
        palette.success,
        l10n.onboardingAccountBenefit3Title,
        l10n.onboardingAccountBenefit3Body,
      ),
    ];

    Widget buildBenefits({required bool compact}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final benefit in benefits)
            Padding(
              padding: EdgeInsets.only(bottom: compact ? 6 : 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: compact ? 26 : 38,
                    height: compact ? 26 : 38,
                    decoration: BoxDecoration(
                      color: benefit.$2.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(compact ? 9 : 13),
                      border: Border.all(
                        color: benefit.$2.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Icon(
                      benefit.$1,
                      size: compact ? 14 : 20,
                      color: benefit.$2,
                    ),
                  ),
                  SizedBox(width: compact ? 6 : 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          benefit.$3,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: compact ? 11.5 : 14,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                            color: palette.textPrimary,
                          ),
                        ),
                        SizedBox(height: compact ? 0 : 1),
                        Text(
                          benefit.$4,
                          maxLines: compact ? 2 : null,
                          overflow: compact ? TextOverflow.ellipsis : null,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: compact ? 9.5 : 12.5,
                            fontWeight: FontWeight.w600,
                            height: 1.28,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }

    Widget buildActions({required bool compact}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          JuicyButton(
            key: const ValueKey('onboarding-account-create'),
            label: l10n.onboardingAccountCreate,
            icon: Icons.person_add_alt_1_rounded,
            width: double.infinity,
            height: compact ? 46 : 56,
            fontSize: compact ? 13.5 : 19,
            color: palette.primary,
            shadowColor: palette.primaryDark,
            onPressed: onCreateAccount,
          ),
          SizedBox(height: compact ? 8 : 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const ValueKey('onboarding-account-signin'),
              onPressed: onSignIn,
              icon: Icon(
                Icons.login_rounded,
                size: compact ? 16 : 19,
                color: palette.textPrimary,
              ),
              label: Text(
                l10n.onboardingAccountSignIn,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: compact ? 12.5 : 14.5,
                  fontWeight: FontWeight.w900,
                  color: palette.textPrimary,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 8 : 14,
                  vertical: compact ? 10 : 15,
                ),
                side: BorderSide(color: palette.borderBright, width: 1.4),
                backgroundColor: palette.bgElevated.withValues(
                  alpha: palette.isDark ? 0.5 : 0.7,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(compact ? 14 : 18),
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 8 : 16),
          Row(
            children: [
              Expanded(child: Divider(color: palette.borderSubtle)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 10),
                child: Text(
                  '•',
                  style: TextStyle(
                    color: palette.textMuted,
                    fontSize: compact ? 12 : 16,
                  ),
                ),
              ),
              Expanded(child: Divider(color: palette.borderSubtle)),
            ],
          ),
          SizedBox(height: compact ? 8 : 14),
          Material(
            color: palette.accent.withValues(
              alpha: palette.isDark ? 0.12 : 0.09,
            ),
            borderRadius: BorderRadius.circular(compact ? 14 : 18),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const ValueKey('onboarding-account-skip'),
              onTap: onSkip,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 8 : 14,
                  vertical: compact ? 10 : 15,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(compact ? 14 : 18),
                  border: Border.all(
                    color: palette.accent.withValues(alpha: 0.38),
                    width: 1.4,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.explore_rounded,
                      size: compact ? 15 : 19,
                      color: palette.accent,
                    ),
                    SizedBox(width: compact ? 5 : 8),
                    Flexible(
                      child: Text(
                        l10n.onboardingAccountSkip,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: compact ? 12 : 14.5,
                          fontWeight: FontWeight.w900,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(width: compact ? 5 : 8),
                    Icon(
                      onboardingForwardIcon(context),
                      size: compact ? 15 : 18,
                      color: palette.accent,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 6 : 12),
          OnboardingHint(
            text: l10n.onboardingAccountGuestNote,
            icon: Icons.lock_open_rounded,
            color: palette.textMuted,
            fontSize: compact ? 10 : 12.5,
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 700;
        final content = compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const _CloudEmblem(size: 104),
                      const SizedBox(width: 10),
                      Expanded(child: buildBenefits(compact: true)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  buildActions(compact: true),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 270,
                    child: Center(child: _CloudEmblem(size: 230)),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        buildBenefits(compact: false),
                        const SizedBox(height: 6),
                        buildActions(compact: false),
                      ],
                    ),
                  ),
                ],
              );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OnboardingStepIntro(
              eyebrow: l10n.onboardingAccountEyebrow,
              title: l10n.onboardingAccountTitle,
              subtitle: l10n.onboardingAccountSubtitle,
              icon: Icons.cloud_done_rounded,
            ),
            SizedBox(height: compact ? 8 : 22),
            OnboardingPanel(
              padding: compact
                  ? const EdgeInsets.fromLTRB(10, 10, 10, 10)
                  : const EdgeInsets.fromLTRB(20, 20, 20, 22),
              radius: compact ? 20 : 26,
              borderColor: palette.primary.withValues(alpha: 0.32),
              gradient: LinearGradient(
                colors: [
                  palette.primary.withValues(
                    alpha: palette.isDark ? 0.22 : 0.12,
                  ),
                  palette.cardSurface.withValues(
                    alpha: palette.isDark ? 0.82 : 0.94,
                  ),
                  palette.accent.withValues(
                    alpha: palette.isDark ? 0.14 : 0.08,
                  ),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: content,
            ),
          ],
        );
      },
    );
  }
}

class _CloudEmblem extends StatelessWidget {
  const _CloudEmblem({this.size = 230});

  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return SizedBox(
      width: size,
      height: size,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 230,
          height: 230,
          child: Stack(
            alignment: Alignment.center,
            children: [
              for (final size in [226.0, 184.0, 146.0])
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: palette.primary.withValues(
                        alpha: size == 226 ? 0.16 : 0.26,
                      ),
                      width: 1.4,
                    ),
                  ),
                ),
              Container(
                width: 116,
                height: 116,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [palette.primary, palette.accent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: palette.primary.withValues(alpha: 0.42),
                      blurRadius: 26,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.cloud_done_rounded,
                  color: Colors.white,
                  size: 52,
                ),
              ),
              PositionedDirectional(
                top: 34,
                end: 30,
                child: _OrbitDot(
                  color: palette.gold,
                  size: 26,
                  icon: Icons.star_rounded,
                ),
              ),
              PositionedDirectional(
                bottom: 36,
                start: 26,
                child: _OrbitDot(
                  color: palette.success,
                  size: 28,
                  icon: Icons.check_rounded,
                ),
              ),
              PositionedDirectional(
                top: 70,
                start: 14,
                child: _OrbitDot(
                  color: palette.accent,
                  size: 20,
                  icon: Icons.devices_rounded,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrbitDot extends StatelessWidget {
  const _OrbitDot({
    required this.color,
    required this.size,
    required this.icon,
  });

  final Color color;
  final double size;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.65),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: size * 0.55, color: Colors.white),
    );
  }
}
