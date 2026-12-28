import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/app/theme/mode_visuals.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/utils/persian_text.dart';
import 'package:lexicon_realms/core/widgets/xp_progress_bar.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/hero_part_views.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class SessionTopBar extends StatelessWidget {
  const SessionTopBar({
    super.key,
    required this.state,
    required this.mode,
    required this.title,
    required this.onPause,
    this.compact = false,
    this.playerProfile,
  });

  final GameSessionState state;
  final GameMode mode;
  final String title;
  final VoidCallback onPause;
  final bool compact;
  final PlayerProfile? playerProfile;

  @override
  Widget build(BuildContext context) {
    final world = context.worldPalette.mode;
    final width = MediaQuery.sizeOf(context).width;
    final narrow = width < 600;
    final tiny = width < 380;
    final heroId = playerProfile?.activeCompanionIdFor(world) ??
        (world.isChildren ? CompanionCatalog.defaultChildId : CompanionCatalog.defaultAdultId);
    return SizedBox(
      height: compact ? 50 : 58,
      child: Row(
        children: [
          GestureDetector(
            onTap: onPause,
            child: Container(
              width: compact ? 44 : 54,
              height: compact ? 44 : 54,
              decoration: BoxDecoration(
                color: AppColors.cardGlass,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderBright),
              ),
              child: Icon(
                Icons.pause_rounded,
                color: Colors.white,
                size: compact ? 22 : 28,
              ),
            ),
          ),
          SizedBox(width: compact ? 6 : 12),
          // Hearts
          Container(
            height: compact ? 40 : 46,
            padding: EdgeInsets.symmetric(horizontal: compact ? 5 : 12),
            decoration: BoxDecoration(
              color: AppColors.cardGlass,
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              children: [
                if (narrow) ...[
                  const Icon(Icons.favorite_rounded, color: AppColors.danger, size: 18),
                  const SizedBox(width: 3),
                  Text('${state.hearts}', style: const TextStyle(color: Colors.white)),
                ] else for (var i = 0; i < state.config.maxHearts; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Icon(
                      i < state.hearts
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: i < state.hearts
                          ? AppColors.danger
                          : Colors.white24,
                      size: compact ? 18 : 23,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: compact ? 6 : 12),
          Expanded(
            child: Container(
              height: compact ? 40 : 48,
              padding: EdgeInsets.symmetric(horizontal: narrow ? 5 : compact ? 10 : 16),
              decoration: BoxDecoration(
                color: AppColors.cardGlass,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Row(
                children: [
                  HeroBustAvatar(
                    companionId: heroId,
                    size: compact ? 34 : 40,
                    equippedItems: playerProfile?.equippedItemsFor(heroId) ?? const {},
                  ),
                  if (!tiny) SizedBox(width: compact ? 5 : 8),
                  if (!tiny) Flexible(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontWeight: FontWeight.w600,
                            fontSize: compact ? 13 : 17,
                            height: 1.1,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          context.l10n.modeLabel(mode).toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w900,
                            fontSize: compact ? 7.5 : 8.5,
                            letterSpacing: 0.8,
                            height: 1.1,
                            color: Color.lerp(mode.accentColor, Colors.white, 0.35),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!compact && width >= 980) ...[
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 170,
                      child: XpProgressBar(
                        progress: state.progress,
                        height: 10,
                        color: mode.accentColor,
                      ),
                    ),
                  ],
                  SizedBox(width: compact ? 6 : 10),
                  if (tiny)
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${state.correctCount}/${state.config.goalCount}',
                          style: const TextStyle(
                            fontFamily: 'Fredoka', fontSize: 15,
                            fontWeight: FontWeight.w700, color: Colors.white,
                          ),
                        ),
                      ),
                    )
                  else Text(
                    '${state.correctCount}/${state.config.goalCount}',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w700,
                      fontSize: compact ? 13 : 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: compact ? 6 : 12),
          if (!narrow && (state.multiplier > 1 || state.combo >= 2))
            Container(
              height: compact ? 40 : 46,
              margin: EdgeInsets.only(right: compact ? 4 : 10),
              padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                ),
                borderRadius: BorderRadius.circular(23),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '×${state.multiplier}',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w700,
                      fontSize: 19,
                    ),
                  ),
                ],
              ),
            ),
          Container(
            height: compact ? 40 : 46,
            padding: EdgeInsets.symmetric(horizontal: narrow ? 7 : compact ? 10 : 16),
            decoration: BoxDecoration(
              color: AppColors.cardGlass,
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.stars_rounded,
                  color: AppColors.gold,
                  size: compact ? 18 : 24,
                ),
                const SizedBox(width: 5),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: narrow ? 52 : 94),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${state.score}',
                      style: TextStyle(
                        fontFamily: 'Fredoka', fontWeight: FontWeight.w700,
                        fontSize: compact ? 15 : 20, color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
    final vertical = MediaQuery.sizeOf(context).width < 460 &&
        MediaQuery.orientationOf(context) == Orientation.portrait;
    final actionSize = vertical && (onBackspace != null || onClear != null)
        ? 35.0 : (compact ? 42.0 : 44.0);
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

/// Self-contained 3-2-1 countdown widget that notifies the session bloc when done.
class CountdownOverlay extends StatefulWidget {
  const CountdownOverlay({super.key, required this.mode, required this.onCompleted});

  final GameMode mode;

  final VoidCallback onCompleted;

  @override
  State<CountdownOverlay> createState() => _CountdownOverlayState();
}

class _CountdownOverlayState extends State<CountdownOverlay> {
  int _count = 3;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 750), (t) {
      if (!mounted) return;
      if (_count <= 1) {
        t.cancel();
        widget.onCompleted();
      } else {
        setState(() => _count--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = widget.mode;
    final kids = context.worldPalette.mode.isChildren;
    final still = MediaQuery.disableAnimationsOf(context);
    return ColoredBox(
      color: const Color(0xB5111028),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              width: 340,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: kids ? const Color(0xFF245772) : const Color(0xFF1E1C39),
                borderRadius: BorderRadius.circular(kids ? 42 : 26),
                border: Border.all(color: mode.accentColor, width: 2),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(context.l10n.modeLabel(mode), textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: 'Fredoka', fontSize: 26,
                      color: Colors.white, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(context.l10n.modeInstruction(mode), textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: 'Nunito', fontSize: 17,
                      color: Color(0xFFE0EEFF), height: 1.28, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(mode.icon, size: 28, color: AppColors.gold),
                  const SizedBox(width: 8),
                  Text(context.l10n.getReady, style: const TextStyle(
                    fontFamily: 'Fredoka', fontSize: 19, color: AppColors.gold)),
                  const SizedBox(width: 12),
                  AnimatedSwitcher(
                    duration: still ? Duration.zero : const Duration(milliseconds: 175),
                    transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
                    child: Text('$_count', key: ValueKey(_count), style: const TextStyle(
                      fontFamily: 'Fredoka', fontSize: 34, color: Colors.white,
                      fontWeight: FontWeight.w700)),
                  ),
                ]),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
