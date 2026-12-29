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
  });
  final String name, title;
  final String? subtitle;
  final int upgradeCost;
  final VoidCallback? onUpgrade, onPlay;
  final VoidCallback onCustomize;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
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
          maxLines: 1,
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
            'Upgrade · $upgradeCost',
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
    final compact = MediaQuery.sizeOf(context).height < 460;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (compact && onUpgrade != null)
          Row(
            children: [
              Expanded(child: identity),
              const SizedBox(width: 8),
              Flexible(child: upgrade),
            ],
          )
        else ...[
          identity,
          if (onUpgrade != null) ...[const SizedBox(height: 4), upgrade],
        ],
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: JuicyButton(
                label: context.l10n.continueAdventure,
                subtitle: subtitle,
                icon: Icons.play_arrow_rounded,
                width: double.infinity,
                height:
                    62 +
                    (MediaQuery.textScalerOf(context).scale(16) - 16).clamp(
                          0,
                          32,
                        ) *
                        2.4,
                fontSize: MediaQuery.sizeOf(context).width < 370 ? 15 : 17,
                color: palette.success,
                shadowColor: const Color(0xFF047857),
                enabled: onPlay != null,
                onPressed: onPlay,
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
