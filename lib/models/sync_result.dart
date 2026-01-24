import 'sync_status.dart';

/// 同期結果を表すクラス
class SyncResult {
  /// 同期後のステータス
  final SyncStatus status;
  
  /// メッセージ
  final String? message;
  
  /// 同期されたレコード数
  final int? recordCount;
  
  /// 同期完了日時
  final DateTime completedAt;
  
  /// コンフリクト時の日時（ローカル）
  final DateTime? localModifiedAt;
  
  /// コンフリクト時の日時（リモート）
  final DateTime? remoteModifiedAt;

  SyncResult({
    required this.status,
    this.message,
    this.recordCount,
    DateTime? completedAt,
    this.localModifiedAt,
    this.remoteModifiedAt,
  }) : completedAt = completedAt ?? DateTime.now();

  /// 成功した同期結果を生成
  factory SyncResult.success({String? message, int? recordCount}) {
    return SyncResult(
      status: SyncStatus.synced,
      message: message,
      recordCount: recordCount,
    );
  }

  /// エラーの同期結果を生成
  factory SyncResult.error(String message) {
    return SyncResult(
      status: SyncStatus.error,
      message: message,
    );
  }

  /// コンフリクトの同期結果を生成
  factory SyncResult.conflict({
    String? message,
    DateTime? localModifiedAt,
    DateTime? remoteModifiedAt,
  }) {
    return SyncResult(
      status: SyncStatus.conflict,
      message: message,
      localModifiedAt: localModifiedAt,
      remoteModifiedAt: remoteModifiedAt,
    );
  }
  
  /// 同期が必要ない場合の結果
  factory SyncResult.upToDate({String? message}) {
    return SyncResult(
      status: SyncStatus.synced,
      message: message ?? '既に最新の状態です',
    );
  }
  
  bool get isSuccess => status == SyncStatus.synced;
  bool get isError => status == SyncStatus.error;
  bool get isConflict => status == SyncStatus.conflict;

  /// エラーメッセージ（互換性のため）
  String? get errorMessage => status == SyncStatus.error ? message : null;
}
