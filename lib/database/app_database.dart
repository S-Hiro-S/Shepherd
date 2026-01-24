import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';
import '../models/member_category.dart';
import '../models/attendance_method.dart';
import '../models/ministry_group.dart';
import '../models/gender.dart';
import '../models/monthly_report_item.dart';

part 'app_database.g.dart';

/// データベース定義 (SystemSettings追加)
@DriftDatabase(tables: [
  Members, 
  MeetingTypes, 
  AttendanceRecords, 
  AttendanceMembers, 
  MeetingRegulars,
  MemberMilestones,
  MinistryRoles,
  FamilyRelationships,
  PastoralLogs,
  CustomCategories,
  CustomMinistryGroups,
  AttendanceGuests,
  SystemSettings,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// カラムを安全に追加する（既に存在する場合は無視する）
  Future<void> _safeAddColumn(Migrator m, TableInfo table, GeneratedColumn column) async {
    try {
      await m.addColumn(table, column);
    } catch (e) {
      // 既にカラムが存在する場合（SqliteException: duplicate column name）は無視
      if (e.toString().contains('duplicate column name')) {
        return;
      }
      rethrow;
    }
  }

  @override
  int get schemaVersion => 26;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'shepherd_db');
  }

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        await _insertDefaultMeetingTypes();
        await _insertDefaultCategories();
        await _insertDefaultMinistryGroups();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          await m.addColumn(members, members.furigana);
          await m.addColumn(members, members.address);
          await m.addColumn(members, members.isBirthYearUnknown);
          await m.addColumn(members, members.baptismDate);
        }
        if (from < 3) {
          await m.addColumn(members, members.isBaptismYearUnknown);
        }
        if (from < 4) {
          await m.addColumn(members, members.category);
        }
        if (from < 5) {
          await m.addColumn(members, members.photoUrl);
        }
        if (from < 6) {
          await m.addColumn(attendanceMembers, attendanceMembers.method);
        }
        if (from < 7) {
          await m.addColumn(members, members.ministryGroup);
          await m.createTable(meetingRegulars);
          
          final now = DateTime.now();
          await into(meetingTypes).insert(
            MeetingTypesCompanion.insert(
              name: '特別集会',
              color: const Value('#F97316'),
              displayOrder: const Value(6),
              createdAt: now,
              updatedAt: now,
            ),
          );
        }
        if (from < 8) {
          await m.addColumn(members, members.favoriteHymn);
          await m.addColumn(members, members.deathDate);
          await m.createTable(memberMilestones);
          await m.createTable(ministryRoles);
          await m.createTable(familyRelationships);
          await m.createTable(pastoralLogs);
        }
        if (from < 9) {
          await m.addColumn(members, members.gender);
        }
        if (from < 10) {
          await m.createTable(customCategories);
          await m.createTable(customMinistryGroups);
          await _insertDefaultCategories();
          await _insertDefaultMinistryGroups();
        }
        if (from < 11) {
          // Fix corrupted Japanese text from v10 migration
          await delete(customCategories).go();
          await delete(customMinistryGroups).go();
          await _insertDefaultCategories();
          await _insertDefaultMinistryGroups();
        }
        if (from < 12) {
          // Remove 会 suffix from group names
          await delete(customMinistryGroups).go();
          await _insertDefaultMinistryGroups();
        }
        if (from < 13) {
          // Further refine group names
          await delete(customMinistryGroups).go();
          await _insertDefaultMinistryGroups();
        }
        if (from < 14) {
          // Add dayOfWeek column to meetingTypes
          await m.addColumn(meetingTypes, meetingTypes.dayOfWeek);
          // Set default days for existing internal data (if any)
          // For safety, we can just re-insert defaults if it's still in early development,
          // but addColumn is the standard way to migrate.
        }
        if (from < 15) {
          // Simplify family relationship types
          final parentChild = ['父', '母', '子', '孫'];
          final siblings = ['兄', '弟', '姉', '妹'];
          final relatives = ['祖父', '祖母', 'その他'];
          
          await (update(familyRelationships)
            ..where((t) => t.relationship.isIn(parentChild)))
            .write(const FamilyRelationshipsCompanion(relationship: Value('親子')));
            
          await (update(familyRelationships)
            ..where((t) => t.relationship.isIn(siblings)))
            .write(const FamilyRelationshipsCompanion(relationship: Value('兄弟')));
            
          await (update(familyRelationships)
            ..where((t) => t.relationship.isIn(relatives)))
            .write(const FamilyRelationshipsCompanion(relationship: Value('親族')));
        }
        if (from < 16) {
          await m.addColumn(members, members.joinedAt);
          await m.addColumn(attendanceRecords, attendanceRecords.memo);
          await m.addColumn(attendanceMembers, attendanceMembers.memo);
        }
        if (from < 17) {
          await m.addColumn(attendanceRecords, attendanceRecords.specialEventName);
        }
        if (from < 18) {
          await m.addColumn(attendanceRecords, attendanceRecords.offeringAmount);
        }
        if (from < 19) {
          // v19: ゲスト（新来者）テーブルの追加
          await m.createTable(attendanceGuests);
        }
        if (from < 20) {
          // v20: v19でマイグレーション漏れがあった場合の救済
          try {
            await m.createTable(attendanceGuests);
          } catch (_) {
            // テーブルが既に存在する場合は無視
          }
        }
        if (from < 21) {
          // v21: 簡易入力モード用フラグを追加
          await m.addColumn(attendanceRecords, attendanceRecords.isSummaryOnly);
        }
        if (from < 22) {
          // v22: 簡易入力モード時の大人・子供人数を保存するカラムを追加
          await m.addColumn(attendanceRecords, attendanceRecords.manualAdultCount);
          await m.addColumn(attendanceRecords, attendanceRecords.manualChildCount);
        }
        if (from < 23) {
          // v23: システム設定テーブルの追加
          await m.createTable(systemSettings);
        }
        if (from < 24) {
          // v24: 別帳簿フラグの追加
          await m.addColumn(members, members.isInSeparateList);
        }
        if (from < 25) {
          // v25: 同期マージ用のisDeleted, updatedAtカラム追加
          await _safeAddColumn(m, members, members.isDeleted);
          await _safeAddColumn(m, meetingTypes, meetingTypes.isDeleted);
          await _safeAddColumn(m, attendanceRecords, attendanceRecords.isDeleted);
          await _safeAddColumn(m, attendanceMembers, attendanceMembers.isDeleted);
          await _safeAddColumn(m, attendanceMembers, attendanceMembers.updatedAt);
          await _safeAddColumn(m, meetingRegulars, meetingRegulars.isDeleted);
          await _safeAddColumn(m, meetingRegulars, meetingRegulars.updatedAt);
          await _safeAddColumn(m, memberMilestones, memberMilestones.isDeleted);
          await _safeAddColumn(m, ministryRoles, ministryRoles.isDeleted);
          await _safeAddColumn(m, familyRelationships, familyRelationships.isDeleted);
          await _safeAddColumn(m, pastoralLogs, pastoralLogs.isDeleted);
          await _safeAddColumn(m, customCategories, customCategories.isDeleted);
          await _safeAddColumn(m, customMinistryGroups, customMinistryGroups.isDeleted);
          await _safeAddColumn(m, attendanceGuests, attendanceGuests.isDeleted);
        }
        if (from < 26) {
          // v26: 漏れていたupdatedAt, createdAt, isDeletedカラムを追加
          // updatedAt
          await _safeAddColumn(m, members, members.updatedAt);
          await _safeAddColumn(m, meetingTypes, meetingTypes.updatedAt);
          await _safeAddColumn(m, attendanceRecords, attendanceRecords.updatedAt);
          await _safeAddColumn(m, memberMilestones, memberMilestones.updatedAt);
          await _safeAddColumn(m, ministryRoles, ministryRoles.updatedAt);
          await _safeAddColumn(m, familyRelationships, familyRelationships.updatedAt);
          await _safeAddColumn(m, pastoralLogs, pastoralLogs.updatedAt);
          await _safeAddColumn(m, customCategories, customCategories.updatedAt);
          await _safeAddColumn(m, customMinistryGroups, customMinistryGroups.updatedAt);
          await _safeAddColumn(m, attendanceGuests, attendanceGuests.updatedAt);
          await _safeAddColumn(m, systemSettings, systemSettings.updatedAt);
          
          // createdAt (もし以前のテーブル作成時に含まれていなかった場合用)
          await _safeAddColumn(m, memberMilestones, memberMilestones.createdAt);
          await _safeAddColumn(m, ministryRoles, ministryRoles.createdAt);
          await _safeAddColumn(m, familyRelationships, familyRelationships.createdAt);
          await _safeAddColumn(m, pastoralLogs, pastoralLogs.createdAt);
          await _safeAddColumn(m, customCategories, customCategories.createdAt);
          await _safeAddColumn(m, customMinistryGroups, customMinistryGroups.createdAt);
          await _safeAddColumn(m, attendanceGuests, attendanceGuests.createdAt);
          await _safeAddColumn(m, systemSettings, systemSettings.createdAt);
          
          // isDeleted for systemSettings
          await _safeAddColumn(m, systemSettings, systemSettings.isDeleted);
        }
      },
    );
  }

  Future<void> _insertDefaultMeetingTypes() async {
    final now = DateTime.now();
    final defaults = [
      MeetingTypesCompanion.insert(name: '主日礼拝', dayOfWeek: const Value(7), color: const Value('#6366F1'), displayOrder: const Value(0), createdAt: now, updatedAt: now),
      MeetingTypesCompanion.insert(name: '祈祷会', dayOfWeek: const Value(3), color: const Value('#3B82F6'), displayOrder: const Value(1), createdAt: now, updatedAt: now),
      MeetingTypesCompanion.insert(name: '教会学校', dayOfWeek: const Value(7), color: const Value('#10B981'), displayOrder: const Value(2), createdAt: now, updatedAt: now),
      MeetingTypesCompanion.insert(name: '青年会', color: const Value('#8B5CF6'), displayOrder: const Value(3), createdAt: now, updatedAt: now),
      MeetingTypesCompanion.insert(name: '役員会', color: const Value('#F59E0B'), displayOrder: const Value(4), createdAt: now, updatedAt: now),
      MeetingTypesCompanion.insert(name: '家庭集会', color: const Value('#EC4899'), displayOrder: const Value(5), createdAt: now, updatedAt: now),
    ];
    await batch((batch) => batch.insertAll(meetingTypes, defaults));
  }

  Future<void> _insertDefaultCategories() async {
    final now = DateTime.now();
    final defaults = [
      CustomCategoriesCompanion.insert(name: '現住陪餐会員', color: const Value('#6366F1'), displayOrder: const Value(0), createdAt: now, updatedAt: now),
      CustomCategoriesCompanion.insert(name: '他住陪餐会員', color: const Value('#8B5CF6'), displayOrder: const Value(1), createdAt: now, updatedAt: now),
      CustomCategoriesCompanion.insert(name: '現住未陪餐会員', color: const Value('#3B82F6'), displayOrder: const Value(2), createdAt: now, updatedAt: now),
      CustomCategoriesCompanion.insert(name: '他住未陪餐会員', color: const Value('#60A5FA'), displayOrder: const Value(3), createdAt: now, updatedAt: now),
      CustomCategoriesCompanion.insert(name: '客員（受洗済み）', color: const Value('#10B981'), displayOrder: const Value(4), createdAt: now, updatedAt: now),
      CustomCategoriesCompanion.insert(name: '求道者（未受洗）', color: const Value('#F59E0B'), displayOrder: const Value(5), createdAt: now, updatedAt: now),
      CustomCategoriesCompanion.insert(name: '子ども', color: const Value('#EC4899'), displayOrder: const Value(6), createdAt: now, updatedAt: now),
    ];
    await batch((batch) => batch.insertAll(customCategories, defaults));
  }

  Future<void> _insertDefaultMinistryGroups() async {
    final now = DateTime.now();
    final defaults = [
      CustomMinistryGroupsCompanion.insert(name: '壮年', color: const Value('#607D8B'), displayOrder: const Value(0), createdAt: now, updatedAt: now),
      CustomMinistryGroupsCompanion.insert(name: '婦人', color: const Value('#FF4081'), displayOrder: const Value(1), createdAt: now, updatedAt: now),
      CustomMinistryGroupsCompanion.insert(name: '青年', color: const Value('#2196F3'), displayOrder: const Value(2), createdAt: now, updatedAt: now),
      CustomMinistryGroupsCompanion.insert(name: '学生', color: const Value('#FF9800'), displayOrder: const Value(3), createdAt: now, updatedAt: now),
      CustomMinistryGroupsCompanion.insert(name: '高校生', color: const Value('#4CAF50'), displayOrder: const Value(4), createdAt: now, updatedAt: now),
      CustomMinistryGroupsCompanion.insert(name: '中学生', color: const Value('#009688'), displayOrder: const Value(5), createdAt: now, updatedAt: now),
      CustomMinistryGroupsCompanion.insert(name: '子ども', color: const Value('#8BC34A'), displayOrder: const Value(6), createdAt: now, updatedAt: now),
    ];
    await batch((batch) => batch.insertAll(customMinistryGroups, defaults));
  }

  // ============ ?????? ============

  Future<List<Member>> getAllActiveMembers() {
    return (select(members)..where((m) => m.isActive.equals(true) & m.isDeleted.equals(false))..orderBy([(m) => OrderingTerm.asc(m.name)])).get();
  }

  Stream<List<Member>> watchAllActiveMembers() {
    return (select(members)..where((m) => m.isActive.equals(true) & m.isDeleted.equals(false))..orderBy([(m) => OrderingTerm.asc(m.name)])).watch();
  }

  Stream<List<Member>> watchAllMembers() {
    return (select(members)..where((m) => m.isDeleted.equals(false))..orderBy([(m) => OrderingTerm.asc(m.name)])).watch();
  }

  Future<Member?> getMemberById(int id) {
    return (select(members)..where((m) => m.id.equals(id) & m.isDeleted.equals(false))).getSingleOrNull();
  }

  Future<int> insertMember(MembersCompanion member) {
    return into(members).insert(member);
  }

  Future<bool> updateMember(Member member) {
    return update(members).replace(member);
  }

  Future<int> deleteMember(int id) {
    return (update(members)..where((m) => m.id.equals(id))).write(MembersCompanion(isDeleted: const Value(true), updatedAt: Value(DateTime.now())));
  }

  Future<bool> toggleMemberActive(int id, bool isActive) {
    return (update(members)..where((m) => m.id.equals(id)))
        .write(MembersCompanion(isActive: Value(isActive), updatedAt: Value(DateTime.now())))
        .then((rows) => rows > 0);
  }

  Stream<Member?> watchMemberById(int id) {
    return (select(members)..where((m) => m.id.equals(id) & m.isDeleted.equals(false))).watchSingleOrNull();
  }

  Future<void> updateMemberPhotoUrl(int memberId, String photoUrl) {
    return (update(members)..where((m) => m.id.equals(memberId)))
        .write(MembersCompanion(photoUrl: Value(photoUrl), updatedAt: Value(DateTime.now())));
  }

  // ============ 集会種別 ============

  Future<List<MeetingType>> getAllActiveMeetingTypes() {
    return (select(meetingTypes)..where((t) => t.isActive.equals(true) & t.isDeleted.equals(false))..orderBy([(t) => OrderingTerm.asc(t.displayOrder)])).get();
  }

  Stream<List<MeetingType>> watchAllActiveMeetingTypes() {
    return (select(meetingTypes)..where((t) => t.isActive.equals(true) & t.isDeleted.equals(false))..orderBy([(t) => OrderingTerm.asc(t.displayOrder)])).watch();
  }

  Future<int> insertMeetingType(MeetingTypesCompanion meetingType) {
    return into(meetingTypes).insert(meetingType);
  }

  Future<bool> updateMeetingType(MeetingType meetingType) {
    return update(meetingTypes).replace(meetingType);
  }

  Future<bool> deactivateMeetingType(int id) {
    return (update(meetingTypes)..where((t) => t.id.equals(id)))
        .write(MeetingTypesCompanion(isActive: const Value(false), updatedAt: Value(DateTime.now())))
        .then((rows) => rows > 0);
  }

  Future<void> updateMeetingTypeOrders(List<MeetingType> types) async {
    await batch((batch) {
      for (int i = 0; i < types.length; i++) {
        batch.update(meetingTypes, MeetingTypesCompanion(displayOrder: Value(i), updatedAt: Value(DateTime.now())), where: (t) => t.id.equals(types[i].id));
      }
    });
  }

  Stream<List<MeetingType>> watchInactiveMeetingTypes() {
    return (select(meetingTypes)..where((t) => t.isActive.equals(false) & t.isDeleted.equals(false))..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();
  }

  Future<MeetingType?> findInactiveMeetingTypeByName(String name) {
    return (select(meetingTypes)..where((t) => t.isActive.equals(false) & t.name.equals(name) & t.isDeleted.equals(false))).getSingleOrNull();
  }

  Future<bool> reactivateMeetingType(int id) {
    return (update(meetingTypes)..where((t) => t.id.equals(id)))
        .write(MeetingTypesCompanion(isActive: const Value(true), updatedAt: Value(DateTime.now())))
        .then((rows) => rows > 0);
  }

  Future<void> deleteMeetingTypePermanently(int id) async {
    await transaction(() async {
      final now = DateTime.now();
      final records = await (select(attendanceRecords)..where((a) => a.meetingTypeId.equals(id))).get();
      for (final record in records) {
        await (update(attendanceMembers)..where((m) => m.attendanceId.equals(record.id))).write(AttendanceMembersCompanion(isDeleted: const Value(true), updatedAt: Value(now)));
      }
      await (update(attendanceRecords)..where((a) => a.meetingTypeId.equals(id))).write(AttendanceRecordsCompanion(isDeleted: const Value(true), updatedAt: Value(now)));
      await (update(meetingRegulars)..where((r) => r.meetingTypeId.equals(id))).write(MeetingRegularsCompanion(isDeleted: const Value(true), updatedAt: Value(now)));
      await (update(meetingTypes)..where((t) => t.id.equals(id))).write(MeetingTypesCompanion(isDeleted: const Value(true), updatedAt: Value(now)));
    });
  }

  // ============ ?????????? ============

  Stream<List<CustomCategory>> watchActiveCategories() {
    return (select(customCategories)..where((c) => c.isActive.equals(true) & c.isDeleted.equals(false))..orderBy([(c) => OrderingTerm.asc(c.displayOrder)])).watch();
  }

  Stream<List<CustomCategory>> watchInactiveCategories() {
    return (select(customCategories)..where((c) => c.isActive.equals(false) & c.isDeleted.equals(false))..orderBy([(c) => OrderingTerm.asc(c.name)])).watch();
  }

  Future<List<CustomCategory>> getActiveCategories() {
    return (select(customCategories)..where((c) => c.isActive.equals(true) & c.isDeleted.equals(false))..orderBy([(c) => OrderingTerm.asc(c.displayOrder)])).get();
  }

  Future<int> insertCategory(CustomCategoriesCompanion category) {
    return into(customCategories).insert(category);
  }

  Future<bool> updateCategory(CustomCategory category) {
    return update(customCategories).replace(category);
  }

  Future<bool> deactivateCategory(int id) {
    return (update(customCategories)..where((c) => c.id.equals(id)))
        .write(CustomCategoriesCompanion(isActive: const Value(false), updatedAt: Value(DateTime.now())))
        .then((rows) => rows > 0);
  }

  Future<bool> reactivateCategory(int id) {
    return (update(customCategories)..where((c) => c.id.equals(id)))
        .write(CustomCategoriesCompanion(isActive: const Value(true), updatedAt: Value(DateTime.now())))
        .then((rows) => rows > 0);
  }

  Future<CustomCategory?> findInactiveCategoryByName(String name) {
    return (select(customCategories)..where((c) => c.isActive.equals(false) & c.name.equals(name) & c.isDeleted.equals(false))).getSingleOrNull();
  }

  // ============ ???????????? ============

  Stream<List<CustomMinistryGroup>> watchActiveMinistryGroups() {
    return (select(customMinistryGroups)..where((g) => g.isActive.equals(true) & g.isDeleted.equals(false))..orderBy([(g) => OrderingTerm.asc(g.displayOrder)])).watch();
  }

  Stream<List<CustomMinistryGroup>> watchInactiveMinistryGroups() {
    return (select(customMinistryGroups)..where((g) => g.isActive.equals(false) & g.isDeleted.equals(false))..orderBy([(g) => OrderingTerm.asc(g.name)])).watch();
  }

  Future<List<CustomMinistryGroup>> getActiveMinistryGroups() {
    return (select(customMinistryGroups)..where((g) => g.isActive.equals(true) & g.isDeleted.equals(false))..orderBy([(g) => OrderingTerm.asc(g.displayOrder)])).get();
  }

  Future<int> insertMinistryGroup(CustomMinistryGroupsCompanion group) {
    return into(customMinistryGroups).insert(group);
  }

  Future<bool> updateMinistryGroup(CustomMinistryGroup group) {
    return update(customMinistryGroups).replace(group);
  }

  Future<bool> deactivateMinistryGroup(int id) {
    return (update(customMinistryGroups)..where((g) => g.id.equals(id)))
        .write(CustomMinistryGroupsCompanion(isActive: const Value(false), updatedAt: Value(DateTime.now())))
        .then((rows) => rows > 0);
  }

  Future<bool> reactivateMinistryGroup(int id) {
    return (update(customMinistryGroups)..where((g) => g.id.equals(id)))
        .write(CustomMinistryGroupsCompanion(isActive: const Value(true), updatedAt: Value(DateTime.now())))
        .then((rows) => rows > 0);
  }

  Future<CustomMinistryGroup?> findInactiveMinistryGroupByName(String name) {
    return (select(customMinistryGroups)..where((g) => g.isActive.equals(false) & g.name.equals(name) & g.isDeleted.equals(false))).getSingleOrNull();
  }

  // ============ ?????? ============

  Future<AttendanceRecord?> getAttendanceRecord(DateTime date, int meetingTypeId, {String? specialEventName}) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    final nextDay = dateOnly.add(const Duration(days: 1));
    final query = select(attendanceRecords)..where((r) => 
      r.date.isBiggerOrEqualValue(dateOnly) & 
      r.date.isSmallerThanValue(nextDay) & 
      r.meetingTypeId.equals(meetingTypeId) &
      r.isDeleted.equals(false) &
      (specialEventName != null 
        ? r.specialEventName.equals(specialEventName) 
        : r.specialEventName.isNull())
    );
    return query.getSingleOrNull();
  }

  Future<int> insertAttendanceRecord(AttendanceRecordsCompanion record) {
    return into(attendanceRecords).insert(record);
  }

  Future<bool> updateAttendanceRecord(AttendanceRecord record) {
    return update(attendanceRecords).replace(record);
  }

  Stream<List<AttendanceMember>> watchAttendanceMembers(int attendanceId) {
    return (select(attendanceMembers)..where((m) => m.attendanceId.equals(attendanceId) & m.isDeleted.equals(false))).watch();
  }

  Future<List<AttendanceMember>> getAttendanceMembersForRecord(int attendanceId) {
    return (select(attendanceMembers)..where((m) => m.attendanceId.equals(attendanceId) & m.isDeleted.equals(false))).get();
  }

  Future<void> insertAttendanceMember(AttendanceMembersCompanion member) {
    return into(attendanceMembers).insert(member);
  }

  Future<void> deleteAttendanceMember(int attendanceId, int memberId) {
    return (delete(attendanceMembers)..where((m) => m.attendanceId.equals(attendanceId) & m.memberId.equals(memberId))).go();
  }

  Future<void> updateAttendanceCount(int attendanceId) async {
    final count = await (select(attendanceMembers)..where((m) => m.attendanceId.equals(attendanceId) & m.isDeleted.equals(false))).get().then((list) => list.length);
    await (update(attendanceRecords)..where((r) => r.id.equals(attendanceId))).write(AttendanceRecordsCompanion(totalCount: Value(count), updatedAt: Value(DateTime.now())));
  }

  Stream<List<AttendanceRecord>> watchAttendanceRecordsForMonth(DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    return (select(attendanceRecords)..where((r) => r.isDeleted.equals(false) & r.date.isBiggerOrEqualValue(start) & r.date.isSmallerThanValue(end))..orderBy([(r) => OrderingTerm.desc(r.date)])).watch();
  }

  // ============ ???????? ============

  Stream<List<MeetingRegular>> watchRegularsForMeetingType(int meetingTypeId) {
    return (select(meetingRegulars)..where((r) => r.meetingTypeId.equals(meetingTypeId) & r.isDeleted.equals(false))).watch();
  }

  Future<List<MeetingRegular>> getRegularsForMeetingType(int meetingTypeId) {
    return (select(meetingRegulars)..where((r) => r.meetingTypeId.equals(meetingTypeId) & r.isDeleted.equals(false))).get();
  }

  Future<void> setMemberAsRegular(int meetingTypeId, int memberId) async {
    final existing = await (select(meetingRegulars)..where((r) => r.meetingTypeId.equals(meetingTypeId) & r.memberId.equals(memberId))).getSingleOrNull();
    if (existing == null) {
      await into(meetingRegulars).insert(MeetingRegularsCompanion.insert(meetingTypeId: meetingTypeId, memberId: memberId, createdAt: DateTime.now()));
    }
  }

  Future<void> removeMemberFromRegular(int meetingTypeId, int memberId) {
    return (delete(meetingRegulars)..where((r) => r.meetingTypeId.equals(meetingTypeId) & r.memberId.equals(memberId))).go();
  }

  // ============ ????? ============

  Future<int> getTotalMemberCount() async {
    final count = await (select(members)
      ..where((m) => m.isDeleted.equals(false) & m.isActive.equals(true) & m.deathDate.isNull() & m.isInSeparateList.equals(false)))
      .get();
    return count.length;
  }


  Future<double> getAverageAttendanceForMonth(DateTime month, int meetingTypeId) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    final records = await (select(attendanceRecords)..where((r) => r.isDeleted.equals(false) & r.date.isBiggerOrEqualValue(start) & r.date.isSmallerThanValue(end) & r.meetingTypeId.equals(meetingTypeId))).get();
    if (records.isEmpty) return 0;
    final total = records.fold<int>(0, (sum, r) => sum + r.totalCount);
    return total / records.length;
  }

  Future<List<MonthlyReportItem>> getMonthlyReportData(int year, int month) async {
    // month = 0 の場合は全期間（その年の1月1日〜翌年1月1日）
    final start = month == 0 ? DateTime(year, 1, 1) : DateTime(year, month, 1);
    final end = month == 0 ? DateTime(year + 1, 1, 1) : DateTime(year, month + 1, 1);
    
    // 期間内のAttendanceRecordを取得（集会種別も結合して名前を取得）
    final query = select(attendanceRecords).join([
      leftOuterJoin(meetingTypes, meetingTypes.id.equalsExp(attendanceRecords.meetingTypeId))
    ]);
    query.where(attendanceRecords.isDeleted.equals(false) & 
                attendanceRecords.date.isBiggerOrEqualValue(start) & 
                attendanceRecords.date.isSmallerThanValue(end));
    query.orderBy([OrderingTerm.asc(attendanceRecords.date)]);
    
    final rows = await query.get();
    
    final List<MonthlyReportItem> results = [];
    
    for (final row in rows) {
      final record = row.readTable(attendanceRecords);
      final meetingType = row.readTableOrNull(meetingTypes);
      final isSpecial = record.specialEventName != null && record.specialEventName!.isNotEmpty;
      final meetingName = isSpecial 
          ? '特別集会：${record.specialEventName}' 
          : (meetingType?.name ?? '不明な集会');
      
      // 大人・子供の人数を集計
      final membersQuery = select(attendanceMembers).join([
        innerJoin(members, members.id.equalsExp(attendanceMembers.memberId))
      ]);
      membersQuery.where(attendanceMembers.attendanceId.equals(record.id) & attendanceMembers.isDeleted.equals(false));
      
      final memberRows = await membersQuery.get();
      
      int adult = 0;
      int child = 0;
      
      for (final mRow in memberRows) {
        final member = mRow.readTable(members);
        if (member.ministryGroup == MinistryGroup.kodomo) {
          child++;
        } else {
          adult++;
        }
      }

      // ゲスト人数を集計
      final guests = await (select(attendanceGuests)
        ..where((g) => g.attendanceId.equals(record.id) & g.isDeleted.equals(false)))
        .get();
      
      for (final g in guests) {
        adult += (g.adultMaleCount + g.adultFemaleCount).toInt();
        child += (g.childMaleCount + g.childFemaleCount).toInt();
      }
      
      // 簡易入力モードの場合、手動入力された内訳を優先
      if (record.isSummaryOnly) {
        if (record.manualAdultCount != null) adult = record.manualAdultCount!;
        if (record.manualChildCount != null) child = record.manualChildCount!;
      }
      
      // 合計人数はテーブルの値を優先（内訳が0でも合計は表示されるようにする）
      final total = record.totalCount > (adult + child) ? record.totalCount : (adult + child);
      
      results.add(MonthlyReportItem(
        isSpecialEvent: isSpecial,
        meetingTypeId: record.meetingTypeId,
        date: record.date,
        meetingName: meetingName,
        adultCount: adult,
        childCount: child,
        totalCount: total,
        offeringAmount: record.offeringAmount,
        note: record.memo,
      ));
    }
    
    return results;
  }

  Future<List<AttendanceRecord>> getAttendanceRecordsForYear(int year) async {
    final start = DateTime(year, 1, 1);
    final end = DateTime(year + 1, 1, 1);
    return (select(attendanceRecords)..where((r) => r.isDeleted.equals(false) & r.date.isBiggerOrEqualValue(start) & r.date.isSmallerThanValue(end))..orderBy([(r) => OrderingTerm.asc(r.date)])).get();
  }

  // ============ ????????? ============

  Stream<List<MemberMilestone>> watchMilestonesForMember(int memberId) {
    return (select(memberMilestones)..where((m) => m.memberId.equals(memberId) & m.isDeleted.equals(false))..orderBy([(m) => OrderingTerm.desc(m.date)])).watch();
  }

  Future<int> insertMilestone(MemberMilestonesCompanion milestone) {
    return into(memberMilestones).insert(milestone);
  }

  Future<void> deleteMilestone(int id) {
    return (update(memberMilestones)..where((m) => m.id.equals(id))).write(MemberMilestonesCompanion(isDeleted: const Value(true), updatedAt: Value(DateTime.now())));
  }

  // ============ ?????? ============

  Stream<List<MinistryRole>> watchRolesForMember(int memberId) {
    return (select(ministryRoles)..where((r) => r.memberId.equals(memberId) & r.isDeleted.equals(false))..orderBy([(r) => OrderingTerm.desc(r.startDate)])).watch();
  }

  Future<int> insertRole(MinistryRolesCompanion role) {
    return into(ministryRoles).insert(role);
  }

  Future<void> deleteRole(int id) {
    return (update(ministryRoles)..where((r) => r.id.equals(id))).write(MinistryRolesCompanion(isDeleted: const Value(true), updatedAt: Value(DateTime.now())));
  }

  // ============ ?????? ============

  Stream<List<FamilyRelationship>> watchFamilyForMember(int memberId) {
    return (select(familyRelationships)..where((f) => (f.fromMemberId.equals(memberId) | f.toMemberId.equals(memberId)) & f.isDeleted.equals(false))).watch();
  }

  Future<int> insertFamily(FamilyRelationshipsCompanion family) {
    return into(familyRelationships).insert(family);
  }

  Future<void> deleteFamily(int id) {
    return (update(familyRelationships)..where((f) => f.id.equals(id))).write(FamilyRelationshipsCompanion(isDeleted: const Value(true), updatedAt: Value(DateTime.now())));
  }

  // ============ ?????? ============

  Stream<List<PastoralLog>> watchLogsForMember(int memberId) {
    return (select(pastoralLogs)..where((l) => l.memberId.equals(memberId) & l.isDeleted.equals(false))..orderBy([(l) => OrderingTerm.desc(l.recordedAt)])).watch();
  }

  Future<int> insertLog(PastoralLogsCompanion log) {
    return into(pastoralLogs).insert(log);
  }

  Future<void> deleteLog(int id) {
    return (update(pastoralLogs)..where((l) => l.id.equals(id))).write(PastoralLogsCompanion(isDeleted: const Value(true), updatedAt: Value(DateTime.now())));
  }

  // ============ 欠落メソッド追加 ============

  Future<List<Member>> searchMembers(String query) {
    return (select(members)
          ..where((m) => m.isDeleted.equals(false) & m.isActive.equals(true) & (m.name.contains(query) | m.furigana.contains(query)))
          ..orderBy([(m) => OrderingTerm.asc(m.name)]))
        .get();
  }

  Future<bool> deactivateMember(int id) {
    return (update(members)..where((m) => m.id.equals(id)))
        .write(MembersCompanion(isActive: const Value(false), updatedAt: Value(DateTime.now())))
        .then((rows) => rows > 0);
  }

  Stream<AttendanceRecord?> watchAttendanceRecord(DateTime date, int meetingTypeId) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    final nextDay = dateOnly.add(const Duration(days: 1));
    return (select(attendanceRecords)..where((r) => r.isDeleted.equals(false) & r.date.isBiggerOrEqualValue(dateOnly) & r.date.isSmallerThanValue(nextDay) & r.meetingTypeId.equals(meetingTypeId))).watchSingleOrNull();
  }

  Stream<List<int>> watchAttendanceMemberIds(int attendanceId) {
    return (select(attendanceMembers)..where((m) => m.attendanceId.equals(attendanceId) & m.isDeleted.equals(false))).watch().map((list) => list.map((m) => m.memberId).toList());
  }

  Stream<List<int>> watchMeetingRegulars(int meetingTypeId) {
    return (select(meetingRegulars)..where((r) => r.meetingTypeId.equals(meetingTypeId) & r.isDeleted.equals(false))).watch().map((list) => list.map((r) => r.memberId).toList());
  }

  Future<int> upsertAttendanceRecord(
    DateTime date, 
    int meetingTypeId, 
    Map<int, AttendanceMethod> attendanceMap, 
    {
      String? memo, 
      String? specialEventName, 
      int? offeringAmount, 
      bool updateAttendanceMembers = true,
      bool isSummaryOnly = false,
      int? manualTotalCount,
      int? manualAdultCount,
      int? manualChildCount,
    }
  ) async {
    return await transaction(() async {
      final dateOnly = DateTime(date.year, date.month, date.day);
      final existing = await getAttendanceRecord(dateOnly, meetingTypeId, specialEventName: specialEventName);
      int recordId;
      final now = DateTime.now();
      
      if (existing != null) {
        recordId = existing.id;
        if (updateAttendanceMembers) {
          await (update(attendanceMembers)..where((m) => m.attendanceId.equals(recordId))).write(AttendanceMembersCompanion(isDeleted: const Value(true), updatedAt: Value(now)));
        }
        await (update(attendanceRecords)..where((r) => r.id.equals(recordId))).write(AttendanceRecordsCompanion(
          memo: Value(memo),
          specialEventName: Value(specialEventName),
          offeringAmount: Value(offeringAmount),
          isSummaryOnly: Value(isSummaryOnly),
          totalCount: isSummaryOnly && manualTotalCount != null ? Value(manualTotalCount) : const Value.absent(),
          manualAdultCount: Value(manualAdultCount),
          manualChildCount: Value(manualChildCount),
          updatedAt: Value(now),
        ));
      } else {
        recordId = await into(attendanceRecords).insert(AttendanceRecordsCompanion.insert(
          date: dateOnly, 
          meetingTypeId: meetingTypeId, 
          memo: Value(memo),
          specialEventName: Value(specialEventName),
          offeringAmount: Value(offeringAmount),
          isSummaryOnly: Value(isSummaryOnly),
          totalCount: Value(manualTotalCount ?? 0), 
          manualAdultCount: Value(manualAdultCount),
          manualChildCount: Value(manualChildCount),
          createdAt: now, 
          updatedAt: now,
        ));
      }
      if (updateAttendanceMembers) {
        for (final entry in attendanceMap.entries) {
          await into(attendanceMembers).insertOnConflictUpdate(AttendanceMembersCompanion.insert(
            attendanceId: recordId, 
            memberId: entry.key, 
            checkedAt: now, 
            method: Value(entry.value),
            isDeleted: const Value(false),
            updatedAt: Value(now),
          ));
        }
      }
      // 人数を最新の状態に更新
      await refreshAttendanceTotalCount(recordId);
      return recordId;
    });
  }

  Future<Map<int, AttendanceMethod>> getAttendanceDetails(int attendanceId) async {
    final list = await (select(attendanceMembers)..where((m) => m.attendanceId.equals(attendanceId) & m.isDeleted.equals(false))).get();
    return {for (var m in list) m.memberId: m.method ?? AttendanceMethod.inPerson};
  }

  Future<void> toggleMeetingRegular(int meetingTypeId, int memberId) async {
    final existing = await (select(meetingRegulars)..where((r) => r.meetingTypeId.equals(meetingTypeId) & r.memberId.equals(memberId))).getSingleOrNull();
    if (existing != null) {
      await (delete(meetingRegulars)..where((r) => r.meetingTypeId.equals(meetingTypeId) & r.memberId.equals(memberId))).go();
    } else {
      await into(meetingRegulars).insert(MeetingRegularsCompanion.insert(meetingTypeId: meetingTypeId, memberId: memberId, createdAt: DateTime.now()));
    }
  }

  Future<List<AttendanceRecord>> getRecentAttendanceRecords({int limit = 10}) {
    return (select(attendanceRecords)..where((r) => r.isDeleted.equals(false))..orderBy([(r) => OrderingTerm.desc(r.date)])..limit(limit)).get();
  }

  Future<List<AttendanceRecord>> getThisWeekAttendanceRecords() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final start = DateTime(weekStart.year, weekStart.month, weekStart.day);
    return (select(attendanceRecords)..where((r) => r.isDeleted.equals(false) & r.date.isBiggerOrEqualValue(start))..orderBy([(r) => OrderingTerm.desc(r.date)])).get();
  }

  Future<int> getThisWeekTotalAttendance() async {
    final records = await getThisWeekAttendanceRecords();
    return records.fold<int>(0, (sum, r) => sum + r.totalCount);
  }

  Stream<List<MemberMilestone>> watchMemberMilestones(int memberId) {
    return (select(memberMilestones)..where((m) => m.memberId.equals(memberId))..orderBy([(m) => OrderingTerm.desc(m.date)])).watch();
  }

  Stream<List<MinistryRole>> watchMinistryRoles(int memberId) {
    return (select(ministryRoles)..where((r) => r.memberId.equals(memberId))..orderBy([(r) => OrderingTerm.desc(r.startDate)])).watch();
  }

  Stream<List<FamilyRelationship>> watchFamilyRelationships(int memberId) {
    return (select(familyRelationships)..where((f) => f.fromMemberId.equals(memberId) | f.toMemberId.equals(memberId))).watch();
  }

  Stream<List<PastoralLog>> watchPastoralLogs(int memberId) {
    return (select(pastoralLogs)..where((l) => l.memberId.equals(memberId))..orderBy([(l) => OrderingTerm.desc(l.recordedAt)])).watch();
  }

  Future<int> insertMinistryRole(MinistryRolesCompanion role) {
    return into(ministryRoles).insert(role);
  }

  Future<void> deleteMinistryRole(int id) {
    return (update(ministryRoles)..where((r) => r.id.equals(id))).write(MinistryRolesCompanion(isDeleted: const Value(true), updatedAt: Value(DateTime.now())));
  }

  Future<int> insertFamilyRelationship(FamilyRelationshipsCompanion family) {
    return into(familyRelationships).insert(family);
  }

  Future<void> deleteFamilyRelationship(int id) {
    return (update(familyRelationships)..where((f) => f.id.equals(id))).write(FamilyRelationshipsCompanion(isDeleted: const Value(true), updatedAt: Value(DateTime.now())));
  }

  Future<int> insertPastoralLog(PastoralLogsCompanion log) {
    return into(pastoralLogs).insert(log);
  }

  Future<Map<MemberCategory?, int>> getMemberCountsByCategory() async {
    final allMembers = await (select(members)
      ..where((m) => m.isDeleted.equals(false) & m.isActive.equals(true) & m.deathDate.isNull() & m.isInSeparateList.equals(false)))
      .get();
    final Map<MemberCategory?, int> counts = {};
    for (final cat in MemberCategory.values) {
      counts[cat] = allMembers.where((m) => m.category == cat).length;
    }
    final unassigned = allMembers.where((m) => m.category == null).length;
    if (unassigned > 0) counts[null] = unassigned;
    return counts;
  }

  Future<Map<MemberCategory?, int>> getSeparateListMemberCountsByCategory() async {
    final allMembers = await (select(members)
      ..where((m) => m.isDeleted.equals(false) & m.isActive.equals(true) & m.deathDate.isNull() & m.isInSeparateList.equals(true)))
      .get();
    final Map<MemberCategory?, int> counts = {};
    for (final cat in MemberCategory.values) {
      counts[cat] = allMembers.where((m) => m.category == cat).length;
    }
    final unassigned = allMembers.where((m) => m.category == null).length;
    if (unassigned > 0) counts[null] = unassigned;
    return counts;
  }

  Future<Map<MinistryGroup?, int>> getMemberCountsByGroup() async {
    final allMembers = await (select(members)
      ..where((m) => m.isDeleted.equals(false) & m.isActive.equals(true) & m.deathDate.isNull() & m.isInSeparateList.equals(false)))
      .get();
    final Map<MinistryGroup?, int> counts = {};
    for (final grp in MinistryGroup.values) {
      counts[grp] = allMembers.where((m) => m.ministryGroup == grp).length;
    }
    final unassigned = allMembers.where((m) => m.ministryGroup == null).length;
    if (unassigned > 0) counts[null] = unassigned;
    return counts;
  }

  Future<Map<Gender?, int>> getMemberCountsByGender() async {
    final allMembers = await (select(members)
      ..where((m) => m.isDeleted.equals(false) & m.isActive.equals(true) & m.deathDate.isNull() & m.isInSeparateList.equals(false)))
      .get();
    final Map<Gender?, int> counts = {};
    for (final gender in Gender.values) {
      counts[gender] = allMembers.where((m) => m.gender == gender).length;
    }
    final unassigned = allMembers.where((m) => m.gender == null).length;
    if (unassigned > 0) counts[null] = unassigned;
    return counts;
  }

  Future<Map<int, double>> getAverageAttendanceByMeetingType(DateTime start, DateTime end) async {
    final records = await (select(attendanceRecords)..where((r) => r.isDeleted.equals(false) & r.date.isBiggerOrEqualValue(start) & r.date.isSmallerThanValue(end))).get();
    final Map<int, List<int>> grouped = {};
    for (final r in records) {
      grouped.putIfAbsent(r.meetingTypeId, () => []).add(r.totalCount);
    }
    return grouped.map((id, counts) => MapEntry(id, counts.isEmpty ? 0.0 : counts.reduce((a, b) => a + b) / counts.length));
  }

  Future<Map<int, Map<String, dynamic>>> getAttendanceStatsByMonth(int year, int month) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);
    
    final records = await (select(attendanceRecords)
      ..where((r) => r.isDeleted.equals(false) & r.date.isBiggerOrEqualValue(start) & r.date.isSmallerThanValue(end)))
      .get();
      
    final Map<int, List<int>> grouped = {};
    for (final r in records) {
      grouped.putIfAbsent(r.meetingTypeId, () => []).add(r.totalCount);
    }
    
    return grouped.map((id, counts) => MapEntry(id, {
      'average': counts.isEmpty ? 0.0 : counts.reduce((a, b) => a + b) / counts.length,
      'sum': counts.isEmpty ? 0 : counts.reduce((a, b) => a + b),
      'count': counts.length,
    }));
  }

  Future<Map<String, dynamic>> getAttendanceBreakdown(int recordId) async {
    final attendanceEntries = await (select(attendanceMembers)
      ..where((am) => am.isDeleted.equals(false) & am.attendanceId.equals(recordId)))
      .get();
      
    final memberIds = attendanceEntries.map((e) => e.memberId).toList();
    final attendingMembers = await (select(members)
      ..where((m) => m.id.isIn(memberIds)))
      .get();
      
    final breakdown = {
      'gender': <Gender, int>{},
      'category': <MemberCategory, int>{},
    };
    
    for (final m in attendingMembers) {
      if (m.gender != null) {
        breakdown['gender']![m.gender!] = (breakdown['gender']![m.gender!] ?? 0) + 1;
      }
      if (m.category != null) {
        breakdown['category']![m.category!] = (breakdown['category']![m.category!] ?? 0) + 1;
      }
    }

    // ゲスト属性を合算
    final guests = await getAttendanceGuests(recordId);
    for (final g in guests) {
      // 性別
      if (g.adultMaleCount > 0 || g.childMaleCount > 0) {
        final count = g.adultMaleCount + g.childMaleCount;
        breakdown['gender']![Gender.male] = (breakdown['gender']![Gender.male] ?? 0) + count;
      }
      if (g.adultFemaleCount > 0 || g.childFemaleCount > 0) {
        final count = g.adultFemaleCount + g.childFemaleCount;
        breakdown['gender']![Gender.female] = (breakdown['gender']![Gender.female] ?? 0) + count;
      }
      
      // 種別（ゲスト大人は seeker, ゲスト子供は child に一旦マッピングするか、Mapキーを変えるか）
      // ユーザーは「男女、子供か大人かがわかれば」と言っているので、
      // UIが MemberCategory を期待しているならそれに合わせる。
      if (g.adultMaleCount + g.adultFemaleCount > 0) {
        final count = g.adultMaleCount + g.adultFemaleCount;
        breakdown['category']![MemberCategory.seeker] = (breakdown['category']![MemberCategory.seeker] ?? 0) + count;
      }
      if (g.childMaleCount + g.childFemaleCount > 0) {
        final count = g.childMaleCount + g.childFemaleCount;
        breakdown['category']![MemberCategory.child] = (breakdown['category']![MemberCategory.child] ?? 0) + count;
      }
    }
    
    return breakdown;
  }

  // --- ゲスト（新来者）関連メソッド ---

  Stream<List<AttendanceGuest>> watchAttendanceGuests(int attendanceId) {
    return (select(attendanceGuests)
      ..where((g) => g.attendanceId.equals(attendanceId) & g.isDeleted.equals(false)))
      .watch();
  }

  Future<List<AttendanceGuest>> getAttendanceGuests(int attendanceId) {
    return (select(attendanceGuests)
      ..where((g) => g.attendanceId.equals(attendanceId) & g.isDeleted.equals(false)))
      .get();
  }

  Future<int> upsertAttendanceGuest(AttendanceGuestsCompanion companion) async {
    final now = DateTime.now();
    final withTimestamps = companion.copyWith(
      createdAt: Value(now),
      updatedAt: Value(now),
    );
    
    // IDがある場合は更新、ない場合は挿入
    int guestId;
    if (companion.id.present) {
      final rowsAffected = await (update(attendanceGuests)
        ..where((g) => g.id.equals(companion.id.value)))
        .write(withTimestamps);
      guestId = rowsAffected > 0 ? companion.id.value : 0;
    } else {
      guestId = await into(attendanceGuests).insert(withTimestamps);
    }

    if (guestId > 0) {
      await refreshAttendanceTotalCount(companion.attendanceId.value);
    }
    return guestId;
  }

  Future<void> deleteAttendanceGuest(int id) async {
    final guest = await (select(attendanceGuests)..where((g) => g.id.equals(id))).getSingleOrNull();
    if (guest != null) {
      final attendanceId = guest.attendanceId;
      await (update(attendanceGuests)..where((g) => g.id.equals(id))).write(AttendanceGuestsCompanion(isDeleted: const Value(true), updatedAt: Value(DateTime.now())));
      await refreshAttendanceTotalCount(attendanceId);
    }
  }

  Future<void> refreshAttendanceTotalCount(int attendanceId) async {
    // 記録を取得して簡易入力モードか確認
    final record = await (select(attendanceRecords)..where((r) => r.id.equals(attendanceId))).getSingleOrNull();
    if (record == null || record.isSummaryOnly) return;

    // メンバー数を集計
    final membersCount = await (select(attendanceMembers)
      ..where((am) => am.attendanceId.equals(attendanceId) & am.isDeleted.equals(false)))
      .get()
      .then((rows) => rows.length);
    
    // ゲスト数を集計
    final guests = await getAttendanceGuests(attendanceId);
    final guestCount = guests.fold<int>(0, (sum, g) => 
      sum + g.adultMaleCount + g.adultFemaleCount + g.childMaleCount + g.childFemaleCount);
    
    final total = membersCount + guestCount;
    
    // 親レコードを更新
    await (update(attendanceRecords)
      ..where((r) => r.id.equals(attendanceId)))
      .write(AttendanceRecordsCompanion(totalCount: Value(total), updatedAt: Value(DateTime.now())));
  }

  // ============ 同期・マージ関連 ============

  /// 他のデータベースインスタンスからデータをマージする
  Future<void> mergeRemoteDatabase(AppDatabase remoteDb) async {
    await transaction(() async {
      // 順序に注意（外部キー制約）
      // 1. マスターテーブル
      await _mergeTable(remoteDb.select(remoteDb.customCategories), customCategories, (r) => r.id);
      await _mergeTable(remoteDb.select(remoteDb.customMinistryGroups), customMinistryGroups, (r) => r.id);
      await _mergeTable(remoteDb.select(remoteDb.meetingTypes), meetingTypes, (r) => r.id);
      
      // 2. メインデータ
      await _mergeTable(remoteDb.select(remoteDb.members), members, (r) => r.id);
      await _mergeTable(remoteDb.select(remoteDb.attendanceRecords), attendanceRecords, (r) => r.id);

      // 3. 関連・中間テーブル
      await _mergeTable(remoteDb.select(remoteDb.attendanceMembers), attendanceMembers, (r) => '${r.attendanceId}-${r.memberId}');
      await _mergeTable(remoteDb.select(remoteDb.meetingRegulars), meetingRegulars, (r) => '${r.meetingTypeId}-${r.memberId}');
      await _mergeTable(remoteDb.select(remoteDb.attendanceGuests), attendanceGuests, (r) => r.id);
      
      await _mergeTable(remoteDb.select(remoteDb.memberMilestones), memberMilestones, (r) => r.id);
      await _mergeTable(remoteDb.select(remoteDb.ministryRoles), ministryRoles, (r) => r.id);
      await _mergeTable(remoteDb.select(remoteDb.familyRelationships), familyRelationships, (r) => r.id);
      await _mergeTable(remoteDb.select(remoteDb.pastoralLogs), pastoralLogs, (r) => r.id);

      // 4. 設定
      await _mergeTable(remoteDb.select(remoteDb.systemSettings), systemSettings, (r) => r.id);
    });
  }

  /// 汎用的なテーブルマージ処理
  Future<void> _mergeTable(
    Selectable<dynamic> remoteSelect,
    dynamic localTable,
    dynamic Function(dynamic) getId,
  ) async {
    final remoteRows = await remoteSelect.get();
    for (final remoteRow in remoteRows) {
      // updatedAtプロパティの有無をチェック（コンパイル時には型が不明なため動的にチェック）
      final dynamic r = remoteRow;
      final DateTime? remoteUpdated = _getUpdatedAt(r);
      
      // ローカルのレコードを取得して比較
      // 複合主キーなどの場合はgetIdで生成したキーを使用するが、
      // 基本的には upsertOnConflictUpdate で競合時のみ日時チェックする方が効率的
      // ただし、Driftの標準APIでは「条件付きupsert」は難しいため、一旦取得して比較する
      
      final id = getId(remoteRow);
      final localRow = await (select(localTable)..where((t) {
        if (id is String && id.contains('-')) {
          // 複合キーの簡易的なエミュレーション（必要に応じて詳細化）
          if (localTable is AttendanceMembers) {
            final parts = id.split('-');
            return localTable.attendanceId.equals(int.parse(parts[0])) & 
                   localTable.memberId.equals(int.parse(parts[1]));
          }
          if (localTable is MeetingRegulars) {
            final parts = id.split('-');
            return localTable.meetingTypeId.equals(int.parse(parts[0])) & 
                   localTable.memberId.equals(int.parse(parts[1]));
          }
        }
        // 通常の単一ID
        return (localTable as dynamic).id.equals(id);
      })).getSingleOrNull();

      if (localRow == null) {
        // 新規挿入
        await into(localTable).insert(remoteRow, mode: InsertMode.insertOrReplace);
      } else {
        final DateTime? localUpdated = _getUpdatedAt(localRow);
        if (remoteUpdated != null && (localUpdated == null || remoteUpdated.isAfter(localUpdated))) {
          // リモートの方が新しい場合のみ更新
          await update(localTable).replace(remoteRow);
        }
      }
    }
  }

  /// オブジェクトから updatedAt を取得するヘルパー
  DateTime? _getUpdatedAt(dynamic row) {
    try {
      return row.updatedAt as DateTime?;
    } catch (_) {
      return null;
    }
  }
}
