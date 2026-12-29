import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/app/theme/app_theme.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/features/session/presentation/models/session_viewport.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'boss_health_header.dart';
import 'compact_session_card.dart';
import 'session_hud_widgets.dart';

class SessionHud extends StatelessWidget {
  const SessionHud({
    super.key,
    required this.config,
    required this.state,
    required this.viewport,
    required this.playerProfile,
    required this.persianEnabled,
    required this.speechService,
    required this.onPause,
    required this.onHint,
    required this.onCountdownCompleted,
    this.onBackspace,
    this.onClear,
  });

  final SessionConfig config;
  final GameSessionState state;
  final SessionViewport viewport;
  final PlayerProfile playerProfile;
  final bool persianEnabled;
  final SpeechService speechService;
  final VoidCallback onPause;
  final VoidCallback onHint;
  final VoidCallback onCountdownCompleted;
  final VoidCallback? onBackspace;
  final VoidCallback? onClear;

  bool get _bossBattle => config.mode == GameMode.bossBattle;
  bool get _showInstruction =>
      state.phase == SessionPhase.playing && !_bossBattle;

  @override
  Widget build(BuildContext context) {
    final challenge = state.currentChallenge;
    final portrait = viewport.playfield.isPortrait;

    return Stack(
      children: [
        Column(
          children: [
            _buildTopBar(context.l10n),
            if (_bossBattle) _buildBossBar(context),
            if (challenge != null && state.phase != SessionPhase.countdown)
              _buildChallengeCard(challenge),
            if (_showInstruction && portrait)
              _buildInstruction(context.l10n, portrait: true),
            const Spacer(),
            if (_showInstruction && !portrait && !viewport.shortLandscape)
              _buildInstruction(context.l10n, portrait: false),
          ],
        ),
        ?_buildPhaseOverlay(),
      ],
    );
  }

  Widget _buildTopBar(AppLocalizations l10n) {
    final sessionTitle = l10n.sessionTitle(
      config.stageId,
      config.title,
      isSrsReview: config.isSrsReview,
    );
    final title = config.bossName != null && !_bossBattle
        ? '$sessionTitle ${l10n.bossChallengeSuffix}'
        : sessionTitle;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: viewport.compact ? 8 : 18,
        vertical: viewport.shortLandscape ? 1 : 8,
      ),
      child: SizedBox(
        height: viewport.shortLandscape ? 46 : (viewport.compact ? 50 : 58),
        child: SessionTopBar(
          state: state,
          mode: config.mode,
          compact: viewport.compactTopBar,
          title: title,
          onPause: onPause,
          playerProfile: playerProfile,
        ),
      ),
    );
  }

  Widget _buildBossBar(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: viewport.compact ? 14 : 36,
      vertical: viewport.shortLandscape ? 0 : 4,
    ),
    child: Row(
      children: [
        if (viewport.playfield.isLandscape)
          Text(
            CompanionCatalog.byId(
              playerProfile.activeCompanionIdFor(context.worldPalette.mode),
            ).name,
            style: TextStyle(
              fontFamily: AppTheme.displayFont,
              fontWeight: FontWeight.w700,
              fontSize: viewport.compact ? 13 : 17,
              color: AppColors.accent.withValues(alpha: 0.9),
              letterSpacing: 1.2,
            ),
          ),
        const SizedBox(width: 8),
        Expanded(
          child: BossHealthHeader(
            state: state,
            playerLevel: playerProfile.level,
          ),
        ),
      ],
    ),
  );

  Widget _buildChallengeCard(Challenge challenge) {
    final feedback = state.phase == SessionPhase.feedback;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: viewport.compact ? 12 : 24,
        vertical: 6,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: viewport.cardMaxWidth),
          child: SizedBox(
            height: viewport.cardHeight(feedback: feedback),
            child: CompactSessionCard(
              compact: viewport.shortLandscape,
              child: feedback
                  ? FeedbackCard(
                      state: state,
                      persianEnabled: persianEnabled,
                      compact: viewport.compact,
                      speechService: speechService,
                    )
                  : PromptCard(
                      challenge: challenge,
                      mode: config.mode,
                      persianEnabled: persianEnabled,
                      compact: viewport.compact,
                      onHint: onHint,
                      speechService: speechService,
                      onBackspace: onBackspace,
                      onClear: onClear,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstruction(AppLocalizations l10n, {required bool portrait}) =>
      Padding(
        padding: portrait
            ? const EdgeInsets.symmetric(horizontal: 24, vertical: 2)
            : const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: IgnorePointer(
          child: Text(
            l10n.modeInstruction(config.mode),
            maxLines: portrait ? 2 : 1,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTheme.bodyFont,
              fontSize: viewport.compact ? 11 : 13,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: portrait ? 0.55 : 0.5),
            ),
          ),
        ),
      );

  Widget? _buildPhaseOverlay() => switch (state.phase) {
    SessionPhase.countdown => Positioned.fill(
      child: CountdownOverlay(
        mode: config.mode,
        onCompleted: onCountdownCompleted,
      ),
    ),
    SessionPhase.loading => const Positioned.fill(
      child: ColoredBox(
        color: AppColors.bgDeep,
        child: Center(child: CircularProgressIndicator()),
      ),
    ),
    _ => null,
  };
}
