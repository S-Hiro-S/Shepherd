import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_mode_provider.dart';
import '../config/app_config.dart';

/// デバッグモードが有効かどうかを管理するプロバイダー
final debugModeProvider = StateNotifierProvider<DebugModeNotifier, bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return DebugModeNotifier(prefs);
});

class DebugModeNotifier extends StateNotifier<bool> {
  final SharedPreferences _prefs;
  static const _key = 'debug_mode_enabled';

  DebugModeNotifier(this._prefs) : super(_prefs.getBool(_key) ?? false);

  Future<void> setDebugMode(bool enabled) async {
    await _prefs.setBool(_key, enabled);
    state = enabled;
  }
}

/// 偽装バージョンを管理するプロバイダー（偽装しない場合は null）
final fakeVersionProvider = StateNotifierProvider<FakeVersionNotifier, String?>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return FakeVersionNotifier(prefs);
});

class FakeVersionNotifier extends StateNotifier<String?> {
  final SharedPreferences _prefs;
  static const _key = 'fake_version';

  FakeVersionNotifier(this._prefs) : super(_prefs.getString(_key));

  Future<void> setFakeVersion(String? version) async {
    if (version == null) {
      await _prefs.remove(_key);
    } else {
      await _prefs.setString(_key, version);
    }
    state = version;
  }
}

/// 現在適用中の実行バージョン（偽装されていればそのバージョン、でなければ AppConfig.currentVersion）
final currentAppVersionProvider = Provider<String>((ref) {
  final isDebug = ref.watch(debugModeProvider);
  final fakeVersion = ref.watch(fakeVersionProvider);
  if (isDebug && fakeVersion != null && fakeVersion.isNotEmpty) {
    return fakeVersion;
  }
  return AppConfig.currentVersion;
});
