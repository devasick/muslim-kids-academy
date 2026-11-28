import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/content/provenance.dart';

class AllahName implements Reviewable {
  const AllahName({
    required this.n,
    required this.name,
    required this.translit,
    required this.meaningEn,
    required this.quranRefs,
    required this.review,
  });
  final int n;
  final String name;
  final String translit;
  final String meaningEn;

  /// Verse references checked automatically against the Quran text.
  final List<String> quranRefs;
  @override
  final Review review;

  factory AllahName.fromJson(Map<String, dynamic> j) => AllahName(
    n: j['n'] as int,
    name: j['name'] as String,
    translit: j['translit'] as String,
    meaningEn: j['meaning_en'] as String,
    quranRefs: [for (final r in j['quran_refs'] as List) r as String],
    review: Review.fromJson(j['review'] as Map<String, dynamic>?),
  );
}

List<AllahName> parseNames(String json, {bool? release}) {
  final all = [
    for (final n in (jsonDecode(json) as Map<String, dynamic>)['names'] as List)
      AllahName.fromJson(n as Map<String, dynamic>),
  ];
  return release == null ? publishable(all) : publishable(all, release: release);
}

final namesAssetProvider = Provider<Future<String>>((_) => rootBundle.loadString('assets/content/names/names.json'));

final namesProvider = FutureProvider<List<AllahName>>((ref) async => parseNames(await ref.watch(namesAssetProvider)));
