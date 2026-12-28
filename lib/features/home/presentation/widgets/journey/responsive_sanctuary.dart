import 'package:material_ui/material_ui.dart';

/// Keep the hero and shop reachable on short screens and at large font sizes.
class ResponsiveSanctuary extends StatelessWidget {
  const ResponsiveSanctuary({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final extra = (MediaQuery.textScalerOf(context).scale(16) - 16).clamp(
        0,
        32,
      );
      final minHeight = 570.0 + extra * 12;
      if (constraints.maxHeight >= minHeight) return child;
      return SingleChildScrollView(
        child: SizedBox(height: minHeight, child: child),
      );
    },
  );
}
