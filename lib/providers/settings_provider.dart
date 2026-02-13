import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../database/app_database.dart';
import 'database_provider.dart';

final systemSettingsProvider = StateNotifierProvider<SystemSettingsNotifier, AsyncValue<SystemSetting?>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SystemSettingsNotifier(db);
});

class SystemSettingsNotifier extends StateNotifier<AsyncValue<SystemSetting?>> {
  final AppDatabase _db;

  SystemSettingsNotifier(this._db) : super(const AsyncValue.loading()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final settings = await (_db.select(_db.systemSettings)..where((t) => t.id.equals(1))).getSingleOrNull();
      state = AsyncValue.data(settings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateChurchName(String name) async {
    final now = DateTime.now();
    final companion = SystemSettingsCompanion(
      id: const Value(1),
      churchName: Value(name),
      isSetupCompleted: const Value(true),
      updatedAt: Value(now),
      createdAt: state.value == null ? Value(now) : const Value.absent(),
    );

    await _db.into(_db.systemSettings).insertOnConflictUpdate(companion);
    await _loadSettings();
  }

  Future<void> completeSetup(String churchName) async {
    await updateChurchName(churchName);
    // 初回セットアップ時のみデフォルトデータを投入
    await _db.seedInitialDefaults();
  }
}

// Helper to check if setup is needed
final isSetupRequiredProvider = Provider<bool>((ref) {
  final settingsAsync = ref.watch(systemSettingsProvider);
  return settingsAsync.when(
    data: (settings) => settings == null || !settings.isSetupCompleted,
    loading: () => true,
    error: (_, __) => false,
  );
});

// Helper for church name
final churchNameProvider = Provider<String>((ref) {
  final settingsAsync = ref.watch(systemSettingsProvider);
  return settingsAsync.when(
    data: (settings) => settings?.churchName ?? 'Shepherd',
    loading: () => 'Shepherd',
    error: (_, __) => 'Shepherd',
  );
});
