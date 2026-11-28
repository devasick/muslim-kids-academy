import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/content/provenance.dart';

class Verse {
  const Verse(this.n, this.text, this.translation, this.translit);
  final int n;
  final String text;
  final String translation;
  final String translit;

  factory Verse.fromJson(Map<String, dynamic> j) =>
      Verse(j['n'] as int, j['text'] as String, j['translation'] as String, j['translit'] as String);
}

class Surah implements Reviewable {
  const Surah({
    required this.number,
    required this.nameAr,
    required this.nameTranslit,
    required this.nameEn,
    required this.verses,
    required this.review,
  });
  final int number;
  final String nameAr;
  final String nameTranslit;
  final String nameEn;
  final List<Verse> verses;
  @override
  final Review review;

  /// Al-Fatihah counts the basmalah as its first verse; the others get it as a header.
  bool get bismillahHeader => number != 1 && number != 9;

  factory Surah.fromJson(Map<String, dynamic> j) => Surah(
        number: j['number'] as int,
        nameAr: j['name_ar'] as String,
        nameTranslit: j['name_translit'] as String,
        nameEn: j['name_en'] as String,
        verses: [for (final v in j['verses'] as List) Verse.fromJson(v as Map<String, dynamic>)],
        review: Review.fromJson(j['review'] as Map<String, dynamic>?),
      );
}

class QuranBook {
  const QuranBook(this.bismillah, this.surahs);
  final Verse bismillah;
  final List<Surah> surahs;
  Surah? byNumber(int n) => surahs.where((s) => s.number == n).firstOrNull;
}

QuranBook parseQuran(String json, {bool? release}) {
  final j = jsonDecode(json) as Map<String, dynamic>;
  final b = j['bismillah'] as Map<String, dynamic>;
  final all = [for (final s in j['surahs'] as List) Surah.fromJson(s as Map<String, dynamic>)];
  return QuranBook(Verse(0, b['text'] as String, b['translation'] as String, b['translit'] as String),
      release == null ? publishable(all) : publishable(all, release: release));
}

/// Eastern Arabic digits for verse-end markers.
String arabicDigits(int n) => n.toString().split('').map((d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join();

final quranAssetProvider =
    Provider<Future<String>>((_) => rootBundle.loadString('assets/content/quran/surahs.json'));

final quranProvider = FutureProvider<QuranBook>((ref) async => parseQuran(await ref.watch(quranAssetProvider)));
