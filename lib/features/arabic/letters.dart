import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/content/provenance.dart';

const _zwj = '‍';

/// Letters that never join to the following letter.
const _nonJoiners = {'ا', 'د', 'ذ', 'ر', 'ز', 'و'};

class ExampleWord {
  const ExampleWord({required this.word, required this.translit, required this.meaningEn, this.emoji});
  final String word;
  final String translit;
  final String meaningEn;

  /// Interim picture from the device emoji font until commissioned illustrations exist.
  final String? emoji;

  factory ExampleWord.fromJson(Map<String, dynamic> j) => ExampleWord(
      word: j['word'] as String,
      translit: j['translit'] as String,
      meaningEn: j['meaning_en'] as String,
      emoji: j['emoji'] as String?);
}

class ArabicLetter implements Reviewable {
  const ArabicLetter({
    required this.id,
    required this.order,
    required this.letter,
    required this.nameAr,
    required this.nameTranslit,
    required this.examples,
    required this.review,
  });
  final String id;
  final int order;
  final String letter;
  final String nameAr;
  final String nameTranslit;
  final List<ExampleWord> examples;
  @override
  final Review review;

  bool get joinsNext => !_nonJoiners.contains(letter);

  /// Positional forms produced by the font's contextual shaping (zero-width joiner).
  String get isolated => letter;
  String get initial => joinsNext ? '$letter$_zwj' : letter;
  String get medial => joinsNext ? '$_zwj$letter$_zwj' : '$_zwj$letter';
  String get finalForm => '$_zwj$letter';

  factory ArabicLetter.fromJson(Map<String, dynamic> j) => ArabicLetter(
        id: j['id'] as String,
        order: j['order'] as int,
        letter: j['letter'] as String,
        nameAr: j['name_ar'] as String,
        nameTranslit: j['name_translit'] as String,
        examples: [for (final e in j['examples'] as List) ExampleWord.fromJson(e as Map<String, dynamic>)],
        review: Review.fromJson(j['review'] as Map<String, dynamic>?),
      );
}

List<ArabicLetter> parseLetters(String json) {
  final list = [
    for (final e in (jsonDecode(json) as Map<String, dynamic>)['letters'] as List)
      ArabicLetter.fromJson(e as Map<String, dynamic>)
  ]..sort((a, b) => a.order.compareTo(b.order));
  return list;
}

/// Overridable in tests.
final lettersAssetProvider = Provider<Future<String>>(
    (_) => rootBundle.loadString('assets/content/arabic/letters.json'));

final lettersProvider = FutureProvider<List<ArabicLetter>>((ref) async {
  return publishable(parseLetters(await ref.watch(lettersAssetProvider)));
});
