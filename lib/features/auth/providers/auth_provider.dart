import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../repositories/auth_repository.dart';
import '../../../repositories/wordpress_auth_repository.dart';
import '../../../repositories/local_auth_repository.dart';
import '../../../models/auth_user.dart';
import '../../../models/app_mode.dart';
import '../../../providers/app_mode_provider.dart';

// リポジトリプロバイダー
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final mode = ref.watch(appModeProvider);
  final prefs = ref.watch(sharedPreferencesProvider);

  switch (mode) {
    case AppMode.unconfigured:
    case AppMode.standaloneLocal:
    case AppMode.googleDriveSync:
      return LocalAuthRepository(prefs);
    case AppMode.cloudSync:
      // 後で実際のWordPress URLに差し替え
      return WordPressAuthRepository('https://your-church-site.com/wp-json/shepherd/v1', prefs);
  }
});

// 現在のログインユーザーを管理するNotifier
class AuthNotifier extends StateNotifier<AsyncValue<AuthUser?>> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AsyncValue.loading()) {
    _init();
  }

  Future<void> _init() async {
    try {
      final user = await _repository.getCurrentUser();
      if (user != null) {
        final isValid = await _repository.isTokenValid(user.token);
        if (isValid) {
          state = AsyncValue.data(user);
          return;
        }
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> signIn(String username, String password) async {
    state = const AsyncValue.loading();
    try {
      final user = await _repository.signIn(username, password);
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    try {
      await _repository.signOut();
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AsyncValue<AuthUser?>>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});

// 派生プロバイダー
final currentUserProvider = Provider<AuthUser?>((ref) {
  return ref.watch(authNotifierProvider).value;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider) != null;
});

final userRoleProvider = Provider<UserRole?>((ref) {
  return ref.watch(currentUserProvider)?.role;
});
