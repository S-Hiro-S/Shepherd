import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import 'member_provider.dart';

/// ???????????????????????
final activeCategoriesProvider = StreamProvider<List<CustomCategory>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchActiveCategories();
});

/// ????????????????????????
final inactiveCategoriesProvider = StreamProvider<List<CustomCategory>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchInactiveCategories();
});

/// ??????????????????Future?
final activeCategoriesFutureProvider = FutureProvider<List<CustomCategory>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getActiveCategories();
});

/// ?????????????????????
final activeMinistryGroupsProvider = StreamProvider<List<CustomMinistryGroup>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchActiveMinistryGroups();
});

/// ??????????????????????
final inactiveMinistryGroupsProvider = StreamProvider<List<CustomMinistryGroup>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchInactiveMinistryGroups();
});

/// ????????????????Future?
final activeMinistryGroupsFutureProvider = FutureProvider<List<CustomMinistryGroup>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getActiveMinistryGroups();
});
