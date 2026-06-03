import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart' as auth;
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../database/app_database.dart';
import '../../models/lock_info.dart';
import '../../models/lock_mode.dart';
import '../../models/sync_result.dart';
import '../../models/sync_status.dart';
import 'sync_service.dart';

/// Google Drive同期サービスの実装
/// 
/// SQLiteデータベースファイルをGoogle Driveにアップロード/ダウンロードし、
/// 編集ロック機能を提供する。
class GoogleDriveSyncService implements SyncService {
  static const String _folderName = 'Shepherd';
  static const String _dbFileName = 'shepherd_db.sqlite';
  static const String _lockFileName = 'shepherd.lock.json';
  static const String _backupFolder = 'backups';
  
  /// 編集ロックの有効期限（1時間）
  static const Duration _lockExpiration = Duration(hours: 1);

  /// 同期時のタイムスタンプ比較の許容誤差（2秒）
  static const Duration _syncBuffer = Duration(seconds: 2);
  
  /// OAuthクライアントID（デスクトップアプリ用）
  /// ※重要: GCPで「アプリケーションの種類」を「デスクトップ アプリ」として作成したIDを使用してください。
  /// Android用のIDを使い回すと 400 invalid_request エラーになります。
  static const String _desktopClientId = '566843025785-kvg7bd77jgsm04po87l9alj5mbru009p.apps.googleusercontent.com';
  
  /// OAuthクライアントシークレット（デスクトップアプリ用）
  static const String _desktopClientSecret = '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';
  
  /// 認証情報保存用のキー
  static const String _credentialsKey = 'google_drive_credentials';

  /// モバイル用GoogleSignIn
  GoogleSignIn? _googleSignIn;
  
  /// デスクトップ用認証クライアント
  auth.AuthClient? _authClient;
  
  drive.DriveApi? _driveApi;
  String? _folderId;
  SyncStatus _currentStatus = SyncStatus.notAuthenticated;
  
  /// 現在のデバイスID（アプリインストール時に生成される固有ID）
  final String deviceId;
  
  /// 現在のデバイス名（表示用）
  final String deviceName;
  
  /// ローカルDBファイルのパス
  final String localDbPath;

  /// ローカルDBインスタンス（マージ用）
  final AppDatabase localDb;

  GoogleDriveSyncService({
    required this.deviceId,
    required this.deviceName,
    required this.localDbPath,
    required this.localDb,
  }) {
    // モバイルプラットフォームのみGoogleSignInを初期化
    if (!Platform.isWindows && !Platform.isMacOS && !Platform.isLinux) {
      _googleSignIn = GoogleSignIn(
        scopes: [drive.DriveApi.driveFileScope],
      );
    }
  }

  @override
  SyncStatus get currentStatus => _currentStatus;

  @override
  Future<bool> isAuthenticated() async {
    // print('[GoogleDriveSyncService] isAuthenticated() called, platform: ${Platform.operatingSystem}');
    try {
      if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        // デスクトップ: 保存された認証情報を確認
        final credentials = await _loadCredentials();
        if (credentials != null) {
          // print('[GoogleDriveSyncService] Found saved credentials');
          final client = auth.autoRefreshingClient(
            auth.ClientId(_desktopClientId, _desktopClientSecret),
            credentials,
            http.Client(),
          );
          _authClient = client;
          _driveApi = drive.DriveApi(client);
          _currentStatus = SyncStatus.synced;
          return true;
        }
        // print('[GoogleDriveSyncService] No saved credentials');
        return false;
      } else {
        // モバイル: Google Sign-In
        final account = await _googleSignIn?.signInSilently();
        print('[GoogleDriveSyncService] signInSilently result: ${account?.email ?? 'null'}');
        if (account != null) {
          await _initDriveApiMobile();
          _currentStatus = SyncStatus.synced;
          return true;
        }
        return false;
      }
    } catch (e) {
      print('[GoogleDriveSyncService] isAuthenticated error: $e');
      return false;
    }
  }

  @override
  Future<void> signIn() async {
    print('[GoogleDriveSyncService] signIn() called, platform: ${Platform.operatingSystem}');
    try {
      if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        await _signInDesktop();
      } else {
        await _signInMobile();
      }
      _currentStatus = SyncStatus.synced;
      print('[GoogleDriveSyncService] signIn success');
    } catch (e) {
      print('[GoogleDriveSyncService] signIn error: $e');
      _currentStatus = SyncStatus.error;
      rethrow;
    }
  }

  @override
  Future<String?> getUserEmail() async {
    try {
      if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        if (_driveApi == null) return null;
        final about = await _driveApi!.about.get($fields: 'user(emailAddress)');
        return about.user?.emailAddress;
      } else {
        if (_googleSignIn == null) return null;
        var account = _googleSignIn!.currentUser;
        if (account == null) {
          account = await _googleSignIn!.signInSilently();
        }
        return account?.email;
      }
    } catch (e) {
      print('[GoogleDriveSyncService] getUserEmail error: $e');
      return null;
    }
  }

  /// デスクトップ用サインイン（ブラウザOAuth）
  Future<void> _signInDesktop() async {
    print('[GoogleDriveSyncService] Starting desktop OAuth flow');
    
    // 保存された認証情報が有効（未期限）ならそのまま使用
    final credentials = await _loadCredentials();
    if (credentials != null && !credentials.accessToken.hasExpired) {
      print('[GoogleDriveSyncService] Existing valid credentials found, skipping browser flow');
      final client = auth.autoRefreshingClient(
        auth.ClientId(_desktopClientId, _desktopClientSecret),
        credentials,
        http.Client(),
      );
      _authClient = client;
      _driveApi = drive.DriveApi(client);
      return;
    }

    // シークレットを設定
    final clientId = auth.ClientId(_desktopClientId, _desktopClientSecret);
    final scopes = [drive.DriveApi.driveFileScope];
    
    // ブラウザを使ったOAuth2フロー
    final client = await auth.clientViaUserConsent(
      clientId,
      scopes,
      (url) async {
        // デスクトップ用クライアントIDを使用している場合、Googleは localhost を許可するため、
        // 特殊な置換をせずにそのままURLを開きます。
        print('[GoogleDriveSyncService] Opening browser with URL: $url');
        
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          throw Exception('ブラウザを開けませんでした。URLを手動で開いてください: $url');
        }
      },
    );
    
    _authClient = client;
    _driveApi = drive.DriveApi(client);
    
    // 認証情報を保存
    await _saveCredentials(client.credentials);
    print('[GoogleDriveSyncService] Desktop sign-in completed');
  }

  /// モバイル用サインイン
  Future<void> _signInMobile() async {
    final account = await _googleSignIn?.signIn();
    print('[GoogleDriveSyncService] Mobile signIn result: ${account?.email ?? 'null'}');
    if (account != null) {
      await _initDriveApiMobile();
    } else {
      throw Exception('Googleサインインがキャンセルされました');
    }
  }

  /// モバイル用DriveAPI初期化
  Future<void> _initDriveApiMobile() async {
    final httpClient = await _googleSignIn?.authenticatedClient();
    if (httpClient != null) {
      _driveApi = drive.DriveApi(httpClient);
    }
  }

  /// 認証情報を保存
  Future<void> _saveCredentials(auth.AccessCredentials credentials) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode({
      'accessToken': credentials.accessToken.data,
      'accessTokenExpiry': credentials.accessToken.expiry.toIso8601String(),
      'refreshToken': credentials.refreshToken,
      'scopes': credentials.scopes,
    });
    await prefs.setString(_credentialsKey, json);
    print('[GoogleDriveSyncService] Credentials saved');
  }

  /// 保存された認証情報を読み込み
  Future<auth.AccessCredentials?> _loadCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_credentialsKey);
    if (json == null) return null;
    
    try {
      final data = jsonDecode(json) as Map<String, dynamic>;
      return auth.AccessCredentials(
        auth.AccessToken(
          'Bearer',
          data['accessToken'] as String,
          DateTime.parse(data['accessTokenExpiry'] as String),
        ),
        data['refreshToken'] as String?,
        (data['scopes'] as List<dynamic>).cast<String>(),
      );
    } catch (e) {
      print('[GoogleDriveSyncService] Failed to load credentials: $e');
      return null;
    }
  }

  @override
  Future<void> signOut() async {
    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_credentialsKey);
      _authClient?.close();
      _authClient = null;
    } else {
      await _googleSignIn?.signOut();
    }
    _driveApi = null;
    _folderId = null;
    _authClient = null;
    _currentStatus = SyncStatus.notAuthenticated;
  }

  @override
  void dispose() {
    _authClient?.close();
  }

  // --------------------------------------------------
  // フォルダ管理
  // --------------------------------------------------

  /// Shepherdフォルダを取得または作成
  Future<String> _getOrCreateFolder() async {
    _ensureDriveApi();

    // 1. キャッシュされているIDの有効性を確認
    if (_folderId != null) {
      try {
        final folder = await _driveApi!.files.get(_folderId!) as drive.File;
        if (folder.trashed != true) {
          return _folderId!;
        }
        print('[Sync] Cached folder ID is trashed. Re-searching...');
        _folderId = null;
      } catch (e) {
        print('[Sync] Cached folder ID is invalid (404 etc). Re-searching... Error: $e');
        _folderId = null;
      }
    }
    
    // 2. 既存のフォルダを検索
    final query = "name = '$_folderName' and mimeType = 'application/vnd.google-apps.folder' and trashed = false";
    final fileList = await _driveApi!.files.list(q: query, spaces: 'drive');
    
    if (fileList.files != null && fileList.files!.isNotEmpty) {
      final foundId = fileList.files!.first.id;
      if (foundId != null) {
        // 見つかったIDが実際にアクセス可能か検証
        try {
          await _driveApi!.files.get(foundId);
          _folderId = foundId;
          return _folderId!;
        } catch (e) {
          print('[Sync] Found folder ID is inaccessible. Creating new one... Error: $e');
        }
      }
    }
    
    // 3. フォルダを新規作成
    print('[Sync] Creating new folder: $_folderName');
    final folder = drive.File()
      ..name = _folderName
      ..mimeType = 'application/vnd.google-apps.folder';
    
    final createdFolder = await _driveApi!.files.create(folder);
    _folderId = createdFolder.id;
    if (_folderId == null) {
      throw Exception('Google Drive上のフォルダ作成に失敗しました（IDが返されませんでした）。');
    }
    return _folderId!;
  }

  /// バックアップフォルダを取得または作成
  Future<String> _getOrCreateBackupFolder() async {
    final parentId = await _getOrCreateFolder();
    
    _ensureDriveApi();
    
    final query = "name = '$_backupFolder' and '$parentId' in parents and mimeType = 'application/vnd.google-apps.folder' and trashed = false";
    final fileList = await _driveApi!.files.list(q: query, spaces: 'drive');
    
    if (fileList.files != null && fileList.files!.isNotEmpty) {
      return fileList.files!.first.id!;
    }
    
    final folder = drive.File()
      ..name = _backupFolder
      ..parents = [parentId]
      ..mimeType = 'application/vnd.google-apps.folder';
    
    final createdFolder = await _driveApi!.files.create(folder);
    return createdFolder.id!;
  }

  void _ensureDriveApi() {
    if (_driveApi == null) {
      throw Exception('Google Driveに接続されていません。先にログインしてください。');
    }
  }

  // --------------------------------------------------
  // 同期処理
  // --------------------------------------------------

  @override
  Future<SyncResult> sync() async {
    try {
      _ensureDriveApi();
      _currentStatus = SyncStatus.syncing;
      
      final folderId = await _getOrCreateFolder();
      print('[Sync] フォルダID取得中もしくは取得完了: $folderId');
      
      // リモートのDBファイルを検索
      final query = "name = '$_dbFileName' and '$folderId' in parents and trashed = false";
      print('[Sync] リモートDB検索クエリ: $query');
      final fileList = await _driveApi!.files.list(
        q: query, 
        spaces: 'drive',
        $fields: 'files(id, name, modifiedTime)',
      );
      print('[Sync] リモートファイル検索結果数: ${fileList.files?.length ?? 0}');
      
      final localFile = File(localDbPath);
      final localExists = await localFile.exists();
      print('[Sync] ローカルファイル存在確認: $localExists');
      
      if (fileList.files == null || fileList.files!.isEmpty) {
        // リモートにファイルがない場合
        if (localExists) {
          // ローカルをアップロード
          await _uploadDb(folderId);
          _currentStatus = SyncStatus.synced;
          return SyncResult.success(message: 'データベースをアップロードしました');
        } else {
          // どちらにもファイルがない
          _currentStatus = SyncStatus.synced;
          return SyncResult.success(message: '同期するファイルがありません');
        }
      }
      
      // リモートにファイルがある
      final remoteFile = fileList.files!.first;
      final remoteModified = remoteFile.modifiedTime;
      print('[Sync] リモートファイル発見: ID=${remoteFile.id}, 更新日時=$remoteModified');
      
      if (!localExists) {
        // ローカルにファイルがない場合、ダウンロード
        await _downloadDb(remoteFile.id!, remoteModified);
        _currentStatus = SyncStatus.synced;
        return SyncResult.success(message: 'データベースをダウンロードしました');
      }
      
      // 両方にファイルがある場合、マージ処理を行う
      
      // 1. 一時ファイルとしてダウンロード
      final tempDir = await getTemporaryDirectory();
      final tempPath = p.join(tempDir.path, 'remote_sync_merge_${DateTime.now().millisecondsSinceEpoch}.sqlite');
      print('[Sync] 一時ファイルへダウンロード開始: $tempPath');
      await downloadTo(tempPath);
      
      // 2. 一時ファイルからデータベースを開く
      print('[Sync] リモートDBインスタンス作成');
      final remoteDb = AppDatabase(NativeDatabase(File(tempPath)));
      
      try {
        // 3. マージ実行
        print('[Sync] マージ処理開始');
        await localDb.mergeRemoteDatabase(remoteDb);
        print('[Sync] マージ処理完了');
      } finally {
        print('[Sync] リモートDBクローズ、一時ファイル削除');
        await remoteDb.close();
        final tempFile = File(tempPath);
        if (await tempFile.exists()) {
          await tempFile.delete();
        }
      }
      
      // 4. マージ完了後のローカルDBをアップロード
      print('[Sync] マージ結果をアップロード開始');
      await _uploadDb(folderId);
      print('[Sync] アップロード完了');
      
      _currentStatus = SyncStatus.synced;
      return SyncResult.success(message: 'データを統合して同期しました');
      
    } catch (e, stackTrace) {
      print('[Sync] エラー発生: $e');
      print(stackTrace);
      _currentStatus = SyncStatus.error;
      return SyncResult.error('同期エラー: $e');
    }
  }

  @override
  Future<DateTime?> getRemoteLastModified() async {
    try {
      if (_driveApi == null) return null;
      final folderId = await _getOrCreateFolder();
      final query = "name = '$_dbFileName' and '$folderId' in parents and trashed = false";
      final fileList = await _driveApi!.files.list(
        q: query, 
        spaces: 'drive',
        $fields: 'files(id, name, modifiedTime)',
      );
      if (fileList.files != null && fileList.files!.isNotEmpty) {
        return fileList.files!.first.modifiedTime;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<DateTime?> getLocalLastModified() async {
    final localFile = File(localDbPath);
    if (await localFile.exists()) {
      return await localFile.lastModified();
    }
    return null;
  }

  @override
  Future<SyncResult> forceDownload() async {
    try {
      _ensureDriveApi();
      
      final folderId = await _getOrCreateFolder();
      final query = "name = '$_dbFileName' and '$folderId' in parents and trashed = false";
      final fileList = await _driveApi!.files.list(q: query, spaces: 'drive');
      
      if (fileList.files == null || fileList.files!.isEmpty) {
        return SyncResult.error('リモートにデータベースがありません');
      }
      
      // ローカルをバックアップ
      await createBackup();
      
      // ダウンロード時にリモートの更新日時を取得
      final remoteFile = fileList.files!.first;
      
      // ダウンロード
      await _downloadDb(remoteFile.id!, remoteFile.modifiedTime);
      
      _currentStatus = SyncStatus.synced;
      return SyncResult.success(message: 'リモートデータをダウンロードしました');
    } catch (e) {
      _currentStatus = SyncStatus.error;
      return SyncResult.error('ダウンロードエラー: $e');
    }
  }

  @override
  Future<void> downloadTo(String path) async {
    _ensureDriveApi();
    
    final folderId = await _getOrCreateFolder();
    final query = "name = '$_dbFileName' and '$folderId' in parents and trashed = false";
    final fileList = await _driveApi!.files.list(q: query, spaces: 'drive');
    
    if (fileList.files == null || fileList.files!.isEmpty) {
      throw Exception('リモートにデータベースがありません');
    }

    final media = await _driveApi!.files.get(
      fileList.files!.first.id!,
      downloadOptions: drive.DownloadOptions.fullMedia,
    ) as drive.Media;
    
    final targetFile = File(path);
    final bytes = <int>[];
    
    await for (final chunk in media.stream) {
      bytes.addAll(chunk);
    }
    
    await targetFile.writeAsBytes(bytes);
  }

  @override
  Future<SyncResult> forceUpload() async {
    try {
      _ensureDriveApi();
      
      final folderId = await _getOrCreateFolder();
      
      // リモートのバックアップを作成
      await _createRemoteBackup(folderId);
      
      // アップロード
      await _uploadDb(folderId);
      
      _currentStatus = SyncStatus.synced;
      return SyncResult.success(message: 'ローカルデータをアップロードしました');
    } catch (e) {
      _currentStatus = SyncStatus.error;
      return SyncResult.error('アップロードエラー: $e');
    }
  }

  Future<void> _uploadDb(String folderId) async {
    final localFile = File(localDbPath);
    
    // 既存のファイルを検索
    final query = "name = '$_dbFileName' and '$folderId' in parents and trashed = false";
    final fileList = await _driveApi!.files.list(q: query, spaces: 'drive');
    
    final media = drive.Media(localFile.openRead(), await localFile.length());
    
    drive.File result;
    if (fileList.files != null && fileList.files!.isNotEmpty) {
      // 更新
      result = await _driveApi!.files.update(
        drive.File(),
        fileList.files!.first.id!,
        uploadMedia: media,
        $fields: 'id, name, modifiedTime',
      ) as drive.File;
    } else {
      // 新規作成
      final driveFile = drive.File()
        ..name = _dbFileName
        ..parents = [folderId];
      
      result = await _driveApi!.files.create(
        driveFile, 
        uploadMedia: media,
        $fields: 'id, name, modifiedTime',
      ) as drive.File;
    }

    // アップロード成功後、ローカルファイルの更新日時をリモートと一致させる
    // これにより、次回の同期チェックで「リモートの方が新しい」と誤判定されるのを防ぐ
    if (result.modifiedTime != null) {
      print('[GoogleDriveSyncService] Upload success. Syncing local timestamp to: ${result.modifiedTime}');
      await localFile.setLastModified(result.modifiedTime!.toLocal());
    }
  }

  Future<void> _downloadDb(String fileId, DateTime? remoteModified) async {
    final media = await _driveApi!.files.get(
      fileId,
      downloadOptions: drive.DownloadOptions.fullMedia,
    ) as drive.Media;
    
    final localFile = File(localDbPath);
    final bytes = <int>[];
    
    await for (final chunk in media.stream) {
      bytes.addAll(chunk);
    }
    
    await localFile.writeAsBytes(bytes);

    // ダウンロード成功後、ローカルファイルの更新日時をリモートと一致させる
    if (remoteModified != null) {
      print('[GoogleDriveSyncService] Download success. Syncing local timestamp to: $remoteModified');
      await localFile.setLastModified(remoteModified.toLocal());
    }
  }

  Future<void> _createRemoteBackup(String folderId) async {
    final query = "name = '$_dbFileName' and '$folderId' in parents and trashed = false";
    final fileList = await _driveApi!.files.list(q: query, spaces: 'drive');
    
    if (fileList.files != null && fileList.files!.isNotEmpty) {
      final backupFolderId = await _getOrCreateBackupFolder();
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      
      await _driveApi!.files.copy(
        drive.File()
          ..name = 'shepherd_$timestamp.db'
          ..parents = [backupFolderId],
        fileList.files!.first.id!,
      );
    }
  }

  @override
  Future<String> createBackup() async {
    final localFile = File(localDbPath);
    if (!await localFile.exists()) {
      throw Exception('ローカルデータベースが見つかりません');
    }
    
    final backupDir = Directory('${localFile.parent.path}/backups');
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }
    
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final backupPath = '${backupDir.path}/shepherd_$timestamp.db';
    
    await localFile.copy(backupPath);
    return backupPath;
  }

  // --------------------------------------------------
  // ロック管理
  // --------------------------------------------------

  @override
  Future<LockInfo?> getLockInfo() async {
    try {
      _ensureDriveApi();
      
      final folderId = await _getOrCreateFolder();
      final query = "name = '$_lockFileName' and '$folderId' in parents and trashed = false";
      final fileList = await _driveApi!.files.list(q: query, spaces: 'drive');
      
      if (fileList.files == null || fileList.files!.isEmpty) {
        return null;
      }
      
      final media = await _driveApi!.files.get(
        fileList.files!.first.id!,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;
      
      final bytes = <int>[];
      await for (final chunk in media.stream) {
        bytes.addAll(chunk);
      }
      
      final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final lockInfo = LockInfo.fromJson(json);
      
      // 期限切れチェック
      if (lockInfo.isExpired) {
        // 期限切れのロックを削除
        await _driveApi!.files.delete(fileList.files!.first.id!);
        return null;
      }
      
      return lockInfo;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> acquireLock(LockMode mode) async {
    _ensureDriveApi();
    
    final existingLock = await getLockInfo();
    
    if (existingLock != null && existingLock.deviceId != deviceId) {
      throw Exception('Error: 他の端末（${existingLock.deviceName}）でデータ編集中です。しばらくお待ちください。');
    }
    
    final lockInfo = LockInfo(
      deviceId: deviceId,
      deviceName: deviceName,
      mode: mode,
      lockedAt: DateTime.now(),
      expiresAt: DateTime.now().add(_lockExpiration),
    );
    
    final folderId = await _getOrCreateFolder();
    final query = "name = '$_lockFileName' and '$folderId' in parents and trashed = false";
    final fileList = await _driveApi!.files.list(q: query, spaces: 'drive');
    
    final content = utf8.encode(jsonEncode(lockInfo.toJson()));
    final media = drive.Media(Stream.value(content), content.length);
    
    if (fileList.files != null && fileList.files!.isNotEmpty) {
      await _driveApi!.files.update(
        drive.File(),
        fileList.files!.first.id!,
        uploadMedia: media,
      );
    } else {
      final driveFile = drive.File()
        ..name = _lockFileName
        ..parents = [folderId];
      
      await _driveApi!.files.create(driveFile, uploadMedia: media);
    }
  }

  @override
  Future<void> releaseLock() async {
    try {
      _ensureDriveApi();
      
      final folderId = await _getOrCreateFolder();
      final query = "name = '$_lockFileName' and '$folderId' in parents and trashed = false";
      final fileList = await _driveApi!.files.list(q: query, spaces: 'drive');
      
      if (fileList.files != null && fileList.files!.isNotEmpty) {
        final lockInfo = await getLockInfo();
        if (lockInfo != null && lockInfo.deviceId == deviceId) {
          await _driveApi!.files.delete(fileList.files!.first.id!);
        }
      }
    } catch (e) {
      // ロック解放の失敗は無視
    }
  }

  @override
  Future<void> forceReleaseLock() async {
    try {
      _ensureDriveApi();
      
      final folderId = await _getOrCreateFolder();
      final query = "name = '$_lockFileName' and '$folderId' in parents and trashed = false";
      final fileList = await _driveApi!.files.list(q: query, spaces: 'drive');
      
      if (fileList.files != null && fileList.files!.isNotEmpty) {
        // デバイスIDのチェックなしで削除
        await _driveApi!.files.delete(fileList.files!.first.id!);
      }
    } catch (e) {
      throw Exception('ロックの強制解除に失敗しました: $e');
    }
  }
}
