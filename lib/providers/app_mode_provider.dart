import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_mode.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize this provider in main()');
});

class AppModeNotifier extends StateNotifier<AppMode> {
  final SharedPreferences _prefs;
  static const _key = 'app_mode';

  AppModeNotifier(this._prefs) : super(_loadMode(_prefs));

  static AppMode _loadMode(SharedPreferences prefs) {
    final modeStr = prefs.getString(_key);
    if (modeStr == null) return AppMode.standaloneLocal;
    return AppMode.values.firstWhere(
      (m) => m.name == modeStr,
      orElse: () => AppMode.standaloneLocal,
    );
  }

  Future<void> setMode(AppMode mode) async {
    await _prefs.setString(_key, mode.name);
    state = mode;
  }
}

final appModeProvider = StateNotifierProvider<AppModeNotifier, AppMode>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AppModeNotifier(prefs);
});
