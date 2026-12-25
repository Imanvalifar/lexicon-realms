import 'package:flutter/material.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';

import '../painters/animal_painter.dart';
import '../painters/knight_painter.dart';

/// Animated, hardware-accelerated companion figure (Knight or Animal)
/// that renders its current evolution tier and equipped items.
class CompanionFigure extends StatefulWidget {
  const CompanionFigure({
    super.key,
    required this.companionId,
    required this.level,
    this.equippedItems = const {},
    this.size = 140,
    this.animate = true,
  });

  final String companionId;
  final int level;
  final Map<String, String> equippedItems;
  final double size;
  final bool animate;

  @override
  State<CompanionFigure> createState() => _CompanionFigureState();
}

class _CompanionFigureState extends State<CompanionFigure>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );
    if (widget.animate) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant CompanionFigure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spec = CompanionCatalog.byId(widget.companionId);
    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final CustomPainter painter = spec.worldMode == WorldMode.adult
                ? KnightPainter(
                    companionId: spec.id,
                    level: widget.level,
                    equippedItems: widget.equippedItems,
                    animValue: _controller.value,
                    primaryColor: spec.primaryColor,
                    secondaryColor: spec.secondaryColor,
                  )
                : AnimalPainter(
                    companionId: spec.id,
                    level: widget.level,
                    equippedItems: widget.equippedItems,
                    animValue: _controller.value,
                    primaryColor: spec.primaryColor,
                    secondaryColor: spec.secondaryColor,
                  );
            return CustomPaint(painter: painter);
          },
        ),
      ),
    );
  }
}
