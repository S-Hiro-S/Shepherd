/// 同期状態を表すenum
enum SyncStatus {
  /// 同期が無効（スタンドアロンモード）
  disabled,
  
  /// 未認証
  notAuthenticated,
  
  /// 同期中
  syncing,
  
  /// 同期完了（最新）
  synced,
  
  /// ローカルに未同期の変更あり
  pendingUpload,
  
  /// リモートに新しいデータあり
  pendingDownload,
  
  /// コンフリクト発生
  conflict,
  
  /// エラー
  error,
}

extension SyncStatusExtension on SyncStatus {
  String get label {
    switch (this) {
      case SyncStatus.disabled:
        return '同期無効';
      case SyncStatus.notAuthenticated:
        return '未認証';
      case SyncStatus.syncing:
        return '同期中...';
      case SyncStatus.synced:
        return '同期済み';
      case SyncStatus.pendingUpload:
        return 'アップロード待ち';
      case SyncStatus.pendingDownload:
        return 'ダウンロード待ち';
      case SyncStatus.conflict:
        return 'コンフリクト';
      case SyncStatus.error:
        return 'エラー';
    }
  }
  
  bool get isOk => this == SyncStatus.synced || this == SyncStatus.disabled;
}
