import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class SessionPauseDialog extends StatelessWidget {
  const SessionPauseDialog({
    super.key,
    required this.mode,
    required this.l10n,
    required this.onResume,
    required this.onRestart,
    required this.onExit,
  });

  final GameMode mode;
  final AppLocalizations l10n;
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).shortestSide < 600;
    final buttonHeight = compact ? 46.0 : 58.0;
    // Intercept Android back inside the dialog so it resumes the game
    // instead of silently popping the dialog and stranding `paused`.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        onResume();
      },
      child: AlertDialog(
        backgroundColor: AppColors.bgSurface,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        titlePadding: EdgeInsets.fromLTRB(24, compact ? 16 : 24, 24, 0),
        contentPadding: EdgeInsets.fromLTRB(
          24,
          compact ? 8 : 16,
          24,
          compact ? 12 : 24,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text(
          l10n.adventurePaused,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontWeight: FontWeight.w700,
          ),
        ),
        content: SizedBox(
          width: 340,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GuideButton(GuideId.game(mode), automatic: false),
                Text(
                  l10n.modeInstruction(mode),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: compact ? 12 : 24),
                JuicyButton(
                  label: l10n.resume,
                  icon: Icons.play_arrow_rounded,
                  width: double.infinity,
                  height: buttonHeight,
                  color: AppColors.success,
                  shadowColor: AppColors.successDark,
                  onPressed: onResume,
                ),
                SizedBox(height: compact ? 8 : 12),
                JuicyButton(
                  label: l10n.restart,
                  icon: Icons.replay_rounded,
                  width: double.infinity,
                  height: buttonHeight,
                  color: AppColors.primary,
                  onPressed: onRestart,
                ),
                SizedBox(height: compact ? 8 : 12),
                JuicyButton(
                  label: l10n.exitToMap,
                  icon: Icons.map_rounded,
                  width: double.infinity,
                  height: buttonHeight,
                  color: AppColors.danger,
                  shadowColor: AppColors.dangerDark,
                  onPressed: onExit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
