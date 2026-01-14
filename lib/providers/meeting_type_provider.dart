import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import 'member_provider.dart'; // for databaseProvider

/// 全アクティブ集会種別をストリームで提供
final activeMeetingTypesProvider = StreamProvider<List<MeetingType>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchAllActiveMeetingTypes();
});

/// 全アクティブ集会種別を取得 (Future)
final activeMeetingTypesFutureProvider = FutureProvider<List<MeetingType>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getAllActiveMeetingTypes();
});

/// 非アクティブ（削除済み）集会種別をストリームで提供
final inactiveMeetingTypesProvider = StreamProvider<List<MeetingType>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchInactiveMeetingTypes();
});
