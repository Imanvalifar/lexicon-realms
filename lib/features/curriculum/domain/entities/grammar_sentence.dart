import 'package:equatable/equatable.dart';

class GrammarSentence extends Equatable {
  const GrammarSentence({
    required this.id,
    required this.sentence,
    required this.level,
    required this.topic,
    required this.translationFa,
    required this.tipEn,
    required this.tipFa,
  });

  final String id;
  final String sentence;
  final String level;
  final String topic;
  final String translationFa;
  final String tipEn;
  final String tipFa;

  List<String> get tokens => sentence.split(' ').where((w) => w.isNotEmpty).toList();

  @override
  List<Object?> get props => [id, sentence, level, topic, translationFa, tipEn, tipFa];
}
