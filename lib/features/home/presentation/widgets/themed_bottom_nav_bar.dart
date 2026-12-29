import 'dart:ui' as ui;

import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'map/map_theme.dart';

/// Glass bottom navigation bar whose tint, accent and indicator colours sync
/// with both the selected tab and the category map currently on screen.
class ThemedBottomNavBar extends StatelessWidget {
  const ThemedBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.dueCount,
    required this.mapThemeNotifier,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final int dueCount;
  final ValueNotifier<TreasureMapTheme?> mapThemeNotifier;

  Color _accentForTab(
    int index,
    TreasureMapTheme? mapTheme,
    WorldPalette palette,
  ) {
    return switch (index) {
      0 => palette.primary,
      1 => mapTheme?.accent ?? palette.primary,
      2 => const Color(0xFFF59E0B), // Library: warm parchment amber
      3 => palette.accent, // Lexicon: review sky/teal
      _ => palette.gold, // Trophies: medal gold
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;

    return ValueListenableBuilder<TreasureMapTheme?>(
      valueListenable: mapThemeNotifier,
      builder: (context, mapTheme, _) {
        final onMap = selectedIndex == 1;
        final home = selectedIndex == 0;
        final accent = _accentForTab(selectedIndex, mapTheme, palette);
        final bgColor = home
            ? (palette.isDark
                  ? const Color(0xda111931)
                  : const Color(0xdbfffaf0))
            : onMap
            ? Color.lerp(
                mapTheme?.seaDeep ?? palette.bgSurface,
                const Color(0xFF0B1424),
                0.78,
              )!.withValues(alpha: 0.9)
            : Color.lerp(
                palette.bgSurface,
                accent,
                0.10,
              )!.withValues(alpha: 0.72);
        final selectedColor = home
            ? (palette.isDark
                  ? const Color(0xffffd475)
                  : const Color(0xff005546))
            : onMap
            ? const Color(0xFFFFDF90)
            : accent;
        final unselectedColor = onMap
            ? Colors.white.withValues(alpha: 0.86)
            : palette.textSecondary;
        final labelShadow = onMap
            ? const [
                Shadow(
                  color: Colors.black87,
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ]
            : const <Shadow>[];

        TextStyle labelStyle(bool selected) => TextStyle(
          fontFamily: 'Nunito',
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: selected ? selectedColor : unselectedColor,
          shadows: labelShadow,
        );

        return ClipRect(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(
              sigmaX: onMap ? 4 : 18,
              sigmaY: onMap ? 4 : 18,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: bgColor,
                border: Border(
                  top: BorderSide(
                    color: onMap
                        ? const Color(0xC6FFDB88)
                        : palette.borderSubtle,
                    width: 0.9,
                  ),
                ),
              ),
              child: NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: onDestinationSelected,
                height: 66,
                elevation: 0,
                backgroundColor: Colors.transparent,
                indicatorColor: onMap
                    ? const Color(0xFF385569)
                    : accent.withValues(alpha: 0.22),
                surfaceTintColor: Colors.transparent,
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                labelTextStyle: WidgetStateProperty.resolveWith(
                  (states) => labelStyle(states.contains(WidgetState.selected)),
                ),
                destinations: [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined, color: unselectedColor),
                    selectedIcon: Icon(
                      Icons.home_rounded,
                      color: selectedColor,
                    ),
                    label: context.l10n.navJourney,
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.map_outlined, color: unselectedColor),
                    selectedIcon: Icon(Icons.map_rounded, color: selectedColor),
                    label: context.l10n.navRealms,
                  ),
                  NavigationDestination(
                    icon: Icon(
                      Icons.local_library_outlined,
                      color: unselectedColor,
                    ),
                    selectedIcon: Icon(
                      Icons.local_library_rounded,
                      color: selectedColor,
                    ),
                    label: context.l10n.navLibrary,
                  ),
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible: dueCount > 0,
                      label: Text('$dueCount'),
                      child: Icon(
                        Icons.menu_book_outlined,
                        color: unselectedColor,
                      ),
                    ),
                    selectedIcon: Icon(
                      Icons.menu_book_rounded,
                      color: selectedColor,
                    ),
                    label: context.l10n.navLexicon,
                  ),
                  NavigationDestination(
                    icon: Icon(
                      Icons.emoji_events_outlined,
                      color: unselectedColor,
                    ),
                    selectedIcon: Icon(
                      Icons.emoji_events_rounded,
                      color: selectedColor,
                    ),
                    label: context.l10n.navTrophies,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
