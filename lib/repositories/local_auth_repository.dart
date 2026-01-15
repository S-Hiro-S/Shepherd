import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_user.dart';
import './auth_repository.dart';

class LocalAuthRepository implements AuthRepository {
  final SharedPreferences _prefs;
  static const _userKey = 'local_auth_user';
  static const _installDateKey = 'install_date';
  static const _isLicensedKey = 'is_licensed';

  LocalAuthRepository(this._prefs) {
    _initInstallDate();
  }

  void _initInstallDate() {
    if (!_prefs.containsKey(_installDateKey)) {
      _prefs.setString(_installDateKey, DateTime.now().toIso8601String());
    }
  }

  @override
  Future<AuthUser?> signIn(String username, String password) async {
    // スタンドアロン用テストユーザー
    if (username == 'test' && password == 'test123') {
      final user = AuthUser(
        id: 0,
        username: 'test',
        nickname: 'テストユーザー',
        email: 'test@local.example.com',
        role: UserRole.admin, // テストユーザーは管理者権限
        token: 'local-test-token',
      );
      
      await _prefs.setString(_userKey, json.encode(user.toJson()));
      return user;
    }
    
    throw Exception('ユーザーIDまたはパスワードが正しくありません');
  }

  @override
  Future<void> signOut() async {
    await _prefs.remove(_userKey);
  }

  @override
  Future<AuthUser?> getCurrentUser() async {
    final userStr = _prefs.getString(_userKey);
    if (userStr != null) {
      final userJson = json.decode(userStr);
      return AuthUser.fromJson(userJson, 'local-test-token');
    }
    return null;
  }

  @override
  Future<bool> isTokenValid(String token) async {
    return token == 'local-test-token';
  }

  // ライセンス関連のヘルパー
  bool isTrialExpired() {
    if (_prefs.getBool(_isLicensedKey) == true) return false;
    
    final installDateStr = _prefs.getString(_installDateKey);
    if (installDateStr != null) {
      final installDate = DateTime.parse(installDateStr);
      final diff = DateTime.now().difference(installDate).inDays;
      return diff > 30; // 30日間試用
    }
    return false;
  }

  Future<void> activateLicense(String code) async {
    // シンプルな「裏パスワード」チェック
    if (code == 'SHEPHERD-2026-UNLOCK') {
      await _prefs.setBool(_isLicensedKey, true);
    } else {
      throw Exception('無効なライセンスコードです');
    }
  }
}
