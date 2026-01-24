import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/app_role.dart';

/// 認証情報のプロバイダー
final authProvider = StateNotifierProvider<AuthNotifier, AppRole>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<AppRole> {
  static const String _passKey = 'admin_password_hash';
  static const String _masterPassword = 'church-shepherd-admin';

  AuthNotifier() : super(AppRole.none);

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

    final prefs = await SharedPreferences.getInstance();
    final savedHash = prefs.getString(_passKey);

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
  void logout() {
    state = AppRole.none;
  }

  /// 管理者パスワードを変更する
  Future<void> changeAdminPassword(String newPassword) async {
    if (state != AppRole.admin) {
      throw Exception('権限がありません');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_passKey, _hashPassword(newPassword));
  }

  /// パスワードをハッシュ化（SHA-256）
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
