import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/xp_progress_bar.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:material_ui/material_ui.dart';

class CategoryStats {
  const CategoryStats({
    required this.name,
    required this.total,
    required this.learned,
  });

  final String name;
  final int total;
  final int learned;

  int get left => (total - learned).clamp(0, total);
  double get progress => total == 0 ? 0.0 : learned / total;
}

class LexiconCategoryGrid extends StatelessWidget {
  const LexiconCategoryGrid({
    super.key,
    required this.categories,
    required this.onSelectCategory,
  });

  final List<CategoryStats> categories;
  final ValueChanged<String> onSelectCategory;

  static IconData _iconFor(String category) {
    final c = category.toLowerCase();
    if (c.contains('nature') || c.contains('animal')) return Icons.park_rounded;
    if (c.contains('food') || c.contains('drink')) return Icons.restaurant_rounded;
    if (c.contains('travel') || c.contains('place')) return Icons.flight_takeoff_rounded;
    if (c.contains('tech') || c.contains('science')) return Icons.biotech_rounded;
    if (c.contains('emotion') || c.contains('feel')) return Icons.favorite_rounded;
    if (c.contains('work') || c.contains('business')) return Icons.work_rounded;
    if (c.contains('action') || c.contains('verb')) return Icons.bolt_rounded;
    return Icons.category_rounded;
  }

  static Color _colorFor(int index) {
    const colors = [
      Color(0xFF8B5CF6),
      Color(0xFF0EA5E9),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
      Color(0xFFEC4899),
      Color(0xFF6366F1),
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 720 ? 3 : 2;
        const gap = 12.0;
        final cardW = (constraints.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < categories.length; i++)
              SizedBox(
                width: cardW,
                child: GuideTarget.when(
                  i == 0,
                  GuideId.lexicon,
                  1,
                  child: _CategoryCard(
                    stats: categories[i],
                    icon: _iconFor(categories[i].name),
                    color: _colorFor(i),
                    palette: palette,
                    onTap: () => onSelectCategory(categories[i].name),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.stats,
    required this.icon,
    required this.color,
    required this.palette,
    required this.onTap,
  });

  final CategoryStats stats;
  final IconData icon;
  final Color color;
  final WorldPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderColor: color.withValues(alpha: 0.35),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const Spacer(),
              Text(
                '${stats.learned}/${stats.total}',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            stats.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            stats.left == 0 ? 'All learned!' : '${stats.left} left to learn',
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: stats.left == 0 ? palette.success : palette.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          XpProgressBar(
            progress: stats.progress,
            height: 7,
            color: color,
          ),
        ],
      ),
    );
  }
}
