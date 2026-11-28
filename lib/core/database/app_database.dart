import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'app_database.g.dart';

enum AgeGroup { age4to6, age7to9, age10to12 }

enum ProgressStatus { notStarted, inProgress, completed }

/// Local child profile. Deliberately holds no real name, email, photo or birth date.
class Profiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nickname => text().nullable().withLength(max: 20)();
  IntColumn get avatarId => integer().withDefault(const Constant(0))();
  IntColumn get ageGroup => intEnum<AgeGroup>()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// One row per (profile, content item). contentType e.g. 'lesson', 'letter', 'dua', 'surah'.
class ProgressEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get profileId => integer().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get contentType => text()();
  TextColumn get contentId => text()();
  IntColumn get status => intEnum<ProgressStatus>()();
  IntColumn get stars => integer().withDefault(const Constant(0))();
  IntColumn get score => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
        {profileId, contentType, contentId},
      ];
}

class Favorites extends Table {
  IntColumn get profileId => integer().references(Profiles, #id, onDelete: KeyAction.cascade)();
  TextColumn get contentType => text()();
  TextColumn get contentId => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {profileId, contentType, contentId};
}

@DriftDatabase(tables: [Profiles, ProgressEntries, Favorites])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);
  AppDatabase.defaults() : super(driftDatabase(name: 'mka'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        beforeOpen: (_) async => customStatement('PRAGMA foreign_keys = ON'),
        // Future schema bumps: add `onUpgrade` steps here, never drop user progress.
      );

  // Profiles
  Future<int> createProfile({String? nickname, required int avatarId, required AgeGroup ageGroup}) {
    final nick = nickname?.trim();
    return into(profiles).insert(ProfilesCompanion.insert(
      nickname: Value(nick == null || nick.isEmpty ? null : nick),
      avatarId: Value(avatarId),
      ageGroup: ageGroup,
    ));
  }

  Stream<Profile?> watchProfile(int id) =>
      (select(profiles)..where((p) => p.id.equals(id))).watchSingleOrNull();

  Future<List<Profile>> allProfiles() => select(profiles).get();

  // Progress
  Future<void> recordProgress({
    required int profileId,
    required String contentType,
    required String contentId,
    required ProgressStatus status,
    int stars = 0,
    int? score,
  }) =>
      into(progressEntries).insert(
        ProgressEntriesCompanion.insert(
          profileId: profileId,
          contentType: contentType,
          contentId: contentId,
          status: status,
          stars: Value(stars),
          score: Value(score),
          updatedAt: Value(DateTime.now()),
        ),
        onConflict: DoUpdate.withExcluded(
          (old, ex) => ProgressEntriesCompanion.custom(
            // Never downgrade (e.g. re-opening a completed lesson keeps it completed).
            status: old.status.isBiggerThan(ex.status).caseMatch<int>(
                when: {const Constant(true): old.status}, orElse: ex.status),
            // Never lose stars already earned on a replay.
            stars: old.stars.isBiggerThan(ex.stars).caseMatch<int>(
                when: {const Constant(true): old.stars}, orElse: ex.stars),
            score: ex.score,
            updatedAt: ex.updatedAt,
          ),
          target: [progressEntries.profileId, progressEntries.contentType, progressEntries.contentId],
        ),
      );

  Stream<int> watchTotalStars(int profileId) {
    final sum = progressEntries.stars.sum();
    return (selectOnly(progressEntries)
          ..addColumns([sum])
          ..where(progressEntries.profileId.equals(profileId)))
        .map((r) => r.read(sum) ?? 0)
        .watchSingle();
  }

  Stream<int> watchCompletedCount(int profileId, {String? contentType}) {
    final count = progressEntries.id.count();
    final q = selectOnly(progressEntries)
      ..addColumns([count])
      ..where(progressEntries.profileId.equals(profileId) &
          progressEntries.status.equalsValue(ProgressStatus.completed));
    if (contentType != null) q.where(progressEntries.contentType.equals(contentType));
    return q.map((r) => r.read(count) ?? 0).watchSingle();
  }

  /// Most recently touched in-progress item, for "Continue learning".
  Stream<ProgressEntry?> watchContinueItem(int profileId) => (select(progressEntries)
        ..where((e) =>
            e.profileId.equals(profileId) & e.status.equalsValue(ProgressStatus.inProgress))
        ..orderBy([(e) => OrderingTerm.desc(e.updatedAt)])
        ..limit(1))
      .watchSingleOrNull();

  Stream<Map<String, ProgressEntry>> watchProgressOf(int profileId, String contentType) =>
      (select(progressEntries)
            ..where((e) => e.profileId.equals(profileId) & e.contentType.equals(contentType)))
          .watch()
          .map((rows) => {for (final r in rows) r.contentId: r});

  // Favorites
  Future<bool> toggleFavorite(int profileId, String contentType, String contentId) async {
    final where = favorites.profileId.equals(profileId) &
        favorites.contentType.equals(contentType) &
        favorites.contentId.equals(contentId);
    final removed = await (delete(favorites)..where((_) => where)).go();
    if (removed > 0) return false;
    await into(favorites).insert(FavoritesCompanion.insert(
        profileId: profileId, contentType: contentType, contentId: contentId));
    return true;
  }

  Stream<Set<String>> watchFavoriteIds(int profileId, String contentType) => (select(favorites)
        ..where((f) => f.profileId.equals(profileId) & f.contentType.equals(contentType)))
      .watch()
      .map((rows) => {for (final r in rows) r.contentId});

  /// Parents Area: wipe everything stored on device.
  Future<void> deleteAllData() => transaction(() async {
        await delete(favorites).go();
        await delete(progressEntries).go();
        await delete(profiles).go();
      });
}

/// Overridden in main() and tests.
final databaseProvider = Provider<AppDatabase>((_) => throw UnimplementedError());
