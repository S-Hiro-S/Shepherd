import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import '../../database/app_database.dart';

/// データベースの差異情報を保持するクラス
class DbDifference {
  final String tableName;
  final int localCount;
  final int remoteCount;
  final DateTime? localLastUpdated;
  final DateTime? remoteLastUpdated;

  DbDifference({
    required this.tableName,
    required this.localCount,
    required this.remoteCount,
    this.localLastUpdated,
    this.remoteLastUpdated,
  });

  bool get hasDifference => localCount != remoteCount || 
      (localLastUpdated != null && remoteLastUpdated != null && !localLastUpdated!.isAtSameMomentAs(remoteLastUpdated!));

  int get countDiff => remoteCount - localCount;
}

/// 2つのデータベースファイルを比較するサービス
class DbComparisonService {
  /// 比較を実行する
  static Future<List<DbDifference>> compare(String localPath, String remotePath) async {
    // 同時に複数のDBインスタンスを開くことによる警告を抑制
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

    final List<DbDifference> differences = [];

    // ローカルとリモートのDBを読み取り専用で開く
    final localDb = AppDatabase(NativeDatabase(File(localPath), logStatements: false));
    final remoteDb = AppDatabase(NativeDatabase(File(remotePath), logStatements: false));

    try {
      // 主要なテーブルのカウントを比較
      differences.add(await _compareTable(localDb, remoteDb, 'members', 'メンバー'));
      differences.add(await _compareTable(localDb, remoteDb, 'attendance_records', '出席記録'));
      differences.add(await _compareTable(localDb, remoteDb, 'meeting_types', '集会種別'));
      differences.add(await _compareTable(localDb, remoteDb, 'pastoral_logs', '牧会ログ'));
    } finally {
      await localDb.close();
      await remoteDb.close();
    }

    return differences;
  }

  static Future<DbDifference> _compareTable(
    AppDatabase localDb, 
    AppDatabase remoteDb, 
    String tableName, 
    String displayName
  ) async {
    final localRows = await localDb.customSelect('SELECT COUNT(*) as c FROM $tableName').getSingle();
    final remoteRows = await remoteDb.customSelect('SELECT COUNT(*) as c FROM $tableName').getSingle();

    final localCount = localRows.read<int>('c');
    final remoteCount = remoteRows.read<int>('c');

    // updatedAtカラムがある場合は最新の更新日時も取得を試みる
    DateTime? localLast;
    DateTime? remoteLast;
    try {
      final lLast = await localDb.customSelect('SELECT MAX(updated_at) as m FROM $tableName').getSingle();
      final rLast = await remoteDb.customSelect('SELECT MAX(updated_at) as m FROM $tableName').getSingle();
      
      final lMillis = lLast.readNullable<int>('m');
      final rMillis = rLast.readNullable<int>('m');

      if (lMillis != null) localLast = DateTime.fromMillisecondsSinceEpoch(lMillis);
      if (rMillis != null) remoteLast = DateTime.fromMillisecondsSinceEpoch(rMillis);
    } catch (_) {
      // updatedAtがないテーブルは無視
    }

    return DbDifference(
      tableName: displayName,
      localCount: localCount,
      remoteCount: remoteCount,
      localLastUpdated: localLast,
      remoteLastUpdated: remoteLast,
    );
  }
}
