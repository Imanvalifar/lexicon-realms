import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/features/billing/presentation/pages/store_page.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_armory_sheet.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/profile/presentation/widgets/profile_sheet.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/features/session/presentation/navigation/session_launcher.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/settings/presentation/widgets/settings_drawer.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'journey/hero_sanctuary_scene.dart';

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
    'animal_fox': ['Can you find a leaf shaped like a letter?', 'Another word together?'],
    'animal_owl': ['Whoo is ready for a story?', 'Another word together?'],
    'animal_bunny': ['Hop along with me!', 'Another word together?'],
    'animal_panda': ['Which letter should we bake today?', 'Another word together?'],
    'animal_lion': ['My little roar sounds like a giggle!', 'Another word together?'],
    'animal_elephant': ['Let us make a bubble rainbow!', 'Another word together?'],
    'animal_kitten': ['That cloud looks like a cupcake!', 'Another word together?'],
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

  void _onHeroTap(String companionId, int dueCount, int streakDays, int kind) {
    if (sl.isRegistered<AudioService>()) {
      sl<AudioService>().playSfx(
        kind == 2 ? SoundEffect.spellCast : SoundEffect.pop,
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
    final profile = context.watch<ProgressionBloc>().state.profile;
    final dueCount = context.watch<SrsCubit>().state.dueCount;
    final bundle = context.watch<CurriculumCubit>().state.bundle;

    final compId = profile.activeCompanionIdFor(palette.mode);
    final spec = CompanionCatalog.byId(compId);
    final compLevel = profile.companionLevel(compId);
    final equipped = profile.equippedItemsFor(compId);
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

    return Stack(
      children: [
        Positioned.fill(
          child: HeroSanctuaryScene(
            mapId: recommended?.mapId,
            accentColor: palette.primary,
            secondaryColor: palette.accent,
            isDark: palette.isDark,
            worldMode: palette.mode,
          ),
        ),
        SafeArea(
          child: _ResponsiveSanctuary(
            child: Column(
              children: [
                // Slim floating player & currency HUD (no bulky AppBar)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 8, 0),
                  child: Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: (palette.isDark ? Colors.black : Colors.white)
                                .withValues(alpha: palette.isDark ? 0.55 : 0.86),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: palette.borderSubtle),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [palette.accent, palette.primary],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${profile.level}',
                                  style: const TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontWeight: FontWeight.w700,
                                    fontSize: 17,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 9),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      context.l10n.rankTitle(profile.level),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: palette.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: SizedBox(
                                        width: 88,
                                        height: 5,
                                        child: LinearProgressIndicator(
                                          value: profile.levelProgress,
                                          backgroundColor: palette.borderSubtle,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                palette.primary,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: (palette.isDark ? Colors.black : Colors.white)
                              .withValues(alpha: palette.isDark ? 0.55 : 0.86),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: palette.borderSubtle),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgAsset(
                              HeroVisualCatalog.iconAsset('coin'),
                              width: 22,
                              height: 22,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${profile.coins}',
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontWeight: FontWeight.w700,
                                color: palette.gold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: context.l10n.storeOpen,
                        onPressed: () => showStorePage(context),
                        icon: Icon(
                          Icons.shopping_bag_outlined,
                          color: palette.gold,
                          size: 25,
                        ),
                      ),
                      IconButton(
                        tooltip: context.l10n.settings,
                        onPressed: () => openAppSettingsDrawer(context),
                        icon: Icon(
                          Icons.settings_rounded,
                          color: palette.textSecondary,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const ProfileAvatarButton(),
                    ],
                  ),
                ),

                // The hero stage dominates the home screen
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final figSize = (constraints.maxHeight * 0.98).clamp(
                        190.0,
                        600.0,
                      );
                      return Stack(
                        children: [
                          Positioned.fill(
                            top: 46,
                            bottom: 16,
                            child: Center(
                              child: CompanionFigure(
                                key: const ValueKey('active_home_hero'),
                                companionId: spec.id,
                                level: compLevel,
                                equippedItems: equipped,
                                size: figSize,
                                animate: true,
                                interactive: true,
                                onCharacterTap: (_, kind) => _onHeroTap(
                                  spec.id,
                                  dueCount,
                                  profile.streakDays,
                                  kind,
                                ),
                              ),
                            ),
                          ),

                          // Vertical XP & coin bonus rack on the hero's left,
                          // vertically aligned with the character stage.
                          Positioned(
                            left: 10,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: IgnorePointer(
                                child: _HeroBonusRack(
                                  palette: palette,
                                  level: compLevel,
                                  tierTitle: tierTitle,
                                  xpBonus: xpBonus,
                                  coinBonus: coinBonus,
                                ),
                              ),
                            ),
                          ),

                          // Single top-of-stage slot: speech > review > tap hint.
                          // After the first tap the hint disappears for good.
                          Positioned(
                            top: 0,
                            left: 14,
                            right: 14,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: _speechOpen && _speechLine != null
                                  ? Center(
                                      key: const ValueKey('speech'),
                                      child: GestureDetector(
                                        onTap: () => _speak(_speechLine!),
                                        child: Container(
                                          constraints: const BoxConstraints(
                                            maxWidth: 310,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 9,
                                          ),
                                          decoration: BoxDecoration(
                                            color: palette.isDark
                                                ? const Color(0xFF1B2444)
                                                      .withValues(alpha: 0.96)
                                                : Colors.white.withValues(
                                                    alpha: 0.97,
                                                  ),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            border: Border.all(
                                              color: palette.primary,
                                              width: 2,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: palette.primary.withValues(
                                                  alpha: 0.28,
                                                ),
                                                blurRadius: 22,
                                                offset: const Offset(0, 8),
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  _speechLine!,
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontFamily: 'Nunito',
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w800,
                                                    height: 1.25,
                                                    color: palette.textPrimary,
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
                                                  '$dueCount words to review',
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
                                              palette.mode.isChildren ? 'Tap your buddy to talk' : 'Tap your hero to talk',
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
                          ),
                        ],
                      );
                    },
                  ),
                ),

                // Character identity, bond bonuses & portrait selector (no dashboard cards)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  profile.name,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 29,
                                    fontWeight: FontWeight.w700,
                                    color: palette.textPrimary,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withValues(
                                          alpha: palette.isDark ? 0.45 : 0.0,
                                        ),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            spec.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: palette.textSecondary,
                            ),
                          ),
                          if (canUpgrade) ...[
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () {
                                context.read<ProgressionBloc>().add(
                                  CompanionUpgraded(spec.id),
                                );
                                _showSpeech(
                                  'Level up! I feel stronger already!',
                                  speakAloud: false,
                                );
                                if (sl.isRegistered<AudioService>()) {
                                  sl<AudioService>().playSfx(
                                    SoundEffect.levelUp,
                                  );
                                }
                              },
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFF59E0B),
                                      Color(0xFFD97706),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  'Upgrade · $upgradeCost',
                                  style: const TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: JuicyButton(
                                  label: context.l10n.continueAdventure,
                                  subtitle: continueSubtitle,
                                  icon: Icons.play_arrow_rounded,
                                  width: double.infinity,
                                  height: 62,
                                  fontSize: 19,
                                  color: palette.success,
                                  shadowColor: const Color(0xFF047857),
                                  enabled: recommended != null,
                                  onPressed: recommended == null
                                      ? null
                                      : () => launchStage(context, recommended),
                                ),
                              ),
                              const SizedBox(width: 10),
                              _CustomizeHeroButton(
                                color: palette.primary,
                                onTap: () => showCompanionArmorySheet(context),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CustomizeHeroButton extends StatefulWidget {
  const _CustomizeHeroButton({required this.color, required this.onTap});

  final Color color;
  final VoidCallback onTap;

  @override
  State<_CustomizeHeroButton> createState() => _CustomizeHeroButtonState();
}

class _CustomizeHeroButtonState extends State<_CustomizeHeroButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final shadow = Color.lerp(widget.color, Colors.black, 0.42)!;
    return Tooltip(
      message: context.worldPalette.mode.isChildren ? 'Open Play Box' : 'Customize Hero',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: () {
          if (sl.isRegistered<AudioService>()) {
            sl<AudioService>().playSfx(SoundEffect.tap);
          }
          widget.onTap();
        },
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 90),
          offset: Offset(0, _pressed ? 0.12 : 0),
          child: Container(
            width: 62,
            height: 58,
            decoration: BoxDecoration(
              color: shadow,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Container(
              margin: EdgeInsets.only(bottom: _pressed ? 2 : 5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.color,
                    Color.lerp(widget.color, Colors.black, 0.15)!,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
              ),
              child: Center(
                child: SvgAsset(
                  HeroVisualCatalog.iconAsset(context.worldPalette.mode.isChildren ? 'chest' : 'armor'),
                  width: 34,
                  height: 34,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({
    required this.palette,
    required this.accent,
    required this.child,
  });

  final WorldPalette palette;
  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: (palette.isDark ? const Color(0xFF111A36) : Colors.white)
            .withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.38)),
      ),
      child: child,
    );
  }
}

/// Vertical rack of level, XP & coin emblems floating beside the hero.
class _HeroBonusRack extends StatelessWidget {
  const _HeroBonusRack({
    required this.palette,
    required this.level,
    required this.tierTitle,
    required this.xpBonus,
    required this.coinBonus,
  });

  final WorldPalette palette;
  final int level;
  final String tierTitle;
  final int xpBonus;
  final int coinBonus;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HeroStatBadge(
          palette: palette,
          iconAsset: HeroVisualCatalog.iconAsset('crown'),
          value: 'Lv.$level',
          label: tierTitle.toUpperCase(),
          accent: const Color(0xFFA78BFA),
        ),
        const SizedBox(height: 10),
        _HeroStatBadge(
          palette: palette,
          iconAsset: HeroVisualCatalog.iconAsset('bolt'),
          value: '+$xpBonus%',
          label: 'XP',
          accent: const Color(0xFF38BDF8),
        ),
        const SizedBox(height: 10),
        _HeroStatBadge(
          palette: palette,
          iconAsset: HeroVisualCatalog.iconAsset('coin'),
          value: '+$coinBonus%',
          label: 'COINS',
          accent: const Color(0xFFF59E0B),
        ),
      ],
    );
  }
}

/// Ornate stacked stat emblem: glowing icon medallion, bold value and a
/// letter-spaced caption — deliberately not a pill chip.
class _HeroStatBadge extends StatelessWidget {
  const _HeroStatBadge({
    required this.palette,
    required this.iconAsset,
    required this.value,
    required this.label,
    required this.accent,
  });

  final WorldPalette palette;
  final String iconAsset;
  final String value;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final captionColor = palette.isDark
        ? Color.lerp(accent, Colors.white, 0.25)!
        : Color.lerp(accent, Colors.black, 0.32)!;
    return Container(
      width: 76,
      padding: const EdgeInsets.fromLTRB(6, 9, 6, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: palette.isDark
              ? [
                  Color.lerp(palette.bgElevated, accent, 0.30)!,
                  Color.lerp(palette.bgElevated, Colors.black, 0.25)!,
                ]
              : [Colors.white, Color.lerp(Colors.white, accent, 0.16)!],
        ),
        border: Border.all(
          color: accent.withValues(alpha: palette.isDark ? 0.55 : 0.45),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: palette.isDark ? 0.32 : 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: palette.isDark ? 0.38 : 0.12),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(accent, Colors.white, palette.isDark ? 0.45 : 0.65)!,
                  accent.withValues(alpha: 0.85),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.6),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.55),
                  blurRadius: 10,
                  spreadRadius: 0.5,
                ),
              ],
            ),
            child: SvgAsset(iconAsset, width: 20, height: 20),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              height: 1.0,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 9.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
                height: 1.0,
                color: captionColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Keep the hero and shop reachable on short screens and at large font sizes.
class _ResponsiveSanctuary extends StatelessWidget {
  const _ResponsiveSanctuary({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final extra = (MediaQuery.textScalerOf(context).scale(16) - 16).clamp(0, 32);
      final minHeight = 570.0 + extra * 12;
      if (constraints.maxHeight >= minHeight) return child;
      return SingleChildScrollView(
        child: SizedBox(height: minHeight, child: child),
      );
    },
  );
}
