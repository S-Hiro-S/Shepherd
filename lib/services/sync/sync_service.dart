import '../../models/lock_info.dart';
import '../../models/lock_mode.dart';
import '../../models/sync_result.dart';
import '../../models/sync_status.dart';

/// 同期サービスの抽象インターフェース
/// 
/// Google Drive同期やSupabase同期など、異なるバックエンドを
/// 統一したインターフェースで扱えるようにする。
abstract class SyncService {
  /// 現在の同期ステータス
  SyncStatus get currentStatus;
  
  /// 認証済みかどうか
  Future<bool> isAuthenticated();
  
  /// サインイン（認証フロー開始）
  Future<void> signIn();
  
  /// サインアウト
  Future<void> signOut();

  /// ログイン中のユーザーのメールアドレスを取得
  Future<String?> getUserEmail();
  
  /// 現在のロック情報を取得
  /// 
  /// ロックがない場合はnullを返す
  Future<LockInfo?> getLockInfo();
  
  /// ロックを取得
  /// 
  /// [mode] 編集モードか閲覧モードか
  /// 既に他のデバイスが編集ロックを持っている場合は例外をスロー
  Future<void> acquireLock(LockMode mode);
  
  /// ロックを解放
  Future<void> releaseLock();
  
  /// ロックを強制的に解放
  Future<void> forceReleaseLock();
  
  /// 同期を実行
  /// 
  /// ローカルDBとリモートDBを比較し、必要に応じて
  /// アップロードまたはダウンロードを行う。
  Future<SyncResult> sync();
  
  /// リモートの最終更新日時を取得
  /// 
  /// リモートにファイルがない場合はnullを返す
  Future<DateTime?> getRemoteLastModified();
  
  /// ローカルの最終更新日時を取得
  Future<DateTime?> getLocalLastModified();
  
  /// 強制的にリモートからダウンロード（ローカルを上書き）
  Future<SyncResult> forceDownload();
  
  /// 強制的にリモートにアップロード（リモートを上書き）
  Future<SyncResult> forceUpload();
  
  /// バックアップを作成
  /// 
  /// コンフリクト解決時などに使用
  Future<String> createBackup();

  /// リモートファイルを指定したパスにダウンロードする
  /// 
  /// データ差異比較時の一時ダウンロードなどに使用
  Future<void> downloadTo(String path);
  
  /// サービスを破棄
  void dispose();
}
