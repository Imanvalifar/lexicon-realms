import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'customize_hero_button.dart';

class SanctuaryControls extends StatelessWidget {
  const SanctuaryControls({
    super.key,
    required this.name,
    required this.title,
    required this.upgradeCost,
    required this.subtitle,
    required this.onUpgrade,
    required this.onPlay,
    required this.onCustomize,
    required this.onBackdrop,
  });
  final String name, title;
  final String? subtitle;
  final int upgradeCost;
  final VoidCallback? onUpgrade, onPlay;
  final VoidCallback onCustomize, onBackdrop;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final compact = MediaQuery.sizeOf(context).height < 460;
    final identity = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 25,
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
          title,
          textAlign: TextAlign.center,
          maxLines: compact ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: palette.textSecondary,
          ),
        ),
      ],
    );
    final upgrade = InkWell(
      onTap: onUpgrade,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            context.l10n.homeUpgrade(upgradeCost),
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (compact)
          Row(
            children: [
              Expanded(child: identity),
              const SizedBox(width: 8),
              if (onUpgrade != null) Flexible(child: upgrade),
              IconButton(
                tooltip: context.l10n.homeBackdrops,
                onPressed: onBackdrop,
                icon: const Icon(Icons.landscape_rounded),
              ),
            ],
          )
        else ...[
          identity,
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (onUpgrade != null) ...[
                Flexible(child: upgrade),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: onBackdrop,
                  icon: const Icon(Icons.landscape_rounded, size: 20),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(context.l10n.homeBackdrops, maxLines: 1),
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  // On short landscape screens the action panel can be as
                  // narrow as it is on a phone in portrait.
                  final narrow = box.maxWidth < 256;
                  return JuicyButton(
                    label: context.l10n.continueAdventure,
                    subtitle: subtitle,
                    icon: narrow ? null : Icons.play_arrow_rounded,
                    width: double.infinity,
                    height:
                        62 +
                        (MediaQuery.textScalerOf(context).scale(16) - 16).clamp(
                              0,
                              32,
                            ) *
                            2.4,
                    fontSize: narrow ? (box.maxWidth < 205 ? 14 : 15) : 17,
                    color: palette.success,
                    shadowColor: const Color(0xFF047857),
                    enabled: onPlay != null,
                    onPressed: onPlay,
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            CustomizeHeroButton(color: palette.primary, onTap: onCustomize),
          ],
        ),
      ],
    );
  }
}
