import 'package:equatable/equatable.dart';

import 'game_mode.dart';

class Realm extends Equatable {
  const Realm({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.mode,
    required this.unlockStars,
    required this.primaryColor,
    required this.secondaryColor,
    required this.emoji,
  });

  final String id;
  final String name;
  final String subtitle;
  final GameMode mode;
  final int unlockStars;
  final int primaryColor;
  final int secondaryColor;
  final String emoji;

  @override
  List<Object?> get props => [id, name, subtitle, mode, unlockStars, primaryColor, secondaryColor, emoji];
}
