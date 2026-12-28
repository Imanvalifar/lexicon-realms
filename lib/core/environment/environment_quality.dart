import 'package:flutter/widgets.dart';

enum EnvironmentQuality {
  automatic,
  low,
  medium,
  high,
  ultra;

  double get intensity => switch (this) {
    low => .38,
    medium => .62,
    high => .85,
    automatic || ultra => 1,
  };

  /// Limit scenery paints independently of simulation and interaction.
  double rate(double density, double display) => switch (this) {
    low => 24,
    medium => 30,
    high => 60,
    ultra => display,
    automatic =>
      density < .6
          ? 24
          : density < .82
          ? 30
          : 60,
  };
}

class EnvironmentSettings extends InheritedWidget {
  const EnvironmentSettings({
    super.key,
    required this.quality,
    required super.child,
  });
  final EnvironmentQuality quality;

  static EnvironmentQuality of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<EnvironmentSettings>()
          ?.quality ??
      EnvironmentQuality.automatic;

  @override
  bool updateShouldNotify(EnvironmentSettings oldWidget) =>
      quality != oldWidget.quality;
}
