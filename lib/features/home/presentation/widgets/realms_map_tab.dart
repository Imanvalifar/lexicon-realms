import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/mode_visuals.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/realm.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

import 'realms/journey_path_painter.dart';
import 'realms/realm_landmark_painter.dart';
import 'realms/stage_preview_sheet.dart';

/// Continuous winding journey map showing all themed Lands and their stages
/// connected along an atmospheric adventure path.
class RealmsMapTab extends StatelessWidget {
  const RealmsMapTab({super.key});

  static const _curvePattern = [0.0, 0.72, 0.0, -0.72];

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final curriculum = context.watch<CurriculumCubit>().state;
    final bundle = curriculum.bundle;
    final profile = context.watch<ProgressionBloc>().state.profile;

    if (bundle == null) {
      return Center(
        child: curriculum.errorMessage != null
            ? Text(curriculum.errorMessage!, style: TextStyle(color: palette.danger))
            : const CircularProgressIndicator(),
      );
    }

    final realms = [...bundle.realms]..sort((a, b) => a.unlockStars.compareTo(b.unlockStars));
    const policy = StageUnlockPolicy();
    final nextStage = policy.recommendedNextStage(realms, bundle.stages, profile);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 36),
      physics: const BouncingScrollPhysics(),
      itemCount: realms.length,
      itemBuilder: (context, rIndex) {
        final realm = realms[rIndex];
        final realmStages = bundle.stages.where((s) => s.realmId == realm.id).toList()
          ..sort((a, b) => a.index.compareTo(b.index));
        final realmUnlocked = policy.isRealmUnlocked(realm, profile);
        final realmStars = realmStages.fold<int>(
          0,
          (sum, s) => sum + (profile.stageRecords[s.id]?.stars ?? 0),
        );

        return Column(
          children: [
            _RealmLandmarkHeader(
              realm: realm,
              isUnlocked: realmUnlocked,
              earnedStars: realmStars,
              maxStars: realmStages.length * 3,
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < realmStages.length; i++) ...[
              _WindingStageNode(
                stage: realmStages[i],
                alignX: _curvePattern[i % _curvePattern.length],
                isUnlocked: policy.isStageUnlocked(realmStages[i], realm, realmStages, profile),
                isNext: nextStage?.id == realmStages[i].id,
                stars: profile.stageRecords[realmStages[i].id]?.stars ?? 0,
                realmColor: Color(realm.primaryColor),
              ),
              if (i < realmStages.length - 1)
                SizedBox(
                  height: 36,
                  width: double.infinity,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: JourneyConnectorPainter(
                        fromAlignX: _curvePattern[i % _curvePattern.length],
                        toAlignX: _curvePattern[(i + 1) % _curvePattern.length],
                        color: Color(realm.primaryColor),
                        isCompleted: (profile.stageRecords[realmStages[i].id]?.stars ?? 0) > 0,
                      ),
                    ),
                  ),
                ),
            ],
            const SizedBox(height: 28),
          ],
        );
      },
    );
  }
}

class _RealmLandmarkHeader extends StatelessWidget {
  const _RealmLandmarkHeader({
    required this.realm,
    required this.isUnlocked,
    required this.earnedStars,
    required this.maxStars,
  });

  final Realm realm;
  final bool isUnlocked;
  final int earnedStars;
  final int maxStars;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 126,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: RealmLandmarkPainter(
                  realmId: realm.id,
                  primaryColor: Color(realm.primaryColor),
                  secondaryColor: Color(realm.secondaryColor),
                  isUnlocked: isUnlocked,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Text(realm.emoji, style: const TextStyle(fontSize: 42)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          context.l10n.realmName(realm.id, fallback: realm.name),
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isUnlocked
                              ? '★ $earnedStars / $maxStars Stars'
                              : '🔒 Requires ${realm.unlockStars} Stars',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WindingStageNode extends StatelessWidget {
  const _WindingStageNode({
    required this.stage,
    required this.alignX,
    required this.isUnlocked,
    required this.isNext,
    required this.stars,
    required this.realmColor,
  });

  final Stage stage;
  final double alignX;
  final bool isUnlocked;
  final bool isNext;
  final int stars;
  final Color realmColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final nodeColor = !isUnlocked
        ? palette.textMuted.withValues(alpha: 0.35)
        : stage.isBossStage
            ? const Color(0xFFEF4444)
            : realmColor;

    return Align(
      alignment: Alignment(alignX * 0.55, 0),
      child: GestureDetector(
        onTap: isUnlocked ? () => showStagePreviewSheet(context, stage) : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: stage.isBossStage ? 82 : 70,
              height: stage.isBossStage ? 82 : 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [nodeColor, nodeColor.withValues(alpha: 0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: isNext ? palette.gold : Colors.white.withValues(alpha: 0.55),
                  width: isNext ? 3.5 : 2,
                ),
                boxShadow: isUnlocked
                    ? [
                        BoxShadow(
                          color: (isNext ? palette.gold : nodeColor).withValues(alpha: 0.38),
                          blurRadius: isNext ? 18 : 10,
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                isUnlocked ? stage.mode.icon : Icons.lock_rounded,
                color: Colors.white,
                size: stage.isBossStage ? 34 : 28,
              ),
            ),
            const SizedBox(height: 6),
            if (isUnlocked)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var s = 1; s <= 3; s++)
                    Icon(
                      s <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: 16,
                      color: s <= stars ? palette.gold : palette.textMuted,
                    ),
                ],
              ),
            const SizedBox(height: 2),
            Text(
              context.l10n.stageTitle(stage.id, fallback: stage.title),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isUnlocked ? palette.textPrimary : palette.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
