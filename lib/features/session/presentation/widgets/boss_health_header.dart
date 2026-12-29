import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/companions/domain/services/enemy_scaling.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class BossHealthHeader extends StatelessWidget {
  const BossHealthHeader({
    super.key,
    required this.state,
    required this.playerLevel,
  });

  final GameSessionState state;
  final int playerLevel;

  @override
  Widget build(BuildContext context) {
    final ratio = state.bossHpRatio;
    final enraged = ratio < 0.5 && ratio > 0;
    final children = context.worldPalette.mode.isChildren;
    final enemy = EnemyScaling.forEncounter(
      playerLevel,
      state.config.stageId,
      children: children,
    );
    final bossName = children || state.config.bossName == null
        ? context.l10n.bossName(enemy.name)
        : context.l10n.bossName(state.config.bossName);
    final role = children
        ? context.l10n.wordBuddy
        : context.l10n.bossName(enemy.suitLabel);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                enraged && !children
                    ? context.l10n.enraged
                    : '${context.l10n.armoryLevel(enemy.playerLevel)} · $role',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: enraged ? AppColors.danger : const Color(0xFFFDE68A),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                bossName.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontWeight: FontWeight.w700,
                  fontSize: playerLevel >= 6 ? 14 : 16,
                  letterSpacing: 1.1,
                  color: const Color(0xFFFCA5A5),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              Container(
                height: 22,
                width: double.infinity,
                color: Colors.white.withValues(alpha: 0.12),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 350),
                  widthFactor: ratio <= 0 ? 0.001 : ratio,
                  child: Container(
                    height: 22,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: enraged
                            ? const [Color(0xFFEF4444), Color(0xFFB91C1C)]
                            : const [Color(0xFFF87171), Color(0xFFDC2626)],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
