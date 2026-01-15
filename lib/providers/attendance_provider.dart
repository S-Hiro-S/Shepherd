import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../models/member_category.dart';
import '../models/attendance_method.dart';
import '../repositories/attendance_repository.dart';
import '../models/app_mode.dart';
import 'app_mode_provider.dart';
import 'member_provider.dart';
import 'meeting_type_provider.dart';

/// リポジトリプロバイダー
final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  final mode = ref.watch(appModeProvider);
  final db = ref.watch(databaseProvider);

  switch (mode) {
    case AppMode.standaloneLocal:
      return LocalAttendanceRepository(db);
    case AppMode.cloudSync:
      return LocalAttendanceRepository(db);
  }
});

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

/// 特別集会名（特別集会の場合のみ使用）
final specialEventNameProvider = StateProvider<String?>((ref) => null);

/// 献金額
final offeringAmountProvider = StateProvider<int?>((ref) => null);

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
  final repository = ref.watch(attendanceRepositoryProvider);
  final date = ref.watch(selectedDateProvider);
  final meetingTypeId = ref.watch(selectedMeetingTypeIdProvider);

  if (meetingTypeId == null) {
    return Stream.value(null);
  }

  return repository.watchAttendanceRecord(date, meetingTypeId);
});

/// 出席記録の出席メンバーIDリスト
final attendanceMemberIdsProvider = StreamProvider<List<int>>((ref) {
  final repository = ref.watch(attendanceRepositoryProvider);
  final attendanceRecord = ref.watch(currentAttendanceRecordProvider).value;

  if (attendanceRecord == null) {
    return Stream.value([]);
  }

  return repository.watchAttendanceMemberIds(attendanceRecord.id);
});

/// 選択中の集会の常連メンバーIDリスト
final meetingRegularsProvider = StreamProvider<List<int>>((ref) {
  final repository = ref.watch(attendanceRepositoryProvider);
  final meetingTypeId = ref.watch(selectedMeetingTypeIdProvider);
  final specialEventName = ref.watch(specialEventNameProvider);

  if (meetingTypeId == null) {
    return Stream.value([]);
  }

  // 特別集会の場合は「主日礼拝」のレギュラーを使用
  if (specialEventName != null && specialEventName.isNotEmpty) {
    final meetingTypesAsync = ref.watch(activeMeetingTypesProvider);
    return meetingTypesAsync.when(
      data: (types) {
        // 主日礼拝を検索（名前に「礼拝」を含む最初の集会）
        final shuujitsuService = types.firstWhere(
          (t) => t.name.contains('主日') || t.name.contains('礼拝'),
          orElse: () => types.first,
        );
        return repository.watchMeetingRegulars(shuujitsuService.id);
      },
      loading: () => Stream.value([]),
      error: (_, __) => Stream.value([]),
    );
  }

  return repository.watchMeetingRegulars(meetingTypeId);
});

/// 出席記録操作用Notifier
class AttendanceNotifier extends StateNotifier<AsyncValue<void>> {
  final AttendanceRepository _repository;
  final Ref _ref;

  AttendanceNotifier(this._repository, this._ref) : super(const AsyncValue.data(null));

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
      final specialEventName = _ref.read(specialEventNameProvider);
      final offeringAmount = _ref.read(offeringAmountProvider);

      await _repository.upsertAttendanceRecord(
        date, 
        meetingTypeId, 
        attendanceMap, 
        memo: memo.isNotEmpty ? memo : null,
        specialEventName: specialEventName,
        offeringAmount: offeringAmount,
      );
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// 指定された内容で出席記録を保存（プロバイダーの状態に依存せず、引数で指定）
  Future<void> upsertAttendanceRecord(
    DateTime date,
    int meetingTypeId,
    Map<int, AttendanceMethod> attendanceMap, {
    String? memo,
    String? specialEventName,
    int? offeringAmount,
    bool updateAttendanceMembers = true,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repository.upsertAttendanceRecord(
        date,
        meetingTypeId,
        attendanceMap,
        memo: memo,
        specialEventName: specialEventName,
        offeringAmount: offeringAmount,
        updateAttendanceMembers: updateAttendanceMembers,
      );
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
    final specialEventName = _ref.read(specialEventNameProvider);

    if (meetingTypeId == null) {
      _ref.read(selectedAttendanceMapProvider.notifier).clear();
      return;
    }

    final record = await _repository.getAttendanceRecord(date, meetingTypeId, specialEventName: specialEventName);
    if (record != null) {
      final attendanceMap = await _repository.getAttendanceDetails(record.id);
      _ref.read(selectedAttendanceMapProvider.notifier).setAll(attendanceMap);
      _ref.read(attendanceMemoProvider.notifier).state = record.memo ?? '';
      // DBに保存されている特別集会名でプロバイダーを更新（念のため）
      if (record.specialEventName != null) {
        _ref.read(specialEventNameProvider.notifier).state = record.specialEventName;
      }
      _ref.read(offeringAmountProvider.notifier).state = record.offeringAmount;
    } else {
      _ref.read(selectedAttendanceMapProvider.notifier).clear();
      _ref.read(attendanceMemoProvider.notifier).state = '';
      _ref.read(offeringAmountProvider.notifier).state = null;
    }
  }

  /// 常連ステータスを切り替え
  Future<void> toggleRegular(int memberId) async {
    try {
      final meetingTypeId = _ref.read(selectedMeetingTypeIdProvider);
      if (meetingTypeId == null) return;
      
      await _repository.toggleMeetingRegular(meetingTypeId, memberId);
    } catch (e) {
      rethrow;
    }
  }
}

/// 出席記録操作プロバイダー
final attendanceNotifierProvider =
    StateNotifierProvider<AttendanceNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(attendanceRepositoryProvider);
  return AttendanceNotifier(repository, ref);
});

/// 最近の出席記録
final recentAttendanceRecordsProvider =
    FutureProvider<List<AttendanceRecord>>((ref) {
  final repository = ref.watch(attendanceRepositoryProvider);
  return repository.getRecentAttendanceRecords(limit: 10);
});

/// 今週の出席記録
final thisWeekAttendanceRecordsProvider =
    FutureProvider<List<AttendanceRecord>>((ref) {
  final repository = ref.watch(attendanceRepositoryProvider);
  return repository.getThisWeekAttendanceRecords();
});

/// 登録メンバー総数
final totalMemberCountProvider = FutureProvider<int>((ref) {
  final repository = ref.watch(memberRepositoryProvider);
  return repository.getTotalMemberCount();
});

/// 今週の総出席者数
final thisWeekTotalAttendanceProvider = FutureProvider<int>((ref) {
  final repository = ref.watch(attendanceRepositoryProvider);
  return repository.getThisWeekTotalAttendance();
});

/// 月別の出席記録
final attendanceRecordsForMonthProvider = StreamProvider.family<List<AttendanceRecord>, DateTime>((ref, month) {
  final db = ref.watch(databaseProvider);
  return db.watchAttendanceRecordsForMonth(month);
});

/// 特定の出席記録に紐づく出席者一覧
final attendeesForRecordProvider = FutureProvider.family<List<AttendanceMember>, int>((ref, attendanceId) async {
  final db = ref.watch(databaseProvider);
  return db.getAttendanceMembersForRecord(attendanceId);
});
