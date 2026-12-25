import 'package:equatable/equatable.dart';

/// A category treasure map.
///
/// Each map is dedicated to exactly one vocabulary [category] and owns a
/// short dotted trail of [Stage]s. Mastering every place on the map completes
/// the category and reveals the next map in [order].
class TreasureMap extends Equatable {
  const TreasureMap({
    required this.id,
    required this.order,
    required this.category,
    required this.name,
    required this.subtitle,
    required this.theme,
    required this.emoji,
  });

  final String id;

  /// 1-based position in the campaign sequence (maps unlock in order).
  final int order;

  /// Canonical vocabulary category this map teaches (e.g. `Animals`).
  final String category;
  final String name;
  final String subtitle;

  /// Presentation theme key resolved by the map theme catalog.
  final String theme;
  final String emoji;

  @override
  List<Object?> get props => [id, order, category, name, subtitle, theme, emoji];
}
