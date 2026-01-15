import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import 'meeting_type_provider.dart'; // for masterRepositoryProvider

/// アクティブなカテゴリーをストリームで提供
final activeCategoriesProvider = StreamProvider<List<CustomCategory>>((ref) {
  final repository = ref.watch(masterRepositoryProvider);
  return repository.watchActiveCategories();
});

/// 非アクティブなカテゴリーをストリームで提供
final inactiveCategoriesProvider = StreamProvider<List<CustomCategory>>((ref) {
  final repository = ref.watch(masterRepositoryProvider);
  return repository.watchInactiveCategories();
});

/// アクティブなカテゴリーを取得 (Future)
final activeCategoriesFutureProvider = FutureProvider<List<CustomCategory>>((ref) {
  return ref.watch(masterRepositoryProvider).watchActiveCategories().first;
});

/// アクティブな所属グループをストリームで提供
final activeMinistryGroupsProvider = StreamProvider<List<CustomMinistryGroup>>((ref) {
  final repository = ref.watch(masterRepositoryProvider);
  return repository.watchActiveMinistryGroups();
});

/// 非アクティブな所属グループをストリームで提供
final inactiveMinistryGroupsProvider = StreamProvider<List<CustomMinistryGroup>>((ref) {
  final repository = ref.watch(masterRepositoryProvider);
  return repository.watchInactiveMinistryGroups();
});

/// アクティブな所属グループを取得 (Future)
final activeMinistryGroupsFutureProvider = FutureProvider<List<CustomMinistryGroup>>((ref) {
  return ref.watch(masterRepositoryProvider).watchActiveMinistryGroups().first;
});
