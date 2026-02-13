import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../models/app_mode.dart';
import 'app_mode_provider.dart';

/// データベースの単一インスタンスを提供するプロバイダー
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// 互換性のためのエイリアス
final databaseProvider = appDatabaseProvider;
