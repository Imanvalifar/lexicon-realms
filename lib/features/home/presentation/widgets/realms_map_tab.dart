import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/app/theme/mode_visuals.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/realm.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/navigation/session_launcher.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

class RealmsMapTab extends StatefulWidget {
  const RealmsMapTab({super.key});

  @override
  State<RealmsMapTab> createState() => _RealmsMapTabState();
}

class _RealmsMapTabState extends State<RealmsMapTab> {
  String? _selectedRealmId;

  @override
  Widget build(BuildContext context) {
    final curriculum = context.watch<CurriculumCubit>().state;
    final bundle = curriculum.bundle;
    final profile = context.watch<ProgressionBloc>().state.profile;

    if (bundle == null) {
      return Center(
        child: curriculum.errorMessage != null
            ? Text(curriculum.errorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.danger))
            : const CircularProgressIndicator(),
      );
    }

    final realms = [...bundle.realms]..sort((a, b) => a.unlockStars.compareTo(b.unlockStars));
    final selected = realms.firstWhere(
      (r) => r.id == _selectedRealmId,
      orElse: () => realms.first,
    );
    final stages = bundle.stages.where((s) => s.realmId == selected.id).toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    final realmUnlocked = const StageUnlockPolicy().isRealmUnlocked(selected, profile);
    final realmStars = stages.fold<int>(0, (sum, s) => sum + (profile.stageRecords[s.id]?.stars ?? 0));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 66,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            itemCount: realms.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final r = realms[i];
              final isSelected = r.id == selected.id;
              final unlocked = const StageUnlockPolicy().isRealmUnlocked(r, profile);
              return GestureDetector(
                onTap: () => setState(() => _selectedRealmId = r.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: isSelected ? Color(r.primaryColor).withValues(alpha: 0.32) : AppColors.bgSurface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? Color(r.primaryColor) : AppColors.borderSubtle,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(r.emoji, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 8),
                      Text(
                        context.l10n.realmName(r.id, fallback: r.name),
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: unlocked ? Colors.white : AppColors.textMuted,
                        ),
                      ),
                      if (!unlocked) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.lock_rounded, size: 15, color: AppColors.textMuted),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(selected.primaryColor), Color(selected.secondaryColor)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Row(
                  children: [
                    Text(selected.emoji, style: const TextStyle(fontSize: 52)),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.realmName(selected.id, fallback: selected.name),
                            style: const TextStyle(fontFamily: 'Fredoka', fontSize: 28, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            context.l10n.realmSubtitle(selected.id, fallback: selected.subtitle),
                            style: TextStyle(fontFamily: 'Nunito', fontSize: 14, color: Colors.white.withValues(alpha: 0.88)),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              _TagPill(label: context.l10n.modeLabel(selected.mode), icon: selected.mode.icon),
                              _TagPill(label: context.l10n.realmStars(realmStars, stages.length * 3), icon: Icons.star_rounded),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!realmUnlocked) ...[
                const SizedBox(height: 16),
                GlassCard(
                  child: Row(
                    children: [
                      const Icon(Icons.lock_rounded, color: AppColors.gold),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          context.l10n.unlockRealmWithStars(
                            context.l10n.realmName(selected.id, fallback: selected.name),
                            selected.unlockStars,
                          ),
                          style: const TextStyle(fontFamily: 'Nunito', fontSize: 14, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 1060
                      ? 3
                      : constraints.maxWidth >= 680
                          ? 2
                          : 1;
                  const spacing = 14.0;
                  final cardWidth = (constraints.maxWidth - spacing * (columns - 1)) / columns;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final s in stages)
                        SizedBox(
                          width: cardWidth,
                          child: _StageCard(
                            stage: s,
                            realm: selected,
                            allStages: bundle.stages,
                            profile: profile,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 12)),
        ],
      ),
    );
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({
    required this.stage,
    required this.realm,
    required this.allStages,
    required this.profile,
  });

  final Stage stage;
  final Realm realm;
  final List<Stage> allStages;
  final PlayerProfile profile;

  @override
  Widget build(BuildContext context) {
    const policy = StageUnlockPolicy();
    final unlocked = policy.isStageUnlocked(stage, realm, allStages, profile);
    final record = profile.stageRecords[stage.id];
    final stars = record?.stars ?? 0;
    final accent = Color(realm.primaryColor);

    return GlassCard(
      onTap: () {
        if (unlocked) {
          launchStage(context, stage);
        } else {
          final msg = profile.totalStars < realm.unlockStars
              ? context.l10n.unlockRealmWithStars(
                  context.l10n.realmName(realm.id, fallback: realm.name),
                  realm.unlockStars,
                )
              : context.l10n.completeStageFirst(stage.index - 1);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
          );
        }
      },
      borderColor: stage.isBossStage && unlocked
          ? AppColors.gold.withValues(alpha: 0.6)
          : unlocked
              ? accent.withValues(alpha: 0.45)
              : AppColors.borderSubtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: unlocked ? accent.withValues(alpha: 0.25) : Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: unlocked
                    ? Text('${stage.index}', style: TextStyle(fontFamily: 'Fredoka', fontWeight: FontWeight.w700, fontSize: 19, color: accent))
                    : const Icon(Icons.lock_rounded, size: 19, color: AppColors.textMuted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.stageTitle(stage.id, fallback: stage.title),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: unlocked ? Colors.white : AppColors.textMuted,
                  ),
                ),
              ),
              if (stage.isBossStage)
                const Icon(Icons.workspace_premium_rounded, color: AppColors.gold, size: 24)
              else
                Icon(stage.mode.icon, color: unlocked ? accent : AppColors.textMuted, size: 22),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            context.l10n.stageGoals(
              context.l10n.modeLabel(stage.mode),
              stage.index,
              stage.cefrLevels.join(' / '),
              stage.goalCount,
              stage.maxHearts,
            ),
            style: const TextStyle(fontFamily: 'Nunito', fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Row(
                children: List.generate(3, (i) {
                  final lit = i < stars;
                  return Icon(
                    lit ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: lit ? AppColors.gold : Colors.white24,
                    size: 22,
                  );
                }),
              ),
              const Spacer(),
              Text(context.l10n.xpReward(stage.rewardXp), style: const TextStyle(fontFamily: 'Fredoka', fontSize: 13, color: AppColors.accent)),
              const SizedBox(width: 10),
              Text('${stage.rewardCoins}🪙', style: const TextStyle(fontFamily: 'Fredoka', fontSize: 13, color: AppColors.gold)),
            ],
          ),
        ],
      ),
    );
  }
}
