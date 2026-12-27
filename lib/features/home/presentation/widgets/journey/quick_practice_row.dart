import 'package:lexicon_realms/app/theme/mode_visuals.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/presentation/pages/game_session_page.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class QuickPracticeRow extends StatelessWidget {
  const QuickPracticeRow({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.quickPractice,
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 560 ? 4 : 2;
            const gap = 10.0;
            final cardWidth = (constraints.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final mode in GameMode.values)
                  SizedBox(
                    width: cardWidth,
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                      borderColor: mode.accentColor.withValues(alpha: 0.35),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GameSessionPage(
                            config: SessionConfig(
                              mode: mode,
                              title: context.l10n.modeLabel(mode),
                              goalCount: 8,
                              maxHearts: 4,
                              cefrLevels: const ['A1', 'A2'],
                              categories: const [],
                              rewardXp: 80,
                              rewardCoins: 40,
                            ),
                          ),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (mode == GameMode.prismPutt)
                            SizedBox.square(
                              dimension: 34,
                              child: ClipRect(
                                child: OverflowBox(
                                  alignment: palette.mode.isChildren
                                      ? Alignment.bottomCenter : Alignment.topCenter,
                                  minWidth: 102, maxWidth: 102,
                                  minHeight: 68, maxHeight: 68,
                                  child: Image.asset(GameSvgAssets.prismAtlas,
                                      excludeFromSemantics: true),
                                ),
                              ),
                            )
                          else
                            SvgAsset(mode.svgAsset, width: 34, height: 34),
                          const SizedBox(height: 6),
                          Text(
                            context.l10n.modeLabel(mode),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
