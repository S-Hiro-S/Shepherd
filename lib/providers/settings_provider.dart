import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../database/app_database.dart';
import 'database_provider.dart';
import '../models/attendance_method.dart';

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

  Future<void> updateAttendanceMethodSettings({
    required String inPersonLabel,
    required String youtubeLabel,
    required String meetLabel,
    required bool isYoutubeEnabled,
    required bool isMeetEnabled,
  }) async {
    final now = DateTime.now();
    final companion = SystemSettingsCompanion(
      id: const Value(1),
      inPersonLabel: Value(inPersonLabel),
      youtubeLabel: Value(youtubeLabel),
      meetLabel: Value(meetLabel),
      isYoutubeEnabled: Value(isYoutubeEnabled),
      isMeetEnabled: Value(isMeetEnabled),
      updatedAt: Value(now),
      createdAt: state.value == null ? Value(now) : const Value.absent(),
    );
    await _db.into(_db.systemSettings).insertOnConflictUpdate(companion);
    await _loadSettings();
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

// Helper for inPersonLabel
final inPersonLabelProvider = Provider<String>((ref) {
  final settingsAsync = ref.watch(systemSettingsProvider);
  return settingsAsync.when(
    data: (settings) => settings?.inPersonLabel ?? '会堂',
    loading: () => '会堂',
    error: (_, __) => '会堂',
  );
});

// Helper for youtubeLabel
final youtubeLabelProvider = Provider<String>((ref) {
  final settingsAsync = ref.watch(systemSettingsProvider);
  return settingsAsync.when(
    data: (settings) => settings?.youtubeLabel ?? 'YouTube',
    loading: () => 'YouTube',
    error: (_, __) => 'YouTube',
  );
});

// Helper for meetLabel
final meetLabelProvider = Provider<String>((ref) {
  final settingsAsync = ref.watch(systemSettingsProvider);
  return settingsAsync.when(
    data: (settings) => settings?.meetLabel ?? 'Meet',
    loading: () => 'Meet',
    error: (_, __) => 'Meet',
  );
});

// Helper for isYoutubeEnabled
final isYoutubeEnabledProvider = Provider<bool>((ref) {
  final settingsAsync = ref.watch(systemSettingsProvider);
  return settingsAsync.when(
    data: (settings) => settings?.isYoutubeEnabled ?? true,
    loading: () => true,
    error: (_, __) => true,
  );
});

// Helper for isMeetEnabled
final isMeetEnabledProvider = Provider<bool>((ref) {
  final settingsAsync = ref.watch(systemSettingsProvider);
  return settingsAsync.when(
    data: (settings) => settings?.isMeetEnabled ?? true,
    loading: () => true,
    error: (_, __) => true,
  );
});

// Helper for AttendanceMethod custom labels
final attendanceMethodLabelProvider = Provider.family<String, AttendanceMethod?>((ref, method) {
  if (method == null) return '出席';
  switch (method) {
    case AttendanceMethod.inPerson:
      return ref.watch(inPersonLabelProvider);
    case AttendanceMethod.youtube:
      return ref.watch(youtubeLabelProvider);
    case AttendanceMethod.meet:
      return ref.watch(meetLabelProvider);
  }
});
