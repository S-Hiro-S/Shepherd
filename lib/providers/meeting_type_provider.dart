import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../repositories/master_repository.dart';
import 'member_provider.dart'; // for databaseProvider
import '../models/app_mode.dart';
import 'app_mode_provider.dart';

/// リポジトリプロバイダー
final masterRepositoryProvider = Provider<MasterRepository>((ref) {
  final mode = ref.watch(appModeProvider);
  final db = ref.watch(databaseProvider);

  switch (mode) {
    case AppMode.unconfigured:
    case AppMode.standaloneLocal:
    case AppMode.googleDriveSync:
      return LocalMasterRepository(db);
    case AppMode.cloudSync:
      return LocalMasterRepository(db);
  }
});

/// 全アクティブ集会種別をストリームで提供
final activeMeetingTypesProvider = StreamProvider<List<MeetingType>>((ref) {
  final repository = ref.watch(masterRepositoryProvider);
  return repository.watchActiveMeetingTypes();
});

/// 全アクティブ集会種別を取得 (Future)
final activeMeetingTypesFutureProvider = FutureProvider<List<MeetingType>>((ref) async {
  final repository = ref.watch(masterRepositoryProvider);
  return repository.getAllActiveMeetingTypes();
});

/// 非アクティブ（削除済み）集会種別をストリームで提供
final inactiveMeetingTypesProvider = StreamProvider<List<MeetingType>>((ref) {
  final repository = ref.watch(masterRepositoryProvider);
  return repository.watchInactiveMeetingTypes();
});
