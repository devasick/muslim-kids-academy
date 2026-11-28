import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_kids_academy/core/database/app_database.dart';

import '../helpers.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = memoryDb());
  tearDown(() => db.close());

  test('profile stores trimmed nickname and treats blank as none', () async {
    final a = await db.createProfile(nickname: '  Yusuf ', avatarId: 1, ageGroup: AgeGroup.age4to6);
    final b = await db.createProfile(nickname: '   ', avatarId: 0, ageGroup: AgeGroup.age10to12);
    expect((await db.watchProfile(a).first)!.nickname, 'Yusuf');
    expect((await db.watchProfile(b).first)!.nickname, isNull);
    expect((await db.watchProfile(b).first)!.ageGroup, AgeGroup.age10to12);
  });

  test('progress upsert keeps best stars and counts completions', () async {
    final p = await db.createProfile(avatarId: 0, ageGroup: AgeGroup.age7to9);
    await db.recordProgress(
        profileId: p, contentType: 'lesson', contentId: 'pillars', status: ProgressStatus.completed, stars: 3);
    await db.recordProgress(
        profileId: p, contentType: 'lesson', contentId: 'pillars', status: ProgressStatus.completed, stars: 1);
    await db.recordProgress(
        profileId: p, contentType: 'letter', contentId: 'alif', status: ProgressStatus.inProgress, stars: 1);
    expect(await db.watchTotalStars(p).first, 4);
    expect(await db.watchCompletedCount(p).first, 1);
    expect(await db.watchCompletedCount(p, contentType: 'letter').first, 0);
    expect((await db.watchContinueItem(p).first)!.contentId, 'alif');
  });

  test('progress is per profile', () async {
    final a = await db.createProfile(avatarId: 0, ageGroup: AgeGroup.age7to9);
    final b = await db.createProfile(avatarId: 0, ageGroup: AgeGroup.age7to9);
    await db.recordProgress(
        profileId: a, contentType: 'dua', contentId: 'eat', status: ProgressStatus.completed, stars: 2);
    expect(await db.watchTotalStars(b).first, 0);
  });

  test('favorites toggle on and off', () async {
    final p = await db.createProfile(avatarId: 0, ageGroup: AgeGroup.age4to6);
    expect(await db.toggleFavorite(p, 'dua', 'sleep'), isTrue);
    expect(await db.toggleFavorite(p, 'dua', 'sleep'), isFalse);
    expect(await db.select(db.favorites).get(), isEmpty);
  });

  test('deleteAllData removes everything', () async {
    final p = await db.createProfile(avatarId: 0, ageGroup: AgeGroup.age4to6);
    await db.recordProgress(
        profileId: p, contentType: 'lesson', contentId: 'x', status: ProgressStatus.completed);
    await db.toggleFavorite(p, 'dua', 'sleep');
    await db.deleteAllData();
    expect(await db.allProfiles(), isEmpty);
    expect(await db.select(db.progressEntries).get(), isEmpty);
    expect(await db.select(db.favorites).get(), isEmpty);
  });

  test('re-opening a completed item never downgrades it', () async {
    final p = await db.createProfile(avatarId: 0, ageGroup: AgeGroup.age4to6);
    await db.recordProgress(
        profileId: p, contentType: 'letter', contentId: 'baa', status: ProgressStatus.completed, stars: 2);
    await db.recordProgress(
        profileId: p, contentType: 'letter', contentId: 'baa', status: ProgressStatus.inProgress);
    final m = await db.watchProgressOf(p, 'letter').first;
    expect(m['baa']!.status, ProgressStatus.completed);
    expect(m['baa']!.stars, 2);
  });
}
