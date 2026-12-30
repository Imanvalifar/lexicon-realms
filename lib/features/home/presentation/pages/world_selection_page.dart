import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/features/settings/presentation/widgets/parental_gate_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// First-launch onboarding screen where the player chooses between the
/// Adult Knight Citadel and the Children Animal Kingdom.
class WorldSelectionPage extends StatelessWidget {
  const WorldSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A0F1F), Color(0xFF151C3A), Color(0xFF0F2A38)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 780;
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 28,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 980),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: const Text(
                            'LEXICON REALMS',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 13,
                              letterSpacing: 1.8,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF38BDF8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Choose Your World',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Pick the adventure style that fits you best. You can switch anytime in Settings.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                        const SizedBox(height: 28),
                        if (wide)
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _WorldCard(
                                    mode: WorldMode.adult,
                                    title: 'Knight’s Citadel',
                                    subtitle: 'Adults & Teens',
                                    description: 'Sleek obsidian-and-gold RPG theme. Make the hero your own, dress them from ragged starter clothes into legendary armor, and master English.',
                                    companionId:
                                        CompanionCatalog.defaultAdultId,
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF1E1B4B),
                                        Color(0xFF0F172A),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    accentColor: const Color(0xFFF59E0B),
                                    textColor: Colors.white,
                                    subtitleColor: const Color(0xFFCBD5E1),
                                    onSelect: () => unawaited(
                                      requestWorldModeChange(
                                        context,
                                        WorldMode.adult,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: _WorldCard(
                                    mode: WorldMode.children,
                                    title: 'Animal Kingdom',
                                    subtitle: 'Kids & Young Explorers',
                                    description: 'Bright sunlit storybook world! Adventure with your own hero, earn hero gear, and enjoy illustrated tales.',
                                    companionId:
                                        CompanionCatalog.defaultChildId,
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFE0F2FE),
                                        Color(0xFFDCFCE7),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    accentColor: const Color(0xFF10B981),
                                    textColor: const Color(0xFF0F172A),
                                    subtitleColor: const Color(0xFF334155),
                                    onSelect: () => unawaited(
                                      requestWorldModeChange(
                                        context,
                                        WorldMode.children,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          _WorldCard(
                            mode: WorldMode.adult,
                            title: 'Knight’s Citadel',
                            subtitle: 'Adults & Teens',
                            description: 'Sleek obsidian-and-gold RPG theme. Make the hero your own, dress them from ragged starter clothes into legendary armor, and master English.',
                            companionId: CompanionCatalog.defaultAdultId,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1E1B4B), Color(0xFF0F172A)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            accentColor: const Color(0xFFF59E0B),
                            textColor: Colors.white,
                            subtitleColor: const Color(0xFFCBD5E1),
                            onSelect: () => unawaited(
                              requestWorldModeChange(context, WorldMode.adult),
                            ),
                          ),
                          const SizedBox(height: 18),
                          _WorldCard(
                            mode: WorldMode.children,
                            title: 'Animal Kingdom',
                            subtitle: 'Kids & Young Explorers',
                            description: 'Bright sunlit storybook world! Adventure with your own hero, earn hero gear, and enjoy illustrated tales.',
                            companionId: CompanionCatalog.defaultChildId,
                            gradient: const LinearGradient(
                              colors: [Color(0xFFE0F2FE), Color(0xFFDCFCE7)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            accentColor: const Color(0xFF10B981),
                            textColor: const Color(0xFF0F172A),
                            subtitleColor: const Color(0xFF334155),
                            onSelect: () => unawaited(
                              requestWorldModeChange(
                                context,
                                WorldMode.children,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _WorldCard extends StatelessWidget {
  const _WorldCard({
    required this.mode,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.companionId,
    required this.gradient,
    required this.accentColor,
    required this.textColor,
    required this.subtitleColor,
    required this.onSelect,
  });

  final WorldMode mode;
  final String title;
  final String subtitle;
  final String description;
  final String companionId;
  final LinearGradient gradient;
  final Color accentColor;
  final Color textColor;
  final Color subtitleColor;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onSelect,
        child: Ink(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.65),
              width: 2,
            ),
            // Large blur masks are expensive to composite every time a
            // hero or a background moves in a software-rendered browser.
            boxShadow: kIsWeb
                ? [
                    const BoxShadow(
                      color: Color(0x66030618),
                      offset: Offset(0, 12),
                      spreadRadius: -3,
                    ),
                    BoxShadow(
                      color: accentColor.withValues(alpha: .36),
                      offset: const Offset(0, 6),
                      spreadRadius: -1,
                    ),
                  ]
                : [
                    BoxShadow(
                      color: accentColor.withValues(alpha: .22),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
          ),
          child: RealmCard(
            children: mode.isChildren,
            radius: 26,
            opacity: mode.isChildren ? 0.24 : 0.56,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                CompanionFigure(
                  companionId: companionId,
                  level: HeroVisualCatalog.starterLevel,
                  size: 138,
                  animate: false,
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: subtitleColor,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    mode.isAdult ? 'Enter Citadel' : 'Enter Kingdom',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
