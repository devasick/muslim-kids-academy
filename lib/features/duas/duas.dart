import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/content/provenance.dart';

class DuaCategory {
  const DuaCategory(this.id, this.en, this.ar);
  final String id;
  final String en;
  final String ar;
}

class Dua implements Reviewable {
  const Dua({
    required this.id,
    required this.cat,
    required this.arabic,
    required this.english,
    required this.translit,
    required this.titleEn,
    required this.titleAr,
    required this.whenEn,
    required this.whenAr,
    required this.count,
    required this.quranic,
    required this.source,
    this.sourceAr,
    this.sourceEn,
    required this.review,
    this.audio,
    this.audioSource,
  });
  final String id;
  final String cat;
  final String arabic;
  final String english;
  final String translit;
  final String titleEn;
  final String titleAr;
  final String whenEn;
  final String whenAr;
  final int count;
  final bool quranic;
  final SourceRef source;

  /// The full passage, where the source prints more than the words to say.
  final String? sourceAr;
  final String? sourceEn;

  /// Asset path (below `assets/`) of the reading of this dua, if there is one.
  final String? audio;
  final SourceRef? audioSource;
  @override
  final Review review;

  factory Dua.fromJson(Map<String, dynamic> j) => Dua(
        id: j['id'] as String,
        cat: j['cat'] as String,
        arabic: j['arabic'] as String,
        english: j['english'] as String,
        translit: j['translit'] as String,
        titleEn: j['title_en'] as String,
        titleAr: j['title_ar'] as String,
        whenEn: j['when_en'] as String,
        whenAr: j['when_ar'] as String,
        count: j['count'] as int? ?? 1,
        quranic: j['quranic'] as bool? ?? false,
        source: SourceRef.fromJson(j['source'] as Map<String, dynamic>),
        sourceAr: (j['source_text'] as Map?)?['ar'] as String?,
        sourceEn: (j['source_text'] as Map?)?['en'] as String?,
        review: Review.fromJson(j['review'] as Map<String, dynamic>?),
        audio: j['audio'] as String?,
        audioSource: j['audio_source'] == null ? null : SourceRef.fromJson(j['audio_source'] as Map<String, dynamic>),
      );
}

class DuaBook {
  const DuaBook(this.categories, this.duas);
  final List<DuaCategory> categories;
  final List<Dua> duas;

  Dua? byId(String id) => duas.where((d) => d.id == id).firstOrNull;
  List<Dua> inCategory(String cat) => duas.where((d) => d.cat == cat).toList();
}

DuaBook parseDuas(String json, {bool? release}) {
  final j = jsonDecode(json) as Map<String, dynamic>;
  final all = [for (final d in j['duas'] as List) Dua.fromJson(d as Map<String, dynamic>)];
  final duas = release == null ? publishable(all) : publishable(all, release: release);
  final cats = [
    for (final c in j['categories'] as List)
      DuaCategory(c['id'] as String, c['en'] as String, c['ar'] as String),
  ].where((c) => duas.any((d) => d.cat == c.id)).toList();
  return DuaBook(cats, duas);
}

/// Overridable in tests.
final duasAssetProvider =
    Provider<Future<String>>((_) => rootBundle.loadString('assets/content/duas/duas.json'));

final duasProvider = FutureProvider<DuaBook>((ref) async => parseDuas(await ref.watch(duasAssetProvider)));
