import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import 'dart:io';
import 'package:drift/native.dart';
import '../models/app_mode.dart';
import '../services/sync/powersync/powersync_service.dart';
import 'app_mode_provider.dart';

/// データベースの単一インスタンスを提供するプロバイダー
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final mode = ref.read(appModeProvider);
  
  if (mode == AppMode.cloudSync) {
    try {
      // PowerSyncモードの場合、PowerSyncが管理するDBファイルを使用する
      // ※注意: 本来はpowersync_driftなどのアダプタを使用して
      // PowerSyncDatabaseインスタンスをDriftに渡すのが正しい実装です。
      // ここでは、PowerSyncServiceが初期化済みであることを前提に、
      // 同じファイルパスをDrift(NativeDatabase)で開く簡易実装としています。
      final powersyncService = PowerSyncService();
      
      // PowerSyncDatabaseのパスと同じファイルをDriftで開く
      // これにより、PowerSyncが同期した内容をDrift経由で読み書きできる
      // (WALモードの競合などはNativeDatabaseが適切に処理すると仮定)
      final executor = NativeDatabase(File(powersyncService.dbPath));
      
      return AppDatabase(executor);
    } catch (e) {
      print('PowerSync DB initialization error: $e');
      return AppDatabase(); // フォールバック
    }
  }

  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// 互換性のためのエイリアス
final databaseProvider = appDatabaseProvider;
