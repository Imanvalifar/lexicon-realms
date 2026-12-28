import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/ambient_background.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'placement_exam_page.dart';

/// Offered after World Selection so the user can either take a quick
/// placement exam to find their English level (A1..C1) or start at A1.
class PlacementIntroPage extends StatelessWidget {
  const PlacementIntroPage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: GlassCard(
                  borderColor: palette.primary.withValues(alpha: 0.45),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          gradient: palette.heroCardGradient,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Icon(
                          Icons.quiz_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        l10n.onboardingPlacementTitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.onboardingPlacementSubtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 15,
                          height: 1.45,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      JuicyButton(
                        label: l10n.onboardingPlacementStart,
                        icon: Icons.school_rounded,
                        width: double.infinity,
                        height: 56,
                        color: palette.primary,
                        shadowColor: palette.primaryDark,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const PlacementExamPage(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          onPressed: () => context
                              .read<SettingsCubit>()
                              .completePlacement('A1'),
                          child: Text(
                            l10n.onboardingPlacementSkip,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 16,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
