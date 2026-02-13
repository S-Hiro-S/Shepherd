import '../../models/lock_info.dart';
import '../../models/lock_mode.dart';
import '../../models/sync_result.dart';
import '../../models/sync_status.dart';
import 'sync_service.dart';

/// ローカルのみの同期サービス（スタブ実装）
/// 
/// スタンドアロンモード用。同期機能は無効化されている。
class LocalSyncService implements SyncService {
  @override
  SyncStatus get currentStatus => SyncStatus.disabled;

  @override
  Future<bool> isAuthenticated() async => true;

  @override
  Future<void> signIn() async {
    // ローカルモードでは認証不要
  }

  @override
  Future<void> signOut() async {
    // ローカルモードでは何もしない
  }

  @override
  Future<String?> getUserEmail() async => null;

  @override
  Future<LockInfo?> getLockInfo() async => null;

  @override
  Future<void> acquireLock(LockMode mode) async {
    // ローカルモードではロック不要
  }

  @override
  Future<void> releaseLock() async {
    // ローカルモードでは何もしない
  }

  @override
  Future<void> forceReleaseLock() async {
    // ローカルモードでは何もしない
  }

  @override
  Future<SyncResult> sync() async {
    return SyncResult.upToDate();
  }

  @override
  Future<DateTime?> getRemoteLastModified() async => null;

  @override
  Future<DateTime?> getLocalLastModified() async => null;

  @override
  Future<SyncResult> forceDownload() async {
    return SyncResult.error('ローカルモードではダウンロードできません');
  }

  @override
  Future<SyncResult> forceUpload() async {
    return SyncResult.error('ローカルモードではアップロードできません');
  }

  @override
  Future<String> createBackup() async {
    throw UnsupportedError('ローカルモードではバックアップできません');
  }

  @override
  Future<void> downloadTo(String path) async {
    throw UnsupportedError('ローカルモードではダウンロードできません');
  }

  @override
  void dispose() {
    // 何もしない
  }
}
