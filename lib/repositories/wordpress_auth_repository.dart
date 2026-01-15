import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_user.dart';
import './auth_repository.dart';

class WordPressAuthRepository implements AuthRepository {
  final String _baseUrl; // e.g., 'https://your-wordpress-site.com/wp-json/shepherd/v1'
  final SharedPreferences _prefs;
  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  WordPressAuthRepository(this._baseUrl, this._prefs);

  @override
  Future<AuthUser?> signIn(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        body: {
          'username': username,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final token = data['token'] as String;
        final user = AuthUser.fromJson(data['user'], token);
        
        await _prefs.setString(_tokenKey, token);
        await _prefs.setString(_userKey, json.encode(user.toJson()));
        
        return user;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'ログインに失敗しました');
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userKey);
  }

  @override
  Future<AuthUser?> getCurrentUser() async {
    final userStr = _prefs.getString(_userKey);
    final token = _prefs.getString(_tokenKey);
    
    if (userStr != null && token != null) {
      final userJson = json.decode(userStr);
      return AuthUser.fromJson(userJson, token);
    }
    return null;
  }

  @override
  Future<bool> isTokenValid(String token) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/validate'),
        body: {'token': token},
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['valid'] == true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
