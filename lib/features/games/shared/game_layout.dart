import 'dart:ui';

/// Responsive layout contract shared by every Flame world and the session HUD.
///
/// The virtual world always matches the viewport's aspect ratio with a fixed
/// logical short side ([shortSide]), so:
///  * `FittedBox` / camera never letterbox — the game fills the entire screen
///    in both portrait and landscape;
///  * one logical unit has the same physical size on every device and in both
///    orientations, keeping sprites, runes and hit targets consistently sized.
///
/// Games receive this value object in their constructor and derive all positions
/// from it instead of hardcoding a 1280x720 canvas. HUD overlays are laid out in
/// Flutter screen space and stay responsive independently.
class GameLayout {
  const GameLayout({
    required this.width,
    required this.height,
    required this.viewport,
  });

  /// Canonical landscape layout (16:9) — handy for tests and previews.
  factory GameLayout.landscape({Size viewport = const Size(1280, 720)}) =>
      GameLayout.fromViewport(viewport);

  /// Builds a layout whose virtual aspect ratio exactly matches [viewport].
  factory GameLayout.fromViewport(Size viewport) {
    final w = viewport.width > 0 ? viewport.width : 1280.0;
    final h = viewport.height > 0 ? viewport.height : 720.0;
    final aspect = w / h;
    if (aspect >= 1) {
      return GameLayout(width: shortSide * aspect, height: shortSide, viewport: viewport);
    }
    return GameLayout(width: shortSide, height: shortSide / aspect, viewport: viewport);
  }

  /// Logical size of the shorter dimension in world units.
  static const double shortSide = 720;

  final double width;
  final double height;
  final Size viewport;

  bool get isPortrait => height > width;
  bool get isLandscape => !isPortrait;

  double get cx => width / 2;
  double get cy => height / 2;

  /// Horizontal safe margin for interactive content.
  double get padX => isPortrait ? 34 : 90;

  /// Usable horizontal span inside [padX].
  double get contentWidth => width - padX * 2;

  /// Vertical fraction reserved for the top HUD bar + prompt card.
  double get hudTopFraction => isPortrait ? 0.22 : 0.30;

  /// World Y below which the top HUD ends and gameplay begins.
  double get hudBottomY => height * hudTopFraction;

  /// World Y for the ground / player baseline near the bottom edge.
  double get groundY => height - (isPortrait ? 130 : 74);

  /// Vertical safe margin in portrait to leave room for the bottom HUD inset.
  double get bottomInset => isPortrait ? 90 : 0;

  @override
  String toString() => 'GameLayout(${width.toStringAsFixed(0)}x${height.toStringAsFixed(0)}, '
      'portrait=$isPortrait, viewport=${viewport.width.toStringAsFixed(0)}x${viewport.height.toStringAsFixed(0)})';
}
