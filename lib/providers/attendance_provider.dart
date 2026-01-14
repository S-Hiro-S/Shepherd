import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../database/app_database.dart';
import '../models/member_category.dart';
import '../models/attendance_method.dart';
import 'member_provider.dart';

/// 選択中の日付
final selectedDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

/// 選択中の集会種別ID
final selectedMeetingTypeIdProvider = StateProvider<int?>((ref) => null);

/// 選択中のメンバー種別 (nullの場合は全種別)
final selectedCategoryProvider = StateProvider<MemberCategory?>((ref) => null);

/// 集会メモ
final attendanceMemoProvider = StateProvider<String>((ref) => '');

/// 選択中のメンバーIDと出席方法のマップ
final selectedAttendanceMapProvider =
    StateNotifierProvider<SelectedAttendanceNotifier, Map<int, AttendanceMethod>>((ref) {
  return SelectedAttendanceNotifier();
});

/// 選択メンバー管理Notifier
class SelectedAttendanceNotifier extends StateNotifier<Map<int, AttendanceMethod>> {
  SelectedAttendanceNotifier() : super({});

  /// 出席状態をセット
  void setAttendance(int memberId, AttendanceMethod method) {
    state = {...state, memberId: method};
  }

  /// 出席状態を削除（欠席）
  void remove(int memberId) {
    final newState = Map<int, AttendanceMethod>.from(state);
    newState.remove(memberId);
    state = newState;
  }
  
  /// トグル（デフォルトは会堂、既に選択済みなら削除）
  // UI側で制御するため、これはあくまで簡易的なトグル
  void toggle(int memberId) {
    if (state.containsKey(memberId)) {
      remove(memberId);
    } else {
      setAttendance(memberId, AttendanceMethod.inPerson);
    }
  }

  /// 全てクリア
  void clear() {
    state = {};
  }

  /// マップを置き換え
  void setAll(Map<int, AttendanceMethod> attendanceMap) {
    state = Map.from(attendanceMap);
  }

  /// メンバーが選択されているか
  bool isSelected(int memberId) {
    return state.containsKey(memberId);
  }
  
  /// 出席方法を取得
  AttendanceMethod? getMethod(int memberId) {
    return state[memberId];
  }
}

/// 現在の出席記録（日付＋集会種別）
final currentAttendanceRecordProvider =
    StreamProvider<AttendanceRecord?>((ref) {
  final db = ref.watch(databaseProvider);
  final date = ref.watch(selectedDateProvider);
  final meetingTypeId = ref.watch(selectedMeetingTypeIdProvider);

  if (meetingTypeId == null) {
    return Stream.value(null);
  }

  return db.watchAttendanceRecord(date, meetingTypeId);
});

/// 出席記録の出席メンバーIDリスト
final attendanceMemberIdsProvider = StreamProvider<List<int>>((ref) {
  final db = ref.watch(databaseProvider);
  final attendanceRecord = ref.watch(currentAttendanceRecordProvider).value;

  if (attendanceRecord == null) {
    return Stream.value([]);
  }

  return db.watchAttendanceMemberIds(attendanceRecord.id);
});

/// 選択中の集会の常連メンバーIDリスト
final meetingRegularsProvider = StreamProvider<List<int>>((ref) {
  final db = ref.watch(databaseProvider);
  final meetingTypeId = ref.watch(selectedMeetingTypeIdProvider);

  if (meetingTypeId == null) {
    return Stream.value([]);
  }

  return db.watchMeetingRegulars(meetingTypeId);
});

/// 出席記録操作用Notifier
class AttendanceNotifier extends StateNotifier<AsyncValue<void>> {
  final AppDatabase _db;
  final Ref _ref;

  AttendanceNotifier(this._db, this._ref) : super(const AsyncValue.data(null));

  /// 出席記録を保存
  Future<void> saveAttendance() async {
    state = const AsyncValue.loading();
    try {
      final date = _ref.read(selectedDateProvider);
      final meetingTypeId = _ref.read(selectedMeetingTypeIdProvider);
      final attendanceMap = _ref.read(selectedAttendanceMapProvider);

      if (meetingTypeId == null) {
        throw Exception('集会種別が選択されていません');
      }

      final memo = _ref.read(attendanceMemoProvider);

      await _db.upsertAttendanceRecord(date, meetingTypeId, attendanceMap, memo: memo.isNotEmpty ? memo : null);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// 既存の出席記録を読み込み
  Future<void> loadExistingAttendance() async {
    final date = _ref.read(selectedDateProvider);
    final meetingTypeId = _ref.read(selectedMeetingTypeIdProvider);

    if (meetingTypeId == null) {
      _ref.read(selectedAttendanceMapProvider.notifier).clear();
      return;
    }

    final record = await _db.getAttendanceRecord(date, meetingTypeId);
    if (record != null) {
      final attendanceMap = await _db.getAttendanceDetails(record.id);
      _ref.read(selectedAttendanceMapProvider.notifier).setAll(attendanceMap);
      _ref.read(attendanceMemoProvider.notifier).state = record.memo ?? '';
    } else {
      _ref.read(selectedAttendanceMapProvider.notifier).clear();
      _ref.read(attendanceMemoProvider.notifier).state = '';
    }
  }

  /// 常連ステータスを切り替え
  Future<void> toggleRegular(int memberId) async {
    try {
      final meetingTypeId = _ref.read(selectedMeetingTypeIdProvider);
      if (meetingTypeId == null) return;
      
      await _db.toggleMeetingRegular(meetingTypeId, memberId);
    } catch (e) {
      rethrow;
    }
  }
}

/// 出席記録操作プロバイダー
final attendanceNotifierProvider =
    StateNotifierProvider<AttendanceNotifier, AsyncValue<void>>((ref) {
  final db = ref.watch(databaseProvider);
  return AttendanceNotifier(db, ref);
});

/// 最近の出席記録
final recentAttendanceRecordsProvider =
    FutureProvider<List<AttendanceRecord>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getRecentAttendanceRecords(limit: 10);
});

/// 今週の出席記録
final thisWeekAttendanceRecordsProvider =
    FutureProvider<List<AttendanceRecord>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getThisWeekAttendanceRecords();
});

/// 登録メンバー総数
final totalMemberCountProvider = FutureProvider<int>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getTotalMemberCount();
});

/// 今週の総出席者数
final thisWeekTotalAttendanceProvider = FutureProvider<int>((ref) {
  final db = ref.watch(databaseProvider);
  return db.getThisWeekTotalAttendance();
});
