import 'package:equatable/equatable.dart';

class ClozeItem extends Equatable {
  const ClozeItem({
    required this.id,
    required this.promptEn,
    required this.translationFa,
    required this.answer,
    required this.distractors,
    required this.level,
    required this.topic,
    required this.tipEn,
    required this.tipFa,
  });

  final String id;
  final String promptEn;
  final String translationFa;
  final String answer;
  final List<String> distractors;
  final String level;
  final String topic;
  final String tipEn;
  final String tipFa;

  List<String> get options => List.unmodifiable([answer, ...distractors]);

  String get completedSentence => promptEn.replaceAll('_____', answer);

  @override
  List<Object?> get props => [id, promptEn, translationFa, answer, distractors, level, topic, tipEn, tipFa];
}
