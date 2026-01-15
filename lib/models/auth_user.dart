enum UserRole {
  admin,
  user;

  String get label {
    switch (this) {
      case UserRole.admin:
        return '管理者';
      case UserRole.user:
        return '一般ユーザー';
    }
  }
}

class AuthUser {
  final int id;
  final String username;
  final String nickname;
  final String email;
  final UserRole role;
  final String token;

  AuthUser({
    required this.id,
    required this.username,
    required this.nickname,
    required this.email,
    required this.role,
    required this.token,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json, String token) {
    return AuthUser(
      id: json['id'],
      username: json['username'],
      nickname: json['nickname'],
      email: json['email'],
      role: json['role'] == 'admin' ? UserRole.admin : UserRole.user,
      token: token,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'nickname': nickname,
      'email': email,
      'role': role.name,
      'token': token,
    };
  }
}
