import 'package:flutter/foundation.dart';

enum ReviewStatus { draft, inReview, approved }

/// Where a piece of content comes from (book + number, Quran surah:ayah, URL…).
class SourceRef {
  const SourceRef({required this.type, required this.title, this.ref, this.url, this.credit});
  final String type;
  final String title;
  final String? ref;
  final String? url;

  /// Attribution line the publisher asked for, shown word-for-word.
  final String? credit;

  factory SourceRef.fromJson(Map<String, dynamic> j) => SourceRef(
      type: j['type'] as String, title: j['title'] as String, ref: j['ref'] as String?, url: j['url'] as String?, credit: j['credit'] as String?);

  /// The publisher's line, then the page it came from.
  String get creditLines => [credit, url].nonNulls.join('\n');
}

class Review {
  const Review({this.status = ReviewStatus.draft, this.reviewer, this.date, this.notes});
  final ReviewStatus status;
  final String? reviewer;
  final String? date;
  final String? notes;

  bool get approved => status == ReviewStatus.approved;

  factory Review.fromJson(Map<String, dynamic>? j) => j == null
      ? const Review()
      : Review(
          status: ReviewStatus.values.byName(j['status'] as String? ?? 'draft'),
          reviewer: j['reviewer'] as String?,
          date: j['date'] as String?,
          notes: j['notes'] as String?,
        );
}

abstract interface class Reviewable {
  Review get review;
}

/// Internal-testing builds only: `flutter build appbundle --dart-define=SHOW_DRAFTS=true`.
/// Never use it for a production upload.
const kShowDrafts = bool.fromEnvironment('SHOW_DRAFTS');

/// What the public gets. `--dart-define=PUBLIC_PREVIEW=true` shows the same thing in debug and tests.
const kPublicBuild = (kReleaseMode && !kShowDrafts) || bool.fromEnvironment('PUBLIC_PREVIEW');

/// Release builds only ever see approved content; debug and internal-test builds see drafts
/// (marked with a DRAFT ribbon in the UI).
List<T> publishable<T extends Reviewable>(Iterable<T> items, {bool release = kPublicBuild}) =>
    release ? items.where((i) => i.review.approved).toList() : items.toList();
