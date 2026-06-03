import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;


import '../models/app_mode.dart';
import '../models/lock_info.dart';
import '../models/lock_mode.dart';
import '../models/sync_result.dart';
import '../models/sync_status.dart';
import '../models/app_role.dart';
import '../services/sync/sync_service.dart';
import '../services/sync/local_sync_service.dart';
import '../services/sync/google_drive_sync_service.dart';
import '../services/sync/db_comparison_service.dart';
import 'app_mode_provider.dart';
import 'auth_provider.dart';
import '../features/auth/providers/auth_provider.dart';
import 'database_provider.dart';
import 'stats_provider.dart';

/// デバイスIDを取得するプロバイダー（初回起動時に生成）
final deviceIdProvider = FutureProvider<String>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  var deviceId = prefs.getString('device_id');
  if (deviceId == null) {
    deviceId = const Uuid().v4();
    await prefs.setString('device_id', deviceId);
  }
  return deviceId;
});

/// デバイス名を取得するプロバイダー
final deviceNameProvider = FutureProvider<String>((ref) async {
  // プラットフォームに応じたデフォルト名を返す
  if (Platform.isWindows) {
    return 'Windows PC';
  } else if (Platform.isAndroid) {
    return 'Android デバイス';
  } else if (Platform.isIOS) {
    return 'iOS デバイス';
  } else if (Platform.isMacOS) {
    return 'Mac';
  } else if (Platform.isLinux) {
    return 'Linux PC';
  }
  return 'デバイス';
});

/// ローカルDBパスを取得するプロバイダー
final localDbPathProvider = FutureProvider<String>((ref) async {
  final appDir = await getApplicationDocumentsDirectory();
  return p.join(appDir.path, 'shepherd_db.sqlite');
});

/// 同期状態
class SyncState {
  final bool isAuthenticated;
  final SyncStatus status;
  final bool isLoading;
  final String? error;
  final DateTime? lastSyncTime;
  final LockInfo? lockInfo;
  final LockMode? currentLockMode;
  final bool isServiceReady;
  final List<dynamic> differences; // DbDifferenceのリストを保持（循環参照回避のためdynamic）
  final String? userEmail;

  SyncState({
    required this.isAuthenticated,
    required this.status,
    required this.isLoading,
    this.error,
    this.lastSyncTime,
    this.lockInfo,
    this.currentLockMode,
    this.isServiceReady = false,
    this.differences = const [],
    this.userEmail,
  });

  factory SyncState.initial() => SyncState(
    isAuthenticated: false,
    status: SyncStatus.disabled,
    isLoading: false,
    isServiceReady: false,
  );

  SyncState copyWith({
    bool? isAuthenticated,
    SyncStatus? status,
    bool? isLoading,
    String? error,
    DateTime? lastSyncTime,
    LockInfo? lockInfo,
    LockMode? currentLockMode,
    bool? isServiceReady,
    List<dynamic>? differences,
    String? userEmail,
  }) {
    return SyncState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      status: status ?? this.status,
      isLoading: isLoading ?? this.isLoading,
      error: error,  // nullを許容して上書き
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      lockInfo: lockInfo ?? this.lockInfo,
      currentLockMode: currentLockMode ?? this.currentLockMode,
      isServiceReady: isServiceReady ?? this.isServiceReady,
      differences: differences ?? this.differences,
      userEmail: userEmail ?? this.userEmail,
    );
  }

  /// 編集可能かどうか
  bool get canEdit {
    if (status == SyncStatus.disabled) return true; // ローカルモードは常に編集可能
    return currentLockMode == LockMode.edit;
  }
}

/// 同期状態を管理するNotifier
/// 
/// このNotifierは自分でサービスを管理し、Ref経由で依存関係を取得する
class SyncNotifier extends StateNotifier<SyncState> {
  final Ref _ref;
  SyncService? _service;
  AppMode? _lastMode;
  Timer? _lockCheckTimer;

  SyncNotifier(this._ref) : super(SyncState.initial()) {
    // 初期化時にサービスを準備
    _initService();
  }

  Future<void> _initService() async {
    final mode = _ref.read(appModeProvider);
    _lastMode = mode;
    
    if (mode == AppMode.standaloneLocal) {
      _service = LocalSyncService();
      state = state.copyWith(
        isServiceReady: true,
        status: SyncStatus.disabled,
      );
      return;
    }
    
    if (mode == AppMode.googleDriveSync) {
      try {
        final deviceId = await _ref.read(deviceIdProvider.future);
        final deviceName = await _ref.read(deviceNameProvider.future);
        final dbPath = await _ref.read(localDbPathProvider.future);
        final localDb = _ref.read(appDatabaseProvider);
        
        _service = GoogleDriveSyncService(
          deviceId: deviceId,
          deviceName: deviceName,
          localDbPath: dbPath,
          localDb: localDb,
        );
        state = state.copyWith(isServiceReady: true);
        
        // 認証状態を確認
        await checkAuth();
        
        // すでに認証済みなら不意の不整合を防ぐため自動同期
        if (state.isAuthenticated) {
          autoSync();
        }

        // 定期的なロック状況確認を開始
        _startLockCheckTimer();
      } catch (e) {
        state = state.copyWith(
          error: _sanitizeError(e.toString()),
          status: SyncStatus.error,
        );
      }
    }

  }

  /// ログイン・起動時の自動ワークフロー
  Future<void> autoSync([LockMode? preferredMode]) async {
    // ロールに応じてデフォルトのロックモードを決定
    final role = _ref.read(authProvider);
    final mode = preferredMode ?? 
        (role == AppRole.admin || role == AppRole.staff || role == AppRole.none 
            ? LockMode.edit 
            : LockMode.view);
    
    // 1. ロックの取得を試みる
    try {
      final acquired = await acquireLock(mode);
      if (!acquired && mode == LockMode.edit) {
        // 編集ロックが取れなかった場合、自動で閲覧モードにフォールバック
        await acquireLock(LockMode.view);
      }
    } catch (e) {
      // 他の端末が編集中などのエラーが発生した場合
      if (mode == LockMode.edit) {
        // 自動で閲覧モードへの切り替えを試みる
        await acquireLock(LockMode.view);
      }
    }
    
    // 2. ロック状況に関わらず同期（最新データの確認）は行う
    final result = await sync();

    // 競合がある場合は解決ダイアログ（UI側）へ誘導
    if (result.isConflict) {
      // 状態はSyncNotifier側で保持されるためUIが反応する
    }
  }

  /// 定期的なロックチェックタイマー
  void _startLockCheckTimer() {
    _lockCheckTimer?.cancel();
    _lockCheckTimer = Timer.periodic(const Duration(minutes: 2), (timer) {
      if (state.isAuthenticated) {
        fetchLockInfo();
      }
    });
  }

  /// サービスを取得（モードが変わったら再作成）
  Future<SyncService> _getService() async {
    final currentMode = _ref.read(appModeProvider);
    
    if (_service == null || _lastMode != currentMode) {
      await _initService();
    }
    
    return _service ?? LocalSyncService();
  }

  /// 認証状態を確認
  Future<void> checkAuth() async {
    state = state.copyWith(isLoading: true);
    try {
      final service = await _getService();
      final mode = _ref.read(appModeProvider);
      final isAuth = await service.isAuthenticated();
      
      String? userEmail;
      if (isAuth) {
        userEmail = await service.getUserEmail();
      }

      state = state.copyWith(
        isAuthenticated: isAuth,
        status: isAuth ? SyncStatus.synced : SyncStatus.notAuthenticated,
        userEmail: userEmail,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: _sanitizeError(e.toString()),
        status: SyncStatus.error,
        isLoading: false,
      );
    }
  }

  /// サインイン
  Future<void> signIn() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final service = await _getService();

      // すでに認証済み（かつデスクトップなどで認証情報が保存されている）ならサインインダイアログをスキップ
      if (state.isAuthenticated && state.userEmail != null) {
        print('[SyncNotifier] Already authenticated, skipping service.signIn()');
      } else {
        await service.signIn();
      }
      
      String? userEmail = await service.getUserEmail();
      print('[SyncNotifier] Final userEmail to set in state: $userEmail');

      state = state.copyWith(
        isAuthenticated: true,
        status: SyncStatus.synced,
        userEmail: userEmail,
        isLoading: false,
      );
      
      // サインイン後、自動的にロック確保と同期を行う
      await autoSync();
    } catch (e) {
      state = state.copyWith(
        error: _sanitizeError(e.toString()),
        status: SyncStatus.error,
        isLoading: false,
      );
    }
  }

  /// サインアウト
  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    try {
      final service = await _getService();
      final mode = _ref.read(appModeProvider);
      
      await service.signOut();
      
      state = state.copyWith(
        isAuthenticated: false,
        status: SyncStatus.notAuthenticated,
        userEmail: null,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        error: _sanitizeError(e.toString()),
        status: SyncStatus.error,
        isLoading: false,
      );
    }
  }

  /// ロック情報を取得
  Future<void> fetchLockInfo() async {
    try {
      final service = await _getService();
      final lockInfo = await service.getLockInfo();
      state = state.copyWith(lockInfo: lockInfo);
    } catch (e) {
      state = state.copyWith(error: _sanitizeError(e.toString()));
    }
  }

  /// ロックを取得
  Future<bool> acquireLock(LockMode mode) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final service = await _getService();
      await service.acquireLock(mode);
      state = state.copyWith(
        currentLockMode: mode,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        error: _sanitizeError(e.toString()),
        isLoading: false,
      );
      return false;
    }
  }

  /// ロックを解放
  Future<void> releaseLock() async {
    try {
      final service = await _getService();
      await service.releaseLock();
      state = state.copyWith(currentLockMode: null);
    } catch (e) {
      state = state.copyWith(error: _sanitizeError(e.toString()));
    }
  }

  /// ロックを強制的に解放
  Future<bool> forceReleaseLock() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final service = await _getService();
      await service.forceReleaseLock();
      state = state.copyWith(
        currentLockMode: null,
        lockInfo: null,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        error: _sanitizeError(e.toString()),
        isLoading: false,
      );
      return false;
    }
  }

  /// 同期を実行
  Future<SyncResult> sync() async {
    state = state.copyWith(isLoading: true, status: SyncStatus.syncing, error: null);
    try {
      final service = await _getService();
      final result = await service.sync();
      if (result.isSuccess) {
        invalidateAllStats(_ref);
      }
      state = state.copyWith(
        status: result.status,
        lastSyncTime: result.isSuccess ? DateTime.now() : state.lastSyncTime,
        isLoading: false,
        error: result.errorMessage,
      );
      return result;
    } catch (e) {
      state = state.copyWith(
        status: SyncStatus.error,
        error: _sanitizeError(e.toString()),
        isLoading: false,
      );
      return SyncResult.error(e.toString());
    }
  }

  /// 強制ダウンロード
  Future<SyncResult> forceDownload() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final service = await _getService();
      final result = await service.forceDownload();
      if (result.isSuccess) {
        invalidateAllStats(_ref);
      }
      state = state.copyWith(
        status: result.status,
        lastSyncTime: result.isSuccess ? DateTime.now() : state.lastSyncTime,
        isLoading: false,
      );
      return result;
    } catch (e) {
      state = state.copyWith(
        status: SyncStatus.error,
        error: _sanitizeError(e.toString()),
        isLoading: false,
      );
      return SyncResult.error(e.toString());
    }
  }

  /// 強制アップロード
  Future<SyncResult> forceUpload() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final service = await _getService();
      final result = await service.forceUpload();
      state = state.copyWith(
        status: result.status,
        lastSyncTime: result.isSuccess ? DateTime.now() : state.lastSyncTime,
        isLoading: false,
      );
      return result;
    } catch (e) {
      state = state.copyWith(
        status: SyncStatus.error,
        error: _sanitizeError(e.toString()),
        isLoading: false,
      );
      return SyncResult.error(e.toString());
    }
  }

  /// バックアップを作成
  Future<String?> createBackup() async {
    try {
      final service = await _getService();
      return await service.createBackup();
    } catch (e) {
      state = state.copyWith(error: _sanitizeError(e.toString()));
      return null;
    }
  }

  /// リモートとの差異を比較
  Future<void> compareWithRemote() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final service = await _getService();
      final localPath = await _ref.read(localDbPathProvider.future);
      
      // 一時ファイルのパスを作成
      final tempDir = await getTemporaryDirectory();
      final remoteTempPath = p.join(tempDir.path, 'remote_shepherd_sync_temp.sqlite');
      
      // リモートを一時ダウンロード
      await service.downloadTo(remoteTempPath);
      
      // 比較実行
      // ※循環参照を避けるため型をインポートせずに使用することを検討したが、
      // サービス側で定義しているのでそのまま使う
      final diffs = await DbComparisonService.compare(localPath, remoteTempPath);
      
      state = state.copyWith(
        differences: diffs,
        isLoading: false,
      );
      
      // 一時ファイルを削除
      final tempFile = File(remoteTempPath);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    } catch (e) {
      state = state.copyWith(
        error: '比較エラー: ${_sanitizeError(e.toString())}',
        isLoading: false,
      );
    }
  }

  /// エラーメッセージからシステム的なプレフィックスを除去
  String _sanitizeError(String error) {
    if (error.startsWith('Exception: ')) {
      return error.substring('Exception: '.length);
    }
    return error;
  }
}

/// SyncNotifierのプロバイダー
final syncNotifierProvider = StateNotifierProvider<SyncNotifier, SyncState>((ref) {
  return SyncNotifier(ref);
});

/// 編集可能かどうかのプロバイダー（UI側で使用）
final canEditProvider = Provider<bool>((ref) {
  final syncState = ref.watch(syncNotifierProvider);
  return syncState.canEdit;
});
