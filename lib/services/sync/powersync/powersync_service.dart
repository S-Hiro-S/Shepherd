import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../config/supabase_config.dart';
import 'schema.dart';

/// PowerSyncとSupabaseを管理するサービス
class PowerSyncService {
  static final PowerSyncService _instance = PowerSyncService._internal();
  
  factory PowerSyncService() => _instance;
  
  PowerSyncService._internal();

  late final PowerSyncDatabase db;
  late final String dbPath;
  bool _isInitialized = false;

  /// 初期化処理
  Future<void> initialize() async {
    if (_isInitialized) return;

    // 1. Supabaseの初期化
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );

    // 2. データベースパスの決定
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'shepherd_powersync.db');
    dbPath = path;

    // 3. PowerSyncデータベースの初期化
    db = PowerSyncDatabase(schema: schema, path: path);
    await db.initialize();

    // 4. コネクタの設定と接続
    // SupabaseConnectorは認証情報をPowerSyncに渡す役割などを担う
    final connector = _SupabaseConnector(db);
    db.connect(connector: connector);

    _isInitialized = true;
    print('[PowerSyncService] Initialized.');
  }

  /// データベースインスタンスの取得
  PowerSyncDatabase get database {
    if (!_isInitialized) {
      throw Exception('PowerSyncService is not initialized. Call initialize() first.');
    }
    return db;
  }
}

/// SupabaseとPowerSyncを繋ぐコネクタ
class _SupabaseConnector extends PowerSyncBackendConnector {
  final PowerSyncDatabase db;

  _SupabaseConnector(this.db);

  @override
  Future<PowerSyncCredentials?> fetchCredentials() async {
    // SupabaseのセッションからJWTトークンを取得してPowerSyncに渡す
    final session = Supabase.instance.client.auth.currentSession;
    if (session == null) {
      // ログインしていない場合
      return null;
    }

    final token = session.accessToken;
    
    // 開発用/確認用
    // print('[PowerSync] Fetching credentials... Token: ${token.substring(0, 10)}...');

    return PowerSyncCredentials(
      endpoint: SupabaseConfig.powerSyncUrl,
      token: token,
    );
  }

  @override
  Future<void> uploadData(PowerSyncDatabase database) async {
    // PowerSyncの標準的なアップロード処理は自動で行われるが、
    // Supabaseへの書き込み（RPCやEdge Function経由ではなく直接書き込む場合）は
    // ここでトランザクションログを処理する必要がある。
    // PowerSync + Supabaseの構成では、通常はクライアントが直接Supabase PostgreSQLに書き込むか、
    // PowerSyncが提供する書き込み機能を利用する。
    
    // v1.0以降のPowerSyncでは、uploadData内で batch を処理する。
    
    try {
      final transaction = await database.getNextCrudTransaction();
      if (transaction == null) return;

      for (var op in transaction.crud) {
        final table = op.table;
        final id = op.id;
        final data = op.opData;

        // Supabaseクライアントを使ってPostgresに書き込む
        final rest = Supabase.instance.client.rest;
        
        switch (op.op) {
          case UpdateType.put:
            // Insert or Update
            // dataにはシステムカラム(id等)が含まれない場合があるため注意
            final Map<String, dynamic> payload = Map.from(data!);
            payload['id'] = id; // IDを明示的に含める
            
            await rest.from(table).upsert(payload);
            break;
            
          case UpdateType.patch:
            // Update
             await rest.from(table).update(data!).eq('id', id);
            break;
            
          case UpdateType.delete:
            // Delete
            await rest.from(table).delete().eq('id', id);
            break;
        }
      }

      // 成功したらトランザクション完了を通知
      await transaction.complete();
      
    } catch (e) {
      print('[PowerSync] Upload error: $e');
      // エラー発生時は完了通知しない（リトライされる）
      rethrow;
    }
  }
}
