import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class FeedbackCard extends StatelessWidget {
  const FeedbackCard({
    super.key,
    required this.state,
    required this.persianEnabled,
    required this.speechService,
    this.compact = false,
  });

  final GameSessionState state;
  final bool persianEnabled;
  final SpeechService speechService;

  /// Portrait/small viewports use tighter type and controls so the bilingual
  /// explanation always fits inside the reserved card height.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isCorrect = state.feedbackIsCorrect ?? false;
    final challenge = state.currentChallenge;
    final accent = isCorrect ? AppColors.success : AppColors.danger;
    final l10n = context.l10n;
    final title = isCorrect
        ? (state.combo >= 3
              ? l10n.feedbackAmazingStreak(state.combo)
              : l10n.feedbackCorrect)
        : l10n.feedbackNotQuite;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xF2141B38),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: accent, width: 2.4),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.28),
            blurRadius: kIsWeb ? 0 : 26,
            offset: const Offset(0, kIsWeb ? 5 : 8),
          ),
        ],
      ),
      padding: compact
          ? const EdgeInsets.fromLTRB(14, 8, 8, 8)
          : const EdgeInsets.fromLTRB(18, 8, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle_rounded : Icons.info_rounded,
                color: accent,
                size: compact ? 20 : 22,
              ),
              SizedBox(width: compact ? 6 : 8),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontWeight: FontWeight.w700,
                    fontSize: compact ? 17 : 19,
                    color: accent,
                  ),
                ),
              ),
              if (challenge != null && !isCorrect) ...[
                SizedBox(width: compact ? 6 : 8),
                Flexible(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 8 : 10,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      challenge.correctAnswer,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w700,
                        fontSize: compact ? 16 : 17,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ),
              ],
              const Spacer(),
              if (isCorrect)
                Padding(
                  padding: EdgeInsets.only(left: compact ? 4 : 8),
                  child: Text(
                    '+${state.lastPoints}',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w700,
                      fontSize: compact ? 19 : 20,
                      color: AppColors.gold,
                    ),
                  ),
                ),
              IconButton(
                tooltip: l10n.listen,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  if (challenge != null) {
                    unawaited(speechService.speak(challenge.spokenText));
                  }
                },
                icon: Icon(
                  Icons.volume_up_rounded,
                  color: AppColors.accent,
                  size: compact ? 20 : 22,
                ),
              ),
            ],
          ),
          if (challenge?.explanationEn != null) ...[
            SizedBox(height: compact ? 2 : 3),
            Flexible(
              child: Text(
                challenge!.explanationEn!,
                maxLines: compact ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: compact ? 12.5 : 13.5,
                  height: 1.2,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
          if (persianEnabled && challenge?.explanationFa != null) ...[
            SizedBox(height: compact ? 1 : 2),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                challenge!.explanationFa!,
                textDirection: TextDirection.rtl,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: compact ? 13.0 : 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.gold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
