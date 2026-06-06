import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import '../database/app_database.dart';
import '../models/member_category.dart';
import '../models/attendance_method.dart';
import '../repositories/attendance_repository.dart';
import '../models/app_mode.dart';
import 'app_mode_provider.dart';
import 'member_provider.dart';
import '../providers/stats_provider.dart';
import '../providers/sync_provider.dart';

/// リポジトリプロバイダー
final attendanceRepositoryProvider = Provider<AttendanceRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return LocalAttendanceRepository(db);
});

/// 選択中の日付
final selectedDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

/// 選択中の集会種別ID
final selectedMeetingTypeIdProvider = StateProvider<int?>((ref) => null);

/// 選択中のメンバー種別 (nullの場合は全種別)
final selectedCategoryProvider = StateProvider.autoDispose<MemberCategory?>((ref) => null);

/// 集会メモ
final attendanceMemoProvider = StateProvider.autoDispose<String>((ref) => '');

/// 特別集会名（特別集会の場合のみ使用）
final specialEventNameProvider = StateProvider.autoDispose<String?>((ref) => null);

/// 献金額
final offeringAmountProvider = StateProvider.autoDispose<int?>((ref) => null);

/// 簡易入力モードフラグ
final isSummaryOnlyProvider = StateProvider.autoDispose<bool>((ref) => false);

/// 手動入力の大人人数
final manualAdultCountProvider = StateProvider.autoDispose<int>((ref) => 0);

/// 手動入力の子供人数
final manualChildCountProvider = StateProvider.autoDispose<int>((ref) => 0);

/// 選択中のメンバーIDと出席方法のマップ
final selectedAttendanceMapProvider =
    StateNotifierProvider.autoDispose<SelectedAttendanceNotifier, Map<int, AttendanceMethod>>((ref) {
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

  if (meetingTypeId == null) return Stream.value(null);

  final dateOnly = DateTime(date.year, date.month, date.day);
  return repository.watchAttendanceRecord(dateOnly, meetingTypeId);
});

/// 出席記録操作Notifier
class AttendanceNotifier extends StateNotifier<AsyncValue<void>> {
  final AttendanceRepository _repository;
  final Ref _ref;

  AttendanceNotifier(this._repository, this._ref) : super(const AsyncValue.data(null));

  /// 出席記録を保存
  Future<void> saveAttendance({
    DateTime? date,
    int? meetingTypeId,
    Map<int, AttendanceMethod>? attendanceMap,
    String? memo,
    String? specialEventName,
    int? offeringAmount,
    bool updateAttendanceMembers = true,
    bool? isSummaryOnly,
    int? manualTotalCount,
    int? manualAdultCount,
    int? manualChildCount,
  }) async {
    state = const AsyncValue.loading();
    try {
      final DateTime effectiveDate = date ?? _ref.read(selectedDateProvider);
      final int? effectiveMeetingTypeId = meetingTypeId ?? _ref.read(selectedMeetingTypeIdProvider);
      final Map<int, AttendanceMethod> effectiveAttendanceMap = attendanceMap ?? _ref.read(selectedAttendanceMapProvider);
      final String effectiveMemo = memo ?? _ref.read(attendanceMemoProvider);
      final String? effectiveSpecialEventName = (effectiveMeetingTypeId == 7)
          ? (specialEventName ?? _ref.read(specialEventNameProvider))
          : null;
      final int? effectiveOfferingAmount = offeringAmount ?? _ref.read(offeringAmountProvider);
      final bool effectiveIsSummaryOnly = isSummaryOnly ?? _ref.read(isSummaryOnlyProvider);
      final int effectiveManualAdultCount = manualAdultCount ?? _ref.read(manualAdultCountProvider);
      final int effectiveManualChildCount = manualChildCount ?? _ref.read(manualChildCountProvider);
      final int effectiveManualTotalCount = manualTotalCount ?? (effectiveManualAdultCount + effectiveManualChildCount);

      if (effectiveMeetingTypeId == null) {
        throw Exception('集会種別が選択されていません');
      }

      final recordId = await _repository.upsertAttendanceRecord(
        effectiveDate,
        effectiveMeetingTypeId,
        effectiveAttendanceMap,
        memo: effectiveMemo,
        specialEventName: effectiveSpecialEventName,
        offeringAmount: effectiveOfferingAmount,
        updateAttendanceMembers: updateAttendanceMembers,
        isSummaryOnly: effectiveIsSummaryOnly,
        manualTotalCount: effectiveIsSummaryOnly ? effectiveManualTotalCount : null,
        manualAdultCount: effectiveIsSummaryOnly ? effectiveManualAdultCount : null,
        manualChildCount: effectiveIsSummaryOnly ? effectiveManualChildCount : null,
      );

      _ref.invalidate(attendanceRecordsForMonthProvider(effectiveDate));
      _ref.invalidate(thisWeekAttendanceRecordsProvider);
      _ref.invalidate(currentAttendanceRecordProvider);
      invalidateAllStats(_ref);
      _ref.invalidate(thisWeekTotalAttendanceProvider); // Keep this as it's a direct stat
      _ref.invalidate(recentAttendanceRecordsProvider); // Keep this as it's a direct stat
      if (recordId > 0) {
        _ref.invalidate(attendeesForRecordProvider(recordId));
        _ref.invalidate(attendanceGuestsProvider(recordId));
      }
      state = const AsyncValue.data(null);

      // 同期を実行 (非同期で投げておく)
      _ref.read(syncNotifierProvider.notifier).sync();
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
      _ref.read(specialEventNameProvider.notifier).state = record.specialEventName;
      _ref.read(offeringAmountProvider.notifier).state = record.offeringAmount;
      _ref.read(isSummaryOnlyProvider.notifier).state = record.isSummaryOnly;
      
      if (record.isSummaryOnly) {
        // 簡易入力モードの場合、手動入力された人数をプロバイダにセット
        _ref.read(manualAdultCountProvider.notifier).state = record.manualAdultCount ?? record.totalCount; // 既存データ救済
        _ref.read(manualChildCountProvider.notifier).state = record.manualChildCount ?? 0;
      } else {
        _ref.read(manualAdultCountProvider.notifier).state = 0;
        _ref.read(manualChildCountProvider.notifier).state = 0;
      }
    } else {
      _ref.read(selectedAttendanceMapProvider.notifier).clear();
      _ref.read(attendanceMemoProvider.notifier).state = '';
      _ref.read(specialEventNameProvider.notifier).state = null;
      _ref.read(offeringAmountProvider.notifier).state = null;
      _ref.read(isSummaryOnlyProvider.notifier).state = false;
      _ref.read(manualAdultCountProvider.notifier).state = 0;
      _ref.read(manualChildCountProvider.notifier).state = 0;
    }
  }

  /// 常連ステータスを切り替え
  Future<void> toggleRegular(int memberId) async {
    try {
      final meetingTypeId = _ref.read(selectedMeetingTypeIdProvider);
      if (meetingTypeId == null) return;
      await _repository.toggleMeetingRegular(meetingTypeId, memberId);
      _ref.invalidate(meetingRegularsProvider); // 再取得を促す
      // 同期を実行
      _ref.read(syncNotifierProvider.notifier).sync();
    } catch (e) {
      rethrow;
    }
  }

  // --- ゲスト（新来者）関連 ---

  Future<int> upsertGuest(AttendanceGuestsCompanion guest) async {
    final id = await _repository.upsertAttendanceGuest(guest);
    invalidateAllStats(_ref);
    _ref.invalidate(thisWeekTotalAttendanceProvider);
    
    // 同期を実行
    _ref.read(syncNotifierProvider.notifier).sync();
    
    return id;
  }

  Future<void> deleteGuest(int guestId) async {
    await _repository.deleteAttendanceGuest(guestId);
    invalidateAllStats(_ref);
    _ref.invalidate(thisWeekTotalAttendanceProvider);

    // 同期を実行
    _ref.read(syncNotifierProvider.notifier).sync();
  }

  /// 簡易ゲスト入力（人数のみ）を保存
  /// "一般ゲスト"という名前のレコードを1つ作成・更新して管理する
  /// 簡易ゲスト入力を男女・大人子供別に保存
  Future<void> saveGuestCounts({
    required int adultMale,
    required int adultFemale,
    required int childMale,
    required int childFemale,
  }) async {
    state = const AsyncValue.loading();
    try {
      final date = _ref.read(selectedDateProvider);
      final meetingTypeId = _ref.read(selectedMeetingTypeIdProvider);
      final specialEventName = _ref.read(specialEventNameProvider);

      if (meetingTypeId == null) throw Exception('集会種別が選択されていません');

      // 1. 出席記録のIDを取得（なければ作成）
      var record = await _repository.getAttendanceRecord(date, meetingTypeId, specialEventName: specialEventName);
      int recordId;

      if (record == null) {
        // 新規作成
        recordId = await _repository.upsertAttendanceRecord(
          date,
          meetingTypeId,
          {}, // メンバーなし
          specialEventName: specialEventName,
          manualAdultCount: 0,
          manualChildCount: 0,
          isSummaryOnly: false, // ゲストモードなので false
        );
      } else {
        recordId = record.id;
        if (record.isSummaryOnly) {
           await _repository.upsertAttendanceRecord(
            date,
            meetingTypeId,
            {}, // skip update
            isSummaryOnly: false,
            updateAttendanceMembers: false,
           );
        }
      }

      // 2. ゲストテーブルから「一般参加」を探す
      final guests = await _repository.getAttendanceGuests(recordId);
      const defaultGuestName = '一般参加';
      
      final existingGuest = guests.where((g) => g.guestName == defaultGuestName).firstOrNull;
      
      // 3. Upsert
      await upsertGuest(AttendanceGuestsCompanion(
        id: existingGuest != null ? Value(existingGuest.id) : const Value.absent(),
        attendanceId: Value(recordId),
        guestName: const Value(defaultGuestName),
        adultMaleCount: Value(adultMale),
        adultFemaleCount: Value(adultFemale),
        childMaleCount: Value(childMale),
        childFemaleCount: Value(childFemale),
      ));
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// 集会種別・特別集会名を変更
  Future<void> updateMeetingMeta(int recordId, int newMeetingTypeId, String? newSpecialEventName) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateAttendanceMeta(recordId, newMeetingTypeId, newSpecialEventName);
      
      // 関連するプロバイダを更新
      final date = _ref.read(selectedDateProvider);
      invalidateAllStats(_ref);
      _ref.invalidate(attendanceRecordsForMonthProvider(date));
      _ref.invalidate(thisWeekAttendanceRecordsProvider);
      _ref.invalidate(recentAttendanceRecordsProvider);
      
      // 同期を実行
      _ref.read(syncNotifierProvider.notifier).sync();
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// 備考（メモ）だけを更新
  Future<void> updateAttendanceMemo(int recordId, String? memo) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateAttendanceMemo(recordId, memo);
      
      // 関連するプロバイダを更新
      final date = _ref.read(selectedDateProvider);
      invalidateAllStats(_ref);
      _ref.invalidate(attendanceRecordsForMonthProvider(date));
      _ref.invalidate(thisWeekAttendanceRecordsProvider);
      _ref.invalidate(recentAttendanceRecordsProvider);
      
      // 同期を実行
      _ref.read(syncNotifierProvider.notifier).sync();
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// 献金額だけを更新
  Future<void> updateAttendanceOffering(int recordId, int? offeringAmount) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateAttendanceOffering(recordId, offeringAmount);
      
      // 関連するプロバイダを更新
      final date = _ref.read(selectedDateProvider);
      invalidateAllStats(_ref);
      _ref.invalidate(attendanceRecordsForMonthProvider(date));
      _ref.invalidate(thisWeekAttendanceRecordsProvider);
      _ref.invalidate(recentAttendanceRecordsProvider);
      
      // 同期を実行
      _ref.read(syncNotifierProvider.notifier).sync();
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// 日付だけを更新
  Future<void> updateAttendanceDate(int recordId, DateTime date) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateAttendanceDate(recordId, date);
      
      // 関連するプロバイダを更新
      final currentDate = _ref.read(selectedDateProvider);
      invalidateAllStats(_ref);
      _ref.invalidate(attendanceRecordsForMonthProvider(currentDate));
      _ref.invalidate(attendanceRecordsForMonthProvider(date));
      _ref.invalidate(thisWeekAttendanceRecordsProvider);
      _ref.invalidate(recentAttendanceRecordsProvider);
      
      // 同期を実行
      _ref.read(syncNotifierProvider.notifier).sync();
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// 出席記録を論理削除する
  Future<void> deleteAttendanceRecord(int recordId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteAttendanceRecord(recordId);
      
      // 関連するプロバイダを更新
      final date = _ref.read(selectedDateProvider);
      invalidateAllStats(_ref);
      _ref.invalidate(attendanceRecordsForMonthProvider(date));
      _ref.invalidate(thisWeekAttendanceRecordsProvider);
      _ref.invalidate(recentAttendanceRecordsProvider);
      _ref.invalidate(thisWeekTotalAttendanceProvider);
      _ref.invalidate(currentAttendanceRecordProvider);
      
      // 同期を実行
      _ref.read(syncNotifierProvider.notifier).sync();
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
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

/// 常連メンバーIDリストのProvider
final meetingRegularsProvider = StreamProvider<List<int>>((ref) {
  final repository = ref.watch(attendanceRepositoryProvider);
  final meetingTypeId = ref.watch(selectedMeetingTypeIdProvider);
  
  if (meetingTypeId == null) return Stream.value([]);
  return repository.watchMeetingRegulars(meetingTypeId);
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

/// 特定の出席記録に紐づくゲスト一覧
final attendanceGuestsProvider = StreamProvider.family<List<AttendanceGuest>, int>((ref, attendanceId) {
  final repository = ref.watch(attendanceRepositoryProvider);
  return repository.watchAttendanceGuests(attendanceId);
});
