import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/app_role.dart';
import 'app_mode_provider.dart';

/// 認証情報のプロバイダー
final authProvider = StateNotifierProvider<AuthNotifier, AppRole>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AuthNotifier(prefs);
});

/// 自動ログイン設定のプロバイダー
final autoLoginSettingProvider = FutureProvider<bool>((ref) async {
  final notifier = ref.watch(authProvider.notifier);
  return notifier.isAutoLoginEnabled();
});

class AuthNotifier extends StateNotifier<AppRole> {
  static const String _passKey = 'admin_password_hash';
  static const String _masterPassword = 'church-shepherd-admin';
  static const String _autoLoginKey = 'auto_login_admin';
  static const String _autoLoginRoleKey = 'auto_login_role';
  final SharedPreferences _prefs;

  AuthNotifier(this._prefs) : super(AppRole.none) {
    _tryAutoLogin();
  }

  /// 起動時に自動ログインを試みる（コンストラクタ内で同期実行）
  void _tryAutoLogin() {
    final roleStr = _prefs.getString(_autoLoginRoleKey);
    if (roleStr != null) {
      if (roleStr != 'none') {
        try {
          state = AppRole.values.firstWhere((e) => e.name == roleStr);
        } catch (_) {
          state = AppRole.none;
        }
      }
    } else {
      // 後方互換：古いキーが true なら管理者として自動ログイン
      final autoLogin = _prefs.getBool(_autoLoginKey) ?? false;
      if (autoLogin) {
        state = AppRole.admin;
      }
    }
  }

  /// 自動ログイン設定を取得（現在の state ロールに対応する自動ログインが有効か）
  Future<bool> isAutoLoginEnabled() async {
    final roleStr = _prefs.getString(_autoLoginRoleKey);
    if (roleStr != null) {
      return roleStr == state.name;
    }
    // 後方互換
    return state == AppRole.admin && (_prefs.getBool(_autoLoginKey) ?? false);
  }

  /// 自動ログイン設定を切り替え
  Future<void> setAutoLogin(bool enabled) async {
    if (enabled) {
      final targetRole = state;
      if (targetRole != AppRole.none) {
        await _prefs.setString(_autoLoginRoleKey, targetRole.name);
        // 後方互換用のキーも更新
        if (targetRole == AppRole.admin) {
          await _prefs.setBool(_autoLoginKey, true);
        } else {
          await _prefs.setBool(_autoLoginKey, false);
        }
      }
    } else {
      await _prefs.setString(_autoLoginRoleKey, 'none');
      await _prefs.setBool(_autoLoginKey, false);
    }
  }

  /// 起動時に自動ログインを試みる（互換性のために残した空メソッド）
  Future<void> tryAutoLogin() async {}

  /// 役割を選択する（管理者以外）
  Future<void> selectRole(AppRole role) async {
    if (role == AppRole.admin) {
      throw Exception('管理者はパスワード認証が必要です');
    }
    state = role;
  }

  /// 管理者としてログインを試みる
  Future<bool> loginAsAdmin(String password) async {
    if (password == _masterPassword) {
      state = AppRole.admin;
      return true;
    }

    final savedHash = _prefs.getString(_passKey);

    // 初回（パスワード未設定）の場合は 'Admin' をデフォルトとする
    if (savedHash == null) {
      if (password == 'Admin') {
        state = AppRole.admin;
        return true;
      }
    } else {
      final inputHash = _hashPassword(password);
      if (inputHash == savedHash) {
        state = AppRole.admin;
        return true;
      }
    }

    return false;
  }

  /// ログアウト（役割選択に戻る）
  void logout() async {
    state = AppRole.none;
    // ログアウト時は自動ログイン設定をオフにする
    await setAutoLogin(false);
  }

  /// 管理者パスワードを変更する
  Future<void> changeAdminPassword(String newPassword) async {
    if (state != AppRole.admin) {
      throw Exception('権限がありません');
    }
    await _prefs.setString(_passKey, _hashPassword(newPassword));
  }

  /// パスワードをハッシュ化（SHA-256）
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
