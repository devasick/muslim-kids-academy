import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/app_settings.dart';
import 'app_database.dart';

final activeProfileIdProvider = Provider<int?>((ref) => ref.watch(settingsProvider).activeProfileId);

final activeProfileProvider = StreamProvider<Profile?>((ref) {
  final id = ref.watch(activeProfileIdProvider);
  if (id == null) return Stream.value(null);
  return ref.watch(databaseProvider).watchProfile(id);
});

final totalStarsProvider = StreamProvider<int>((ref) {
  final id = ref.watch(activeProfileIdProvider);
  if (id == null) return Stream.value(0);
  return ref.watch(databaseProvider).watchTotalStars(id);
});

final completedLessonsProvider = StreamProvider<int>((ref) {
  final id = ref.watch(activeProfileIdProvider);
  if (id == null) return Stream.value(0);
  return ref.watch(databaseProvider).watchCompletedCount(id);
});

final continueItemProvider = StreamProvider<ProgressEntry?>((ref) {
  final id = ref.watch(activeProfileIdProvider);
  if (id == null) return Stream.value(null);
  return ref.watch(databaseProvider).watchContinueItem(id);
});

/// contentId → progress for one content type (e.g. 'letter') of the active profile.
final progressOfTypeProvider = StreamProvider.family<Map<String, ProgressEntry>, String>((ref, type) {
  final id = ref.watch(activeProfileIdProvider);
  if (id == null) return Stream.value(const {});
  return ref.watch(databaseProvider).watchProgressOf(id, type);
});

/// Favourite content ids of one type (e.g. 'dua') for the active profile.
final favoritesOfTypeProvider = StreamProvider.family<Set<String>, String>((ref, type) {
  final id = ref.watch(activeProfileIdProvider);
  if (id == null) return Stream.value(const {});
  return ref.watch(databaseProvider).watchFavoriteIds(id, type);
});
