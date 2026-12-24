import 'package:equatable/equatable.dart';

class WordItem extends Equatable {
  const WordItem({
    required this.id,
    required this.word,
    required this.phonetic,
    required this.pos,
    required this.level,
    required this.category,
    required this.emoji,
    required this.definitionEn,
    required this.translationFa,
    required this.exampleEn,
    required this.exampleFa,
    required this.synonyms,
    required this.antonyms,
    required this.collocations,
  });

  final String id;
  final String word;
  final String phonetic;
  final String pos;
  final String level;
  final String category;
  final String emoji;
  final String definitionEn;
  final String translationFa;
  final String exampleEn;
  final String exampleFa;
  final List<String> synonyms;
  final List<String> antonyms;
  final List<String> collocations;

  @override
  List<Object?> get props => [
        id,
        word,
        phonetic,
        pos,
        level,
        category,
        emoji,
        definitionEn,
        translationFa,
        exampleEn,
        exampleFa,
        synonyms,
        antonyms,
        collocations,
      ];
}
