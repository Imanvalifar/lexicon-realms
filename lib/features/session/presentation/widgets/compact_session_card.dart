import 'package:material_ui/material_ui.dart';

/// Fit both sides of the prompt card on short landscape devices.
class CompactSessionCard extends StatelessWidget {
  const CompactSessionCard({
    super.key,
    required this.compact,
    required this.child,
  });
  final bool compact;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!compact) return child;
    return LayoutBuilder(
      builder: (context, bounds) {
        const height = 116.0;
        final scale = bounds.maxHeight / height;
        return FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: bounds.maxWidth / scale,
            height: height,
            child: child,
          ),
        );
      },
    );
  }
}
