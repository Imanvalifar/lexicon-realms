import 'package:equatable/equatable.dart';

class DailyQuest extends Equatable {
  const DailyQuest({
    required this.id,
    required this.title,
    required this.emoji,
    required this.target,
    required this.progress,
    required this.rewardCoins,
  });

  final String id;
  final String title;
  final String emoji;
  final int target;
  final int progress;
  final int rewardCoins;

  bool get isCompleted => progress >= target;
  double get ratio => target <= 0 ? 0 : (progress / target).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [id, title, emoji, target, progress, rewardCoins];
}
