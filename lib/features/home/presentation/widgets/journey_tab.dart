import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/billing/presentation/pages/store_page.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/armory_labels.dart';
import 'package:lexicon_realms/features/companions/presentation/models/hero_reaction.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_armory_sheet.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/home/domain/entities/sanctuary_backdrop.dart';
import 'package:lexicon_realms/features/home/domain/services/home_backdrop_access.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_state.dart';
import 'package:lexicon_realms/features/session/presentation/navigation/session_launcher.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/settings/presentation/widgets/settings_drawer.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'journey/backdrop_picker.dart';
import 'journey/hero_bonus_rack.dart';
import 'journey/hero_sanctuary_scene.dart';
import 'journey/responsive_sanctuary.dart';
import 'journey/sanctuary_controls.dart';
import 'journey/sanctuary_header.dart';

/// Character-first Home Sanctuary. The live, customizable hero owns the page;
/// level, gear, XP bonuses, due reviews and next quest sync around them.
class JourneyTab extends StatefulWidget {
  const JourneyTab({super.key});

  @override
  State<JourneyTab> createState() => _JourneyTabState();
}

class _JourneyTabState extends State<JourneyTab> {
  static const Map<String, List<String>> _classLines = {
    'animal_bear': ['I packed a word picnic!', 'Another word together?'],
    'animal_fox': [
      'Can you find a leaf shaped like a letter?',
      'Another word together?',
    ],
    'animal_owl': ['Whoo is ready for a story?', 'Another word together?'],
    'animal_bunny': ['Hop along with me!', 'Another word together?'],
    'animal_panda': [
      'Which letter should we bake today?',
      'Another word together?',
    ],
    'animal_lion': [
      'My little roar sounds like a giggle!',
      'Another word together?',
    ],
    'animal_elephant': [
      'Let us make a bubble rainbow!',
      'Another word together?',
    ],
    'animal_kitten': [
      'That cloud looks like a cupcake!',
      'Another word together?',
    ],
    'knight_aldric': [
      'New words make my sword shine!',
      'Stand tall! We can do this.',
      'Ready for a word quest?',
      'One more quest, my friend?',
    ],
    'ranger_sylva': [
      'A sharp eye and a new word!',
      'The forest whispers new stories.',
      'Aim true! Let us go!',
    ],
    'mage_orin': [
      'A new word is pure magic!',
      'Knowledge is a bright light.',
      'Shall we cast a word spell?',
    ],
    'rogue_kael': [
      'I am sneaking up on new words.',
      'Sharp blades, sharper words.',
      'Strike while curiosity is hot!',
    ],
    'knight_lyra': [
      'Believe in yourself, always!',
      'Let us light up the sky together!',
      'Kind words have their own magic.',
    ],
    'warden_eira': [
      'The ice remembers every footstep.',
      'Listen. The lights are singing!',
    ],
    'weaver_nima': [
      'One grain at a time, one word at a time.',
      'How many stories fit in an hourglass?',
    ],
    'smith_azra': [
      'A spark, a hammer, a brand new word!',
      'Mistakes are how we temper steel.',
    ],
  };

  String? _speechLine;
  bool _speechOpen = false;
  bool _hintDismissed = false;
  Timer? _speechTimer;
  int _lineIndex = 0;

  @override
  void dispose() {
    _speechTimer?.cancel();
    super.dispose();
  }

  List<String> _candidateLines(
    String companionId,
    int dueCount,
    int streakDays,
  ) {
    final base = List<String>.from(
      _classLines[companionId] ?? _classLines['knight_aldric']!,
    );
    final contextual = <String>[
      if (dueCount > 0)
        '$dueCount words are waiting for review. Let us train them!',
      if (streakDays >= 2)
        '$streakDays days in a row! Our bond is growing stronger.',
    ];
    return [...contextual, ...base];
  }

  void _showSpeech(String text, {bool speakAloud = false}) {
    _speechTimer?.cancel();
    setState(() {
      _speechLine = text;
      _speechOpen = true;
    });
    _speechTimer = Timer(const Duration(seconds: 5), () {
      if (mounted) setState(() => _speechOpen = false);
    });
    if (speakAloud &&
        mounted &&
        context.read<SettingsCubit>().state.ttsEnabled) {
      _speak(text);
    }
  }

  void _speak(String text) {
    if (!sl.isRegistered<SpeechService>()) return;
    try {
      unawaited(sl<SpeechService>().speak(text, rate: 0.48));
    } catch (_) {
      // Speech is best-effort and must never interrupt interaction.
    }
  }

  void _onHeroTap(
    String companionId,
    int dueCount,
    int streakDays,
    HeroReaction kind,
  ) {
    if (sl.isRegistered<AudioService>()) {
      sl<AudioService>().playSfx(
        kind == HeroReaction.cast ? SoundEffect.spellCast : SoundEffect.pop,
        volume: 0.8,
      );
    }
    final lines = _candidateLines(companionId, dueCount, streakDays);
    final line = lines[_lineIndex % lines.length];
    _lineIndex++;
    setState(() => _hintDismissed = true);
    _showSpeech(line, speakAloud: true);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final savedBackdrop = context.select(
      (SettingsCubit cubit) => cubit.state.backdropFor(palette.mode),
    );
    final progression = context.watch<ProgressionBloc>().state;
    final profile = progression.profile;
    final dueCount = context.watch<SrsCubit>().state.dueCount;
    final bundle = context.watch<CurriculumCubit>().state.bundle;
    final backdropAccess = HomeBackdropAccess(palette.mode, profile, bundle);
    final backdrop = backdropAccess.canUse(savedBackdrop)
        ? savedBackdrop
        : SanctuaryBackdrop.initial(palette.mode).id;

    final compId = profile.activeCompanionIdFor(palette.mode);
    final spec = CompanionCatalog.byId(compId);
    final compLevel = profile.companionLevel(compId);
    final tierTitle = CompanionSpec.tierTitle(compLevel, palette.mode);

    const policy = StageUnlockPolicy();
    final recommended = (bundle?.stages.isNotEmpty ?? false)
        ? policy.recommendedNextStage(bundle!.maps, bundle.stages, profile)
        : null;
    final matchingMaps = recommended == null
        ? const []
        : (bundle?.maps.where((m) => m.id == recommended.mapId).toList() ??
              const []);
    final recommendedMap = matchingMaps.isEmpty ? null : matchingMaps.first;

    final isMax = compLevel >= 10;
    final upgradeCost = CompanionSpec.upgradeCostCoins(compLevel);
    final canUpgrade = !isMax && profile.coins >= upgradeCost;
    final xpBonus = profile.totalXpBonusPercent(palette.mode);
    final coinBonus = profile.totalCoinBonusPercent(palette.mode);
    final continueSubtitle = recommended == null
        ? null
        : '${recommendedMap == null ? context.l10n.stageTitle(recommended.id, fallback: recommended.title) : context.l10n.mapName(recommendedMap.id, fallback: recommendedMap.name)} · ${context.l10n.modeLabel(recommended.mode)}';

    return HeroSanctuaryScene(
      backdrop: backdrop,
      mapId: backdropAccess.reachedIslands.lastOrNull,
      accentColor: palette.primary,
      secondaryColor: palette.accent,
      isDark: palette.isDark,
      worldMode: palette.mode,
      hud: (frame) => ResponsiveSanctuary(
        frame: frame,
        header: SanctuaryHeader(
          profile: profile,
          // Home can paint before the web database opens. The last guide
          // step needs the same playable stage as Continue Adventure.
          guideReady:
              recommended != null &&
              progression.status == ProgressionStatus.ready,
          onStore: () => showStorePage(context),
          onSettings: () => openAppSettingsDrawer(context),
        ),
        figure: (figSize, contact) => Semantics(
          button: true,
          label: palette.mode.isChildren
              ? context.l10n.homeTalkBuddy
              : context.l10n.homeTalkHero,
          child: CompanionFigure(
            contact: contact,
            showPedestal: false,
            key: const ValueKey('active_home_hero'),
            companionId: spec.id,
            level: compLevel,
            profile: profile,
            size: figSize,
            animate: true,
            interactive: true,
            onCharacterTap: (_, kind) =>
                _onHeroTap(spec.id, dueCount, profile.streakDays, kind),
          ),
        ),

        bonuses: GuideTarget(
          GuideId.journey,
          2,
          child: HeroBonusRack(
            palette: palette,
            level: compLevel,
            tierTitle: context.l10n.heroTier(tierTitle),
            xpBonus: xpBonus,
            coinBonus: coinBonus,
          ),
        ),

        message: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
          child: _speechOpen && _speechLine != null
              ? Center(
                  key: const ValueKey('speech'),
                  child: GestureDetector(
                    onTap: () => _speak(_speechLine!),
                    child: Container(
                      constraints: const BoxConstraints(
                        maxWidth: 310,
                        minHeight: 44,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: palette.isDark
                            ? const Color(0xFF1B2444).withValues(alpha: 0.96)
                            : Colors.white.withValues(alpha: 0.97),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: palette.primary, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: palette.primary.withValues(alpha: 0.28),
                            blurRadius: 22,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: SizedBox(
                                width: (frame.message.width - 45).clamp(
                                  164,
                                  265,
                                ),
                                child: Text(
                                  _speechLine!,
                                  textDirection:
                                      _speechLine == context.l10n.homeLevelUp
                                      ? Directionality.of(context)
                                      : TextDirection.ltr,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          Icon(
                            Icons.volume_up_rounded,
                            size: 18,
                            color: palette.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : dueCount > 0
              ? Center(
                  key: const ValueKey('review'),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => showSrsModePicker(context),
                      borderRadius: BorderRadius.circular(20),
                      child: _GlassPill(
                        palette: palette,
                        accent: const Color(0xFF38BDF8),
                        interactive: true,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.bolt_rounded,
                              size: 15,
                              color: Color(0xFF38BDF8),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              context.l10n.homeWordsDue(dueCount),
                              style: TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: palette.isDark
                                    ? const Color(0xFF7DD3FC)
                                    : const Color(0xFF0369A1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : _hintDismissed
              ? const SizedBox.shrink(key: ValueKey('empty'))
              : Center(
                  key: const ValueKey('hint'),
                  child: _GlassPill(
                    palette: palette,
                    accent: palette.primary,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.touch_app_rounded,
                          size: 13,
                          color: palette.primary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          palette.mode.isChildren
                              ? context.l10n.homeTalkBuddy
                              : context.l10n.homeTalkHero,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
        controls: SanctuaryControls(
          frame: frame,
          onBackdrop: () async {
            final progression = context.read<ProgressionBloc>();
            final selection = await showModalBottomSheet<String>(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              constraints: const BoxConstraints(maxWidth: 940),
              builder: (_) => FractionallySizedBox(
                heightFactor: .84,
                child: BlocProvider.value(
                  value: progression,
                  child: BackdropPicker(
                    selected: savedBackdrop,
                    world: palette.mode,
                    curriculum: bundle,
                  ),
                ),
              ),
            );
            if (selection != null && context.mounted) {
              await context.read<SettingsCubit>().setBackdrop(
                palette.mode,
                selection,
              );
            }
          },
          name: profile.name,
          title: context.l10n.heroRole(spec),
          upgradeCost: upgradeCost,
          subtitle: bundle == null
              ? context.l10n.loadingAdventure
              : continueSubtitle,
          onCustomize: () => showCompanionArmorySheet(context),
          onPlay: recommended == null
              ? null
              : () => launchStage(context, recommended),
          onUpgrade: !canUpgrade
              ? null
              : () {
                  context.read<ProgressionBloc>().add(
                    CompanionUpgraded(spec.id),
                  );
                  _showSpeech(context.l10n.homeLevelUp, speakAloud: false);
                  if (sl.isRegistered<AudioService>()) {
                    sl<AudioService>().playSfx(SoundEffect.levelUp);
                  }
                },
        ),
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({
    required this.palette,
    required this.accent,
    this.interactive = false,
    required this.child,
  });

  final WorldPalette palette;
  final Color accent;
  final bool interactive;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: interactive ? 44 : 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: (palette.isDark ? const Color(0xFF111A36) : Colors.white)
            .withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.38)),
      ),
      child: FittedBox(fit: BoxFit.scaleDown, child: child),
    );
  }
}
