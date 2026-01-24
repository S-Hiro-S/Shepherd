import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';

/// データベースの単一インスタンスを提供するプロバイダー
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// 互換性のためのエイリアス
final databaseProvider = appDatabaseProvider;
