import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/app/theme/mode_visuals.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/utils/persian_text.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class PromptCard extends StatelessWidget {
  const PromptCard({
    super.key,
    required this.challenge,
    required this.mode,
    required this.persianEnabled,
    required this.onHint,
    required this.speechService,
    this.onClear,
    this.onBackspace,
    this.compact = false,
  });

  final Challenge challenge;
  final GameMode mode;
  final bool persianEnabled;
  final VoidCallback onHint;
  final SpeechService speechService;
  final VoidCallback? onClear;
  final VoidCallback? onBackspace;

  /// Portrait phones have ~360 dp of width and a short card: shrink type and
  /// controls so the prompt never clips under the bilingual gloss.
  final bool compact;

  String _kindLabel(AppLocalizations l10n) {
    switch (challenge.kind) {
      case ChallengeKind.meaningToWord:
        return mode == GameMode.orchardRush
            ? l10n.kindPickTheFruit
            : l10n.kindFindTheWord;
      case ChallengeKind.spelling:
        return l10n.kindSpellTheWord(challenge.correctAnswer.length);
      case ChallengeKind.sentenceOrder:
        return l10n.kindGrammarTopic(challenge.prompt.toUpperCase());
      case ChallengeKind.synonymMatch:
        return l10n.kindSynonymSpell;
      case ChallengeKind.antonymMatch:
        return l10n.kindOppositeHex;
      case ChallengeKind.wordToMeaning:
        return l10n.kindWordTranslation;
      case ChallengeKind.cloze:
        return l10n.kindGrammarScroll;
    }
  }

  String _mainText(AppLocalizations l10n) {
    switch (mode) {
      case GameMode.runeBridge:
        if (persianEnabled && (challenge.promptFa?.isNotEmpty ?? false)) {
          return challenge.promptFa!;
        }
        return l10n.arrangeRunesPrompt;
      default:
        return challenge.prompt;
    }
  }

  String? get _secondaryText {
    if (!persianEnabled) return null;
    final fa = challenge.promptFa;
    if (fa == null || fa.isEmpty || fa == challenge.prompt) return null;
    if (mode == GameMode.runeBridge) return null;
    return fa;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mainText = _mainText(l10n);
    final secondary = _secondaryText;
    final mainIsPersian = containsPersianScript(mainText);
    final isLongCloze =
        challenge.kind == ChallengeKind.cloze ||
        challenge.kind == ChallengeKind.spelling;
    final mainFontSize = mainIsPersian
        ? (compact ? 20.0 : 27.0)
        : (mode == GameMode.bossBattle && !isLongCloze
              ? (compact ? 26.0 : 34.0)
              : (compact ? 19.0 : 24.0));
    final emojiSize = compact ? 28.0 : 40.0;
    final vertical =
        MediaQuery.sizeOf(context).width < 460 &&
        MediaQuery.orientationOf(context) == Orientation.portrait;
    final actionSize = vertical && (onBackspace != null || onClear != null)
        ? 35.0
        : (compact ? 42.0 : 44.0);
    final actionGap = vertical ? 2.0 : (compact ? 6.0 : 8.0);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xE6141B38),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: mode.accentColor.withValues(alpha: 0.45),
          width: 1.6,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x59000000),
            blurRadius: kIsWeb ? 0 : 20,
            offset: Offset(0, kIsWeb ? 5 : 8),
          ),
        ],
      ),
      padding: compact
          ? const EdgeInsets.fromLTRB(14, 8, 8, 8)
          : const EdgeInsets.fromLTRB(22, 12, 14, 12),
      child: Row(
        children: [
          if (challenge.emoji != null && mode != GameMode.runeBridge) ...[
            Text(challenge.emoji!, style: TextStyle(fontSize: emojiSize)),
            SizedBox(width: compact ? 8 : 14),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _kindLabel(l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w900,
                    fontSize: compact ? 10.5 : 12.5,
                    letterSpacing: compact ? 0.6 : 1.2,
                    color: mode.accentColor,
                  ),
                ),
                SizedBox(height: compact ? 2 : 4),
                Flexible(
                  child: SingleChildScrollView(
                    child: Text(
                      mainText,
                      textDirection: directionForText(mainText),
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w600,
                        fontSize: mainFontSize,
                        height: 1.12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                if (secondary != null) ...[
                  SizedBox(height: compact ? 2 : 3),
                  Text(
                    secondary,
                    textDirection: directionForText(secondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: compact ? 15.0 : 19.0,
                      fontWeight: FontWeight.w700,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: compact ? 6 : 10),
          Flex(
            direction: vertical ? Axis.vertical : Axis.horizontal,
            mainAxisSize: MainAxisSize.min,
            children: [
              _RoundAction(
                icon: Icons.volume_up_rounded,
                tooltip: l10n.listen,
                size: actionSize,
                onTap: () =>
                    unawaited(speechService.speak(challenge.spokenText)),
              ),
              SizedBox(width: actionGap, height: actionGap),
              _RoundAction(
                icon: Icons.lightbulb_rounded,
                tooltip: l10n.hint,
                color: AppColors.gold,
                size: actionSize,
                onTap: onHint,
              ),
              if (onBackspace != null) ...[
                SizedBox(width: actionGap, height: actionGap),
                _RoundAction(
                  icon: Icons.backspace_outlined,
                  tooltip: l10n.backspace,
                  color: AppColors.textSecondary,
                  size: actionSize,
                  onTap: onBackspace!,
                ),
              ],
              if (onClear != null) ...[
                SizedBox(width: actionGap, height: actionGap),
                _RoundAction(
                  icon: Icons.refresh_rounded,
                  tooltip: l10n.clearBridge,
                  color: AppColors.textSecondary,
                  size: actionSize,
                  onTap: onClear!,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = AppColors.accent,
    this.size = 44,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color.withValues(alpha: 0.16),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: color, size: size * 0.5),
          ),
        ),
      ),
    );
  }
}
