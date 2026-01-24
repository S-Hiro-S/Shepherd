import 'lock_mode.dart';

/// 編集ロック情報を表すクラス
class LockInfo {
  /// ロックを取得したデバイスのID
  final String deviceId;
  
  /// ロックを取得したデバイスの名前（表示用）
  final String deviceName;
  
  /// ロックのモード
  final LockMode mode;
  
  /// ロック取得日時
  final DateTime lockedAt;
  
  /// ロック期限日時（編集モードの場合のみ有効）
  final DateTime? expiresAt;

  LockInfo({
    required this.deviceId,
    required this.deviceName,
    required this.mode,
    required this.lockedAt,
    this.expiresAt,
  });

  /// ロックが期限切れかどうか
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }
  
  /// 自分のデバイスのロックかどうか
  bool isOwnLock(String myDeviceId) => deviceId == myDeviceId;

  /// JSONからの生成
  factory LockInfo.fromJson(Map<String, dynamic> json) {
    return LockInfo(
      deviceId: json['deviceId'] as String,
      deviceName: json['deviceName'] as String,
      mode: LockMode.values.firstWhere(
        (m) => m.name == json['mode'],
        orElse: () => LockMode.view,
      ),
      lockedAt: DateTime.parse(json['lockedAt'] as String),
      expiresAt: json['expiresAt'] != null 
          ? DateTime.parse(json['expiresAt'] as String) 
          : null,
    );
  }

  /// JSONへの変換
  Map<String, dynamic> toJson() {
    return {
      'deviceId': deviceId,
      'deviceName': deviceName,
      'mode': mode.name,
      'lockedAt': lockedAt.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
    };
  }
}
