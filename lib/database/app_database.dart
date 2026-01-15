import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables.dart';
import '../models/member_category.dart';
import '../models/attendance_method.dart';
import '../models/ministry_group.dart';
import '../models/gender.dart';
import '../models/monthly_report_item.dart';

part 'app_database.g.dart';

/// ??????????????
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
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 18;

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
              name: '????',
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
    return (select(members)..where((m) => m.isActive.equals(true))..orderBy([(m) => OrderingTerm.asc(m.name)])).get();
  }

  Stream<List<Member>> watchAllActiveMembers() {
    return (select(members)..where((m) => m.isActive.equals(true))..orderBy([(m) => OrderingTerm.asc(m.name)])).watch();
  }

  Stream<List<Member>> watchAllMembers() {
    return (select(members)..orderBy([(m) => OrderingTerm.asc(m.name)])).watch();
  }

  Future<Member?> getMemberById(int id) {
    return (select(members)..where((m) => m.id.equals(id))).getSingleOrNull();
  }

  Future<int> insertMember(MembersCompanion member) {
    return into(members).insert(member);
  }

  Future<bool> updateMember(Member member) {
    return update(members).replace(member);
  }

  Future<int> deleteMember(int id) {
    return (delete(members)..where((m) => m.id.equals(id))).go();
  }

  Future<bool> toggleMemberActive(int id, bool isActive) {
    return (update(members)..where((m) => m.id.equals(id)))
        .write(MembersCompanion(isActive: Value(isActive), updatedAt: Value(DateTime.now())))
        .then((rows) => rows > 0);
  }

  Stream<Member?> watchMemberById(int id) {
    return (select(members)..where((m) => m.id.equals(id))).watchSingleOrNull();
  }

  Future<void> updateMemberPhotoUrl(int memberId, String photoUrl) {
    return (update(members)..where((m) => m.id.equals(memberId)))
        .write(MembersCompanion(photoUrl: Value(photoUrl), updatedAt: Value(DateTime.now())));
  }

  // ============ 集会種別 ============

  Future<List<MeetingType>> getAllActiveMeetingTypes() {
    return (select(meetingTypes)..where((t) => t.isActive.equals(true))..orderBy([(t) => OrderingTerm.asc(t.displayOrder)])).get();
  }

  Stream<List<MeetingType>> watchAllActiveMeetingTypes() {
    return (select(meetingTypes)..where((t) => t.isActive.equals(true))..orderBy([(t) => OrderingTerm.asc(t.displayOrder)])).watch();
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
    return (select(meetingTypes)..where((t) => t.isActive.equals(false))..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();
  }

  Future<MeetingType?> findInactiveMeetingTypeByName(String name) {
    return (select(meetingTypes)..where((t) => t.isActive.equals(false) & t.name.equals(name))).getSingleOrNull();
  }

  Future<bool> reactivateMeetingType(int id) {
    return (update(meetingTypes)..where((t) => t.id.equals(id)))
        .write(MeetingTypesCompanion(isActive: const Value(true), updatedAt: Value(DateTime.now())))
        .then((rows) => rows > 0);
  }

  Future<void> deleteMeetingTypePermanently(int id) async {
    await transaction(() async {
      final records = await (select(attendanceRecords)..where((a) => a.meetingTypeId.equals(id))).get();
      for (final record in records) {
        await (delete(attendanceMembers)..where((m) => m.attendanceId.equals(record.id))).go();
      }
      await (delete(attendanceRecords)..where((a) => a.meetingTypeId.equals(id))).go();
      await (delete(meetingRegulars)..where((r) => r.meetingTypeId.equals(id))).go();
      await (delete(meetingTypes)..where((t) => t.id.equals(id))).go();
    });
  }

  // ============ ?????????? ============

  Stream<List<CustomCategory>> watchActiveCategories() {
    return (select(customCategories)..where((c) => c.isActive.equals(true))..orderBy([(c) => OrderingTerm.asc(c.displayOrder)])).watch();
  }

  Stream<List<CustomCategory>> watchInactiveCategories() {
    return (select(customCategories)..where((c) => c.isActive.equals(false))..orderBy([(c) => OrderingTerm.asc(c.name)])).watch();
  }

  Future<List<CustomCategory>> getActiveCategories() {
    return (select(customCategories)..where((c) => c.isActive.equals(true))..orderBy([(c) => OrderingTerm.asc(c.displayOrder)])).get();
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
    return (select(customCategories)..where((c) => c.isActive.equals(false) & c.name.equals(name))).getSingleOrNull();
  }

  // ============ ???????????? ============

  Stream<List<CustomMinistryGroup>> watchActiveMinistryGroups() {
    return (select(customMinistryGroups)..where((g) => g.isActive.equals(true))..orderBy([(g) => OrderingTerm.asc(g.displayOrder)])).watch();
  }

  Stream<List<CustomMinistryGroup>> watchInactiveMinistryGroups() {
    return (select(customMinistryGroups)..where((g) => g.isActive.equals(false))..orderBy([(g) => OrderingTerm.asc(g.name)])).watch();
  }

  Future<List<CustomMinistryGroup>> getActiveMinistryGroups() {
    return (select(customMinistryGroups)..where((g) => g.isActive.equals(true))..orderBy([(g) => OrderingTerm.asc(g.displayOrder)])).get();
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
    return (select(customMinistryGroups)..where((g) => g.isActive.equals(false) & g.name.equals(name))).getSingleOrNull();
  }

  // ============ ?????? ============

  Future<AttendanceRecord?> getAttendanceRecord(DateTime date, int meetingTypeId, {String? specialEventName}) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    final nextDay = dateOnly.add(const Duration(days: 1));
    final query = select(attendanceRecords)..where((r) => 
      r.date.isBiggerOrEqualValue(dateOnly) & 
      r.date.isSmallerThanValue(nextDay) & 
      r.meetingTypeId.equals(meetingTypeId) &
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
    return (select(attendanceMembers)..where((m) => m.attendanceId.equals(attendanceId))).watch();
  }

  Future<List<AttendanceMember>> getAttendanceMembersForRecord(int attendanceId) {
    return (select(attendanceMembers)..where((m) => m.attendanceId.equals(attendanceId))).get();
  }

  Future<void> insertAttendanceMember(AttendanceMembersCompanion member) {
    return into(attendanceMembers).insert(member);
  }

  Future<void> deleteAttendanceMember(int attendanceId, int memberId) {
    return (delete(attendanceMembers)..where((m) => m.attendanceId.equals(attendanceId) & m.memberId.equals(memberId))).go();
  }

  Future<void> updateAttendanceCount(int attendanceId) async {
    final count = await (select(attendanceMembers)..where((m) => m.attendanceId.equals(attendanceId))).get().then((list) => list.length);
    await (update(attendanceRecords)..where((r) => r.id.equals(attendanceId))).write(AttendanceRecordsCompanion(totalCount: Value(count), updatedAt: Value(DateTime.now())));
  }

  Stream<List<AttendanceRecord>> watchAttendanceRecordsForMonth(DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    return (select(attendanceRecords)..where((r) => r.date.isBiggerOrEqualValue(start) & r.date.isSmallerThanValue(end))..orderBy([(r) => OrderingTerm.desc(r.date)])).watch();
  }

  // ============ ???????? ============

  Stream<List<MeetingRegular>> watchRegularsForMeetingType(int meetingTypeId) {
    return (select(meetingRegulars)..where((r) => r.meetingTypeId.equals(meetingTypeId))).watch();
  }

  Future<List<MeetingRegular>> getRegularsForMeetingType(int meetingTypeId) {
    return (select(meetingRegulars)..where((r) => r.meetingTypeId.equals(meetingTypeId))).get();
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
    final count = await (select(members)..where((m) => m.isActive.equals(true))).get();
    return count.length;
  }

  Future<Map<MemberCategory, int>> getMemberCountByCategory() async {
    final allMembers = await (select(members)..where((m) => m.isActive.equals(true))).get();
    final Map<MemberCategory, int> counts = {};
    for (final cat in MemberCategory.values) {
      counts[cat] = allMembers.where((m) => m.category == cat).length;
    }
    return counts;
  }

  Future<double> getAverageAttendanceForMonth(DateTime month, int meetingTypeId) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    final records = await (select(attendanceRecords)..where((r) => r.date.isBiggerOrEqualValue(start) & r.date.isSmallerThanValue(end) & r.meetingTypeId.equals(meetingTypeId))).get();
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
    query.where(attendanceRecords.date.isBiggerOrEqualValue(start) & 
                attendanceRecords.date.isSmallerThanValue(end));
    query.orderBy([OrderingTerm.asc(attendanceRecords.date)]);
    
    final rows = await query.get();
    
    final List<MonthlyReportItem> results = [];
    
    for (final row in rows) {
      final record = row.readTable(attendanceRecords);
      final meetingType = row.readTableOrNull(meetingTypes);
      final meetingName = (record.specialEventName != null && record.specialEventName!.isNotEmpty) 
          ? '特別集会：${record.specialEventName}' 
          : (meetingType?.name ?? '不明な集会');
      
      // 大人・子供の人数を集計
      final membersQuery = select(attendanceMembers).join([
        innerJoin(members, members.id.equalsExp(attendanceMembers.memberId))
      ]);
      membersQuery.where(attendanceMembers.attendanceId.equals(record.id));
      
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
      
      // 合計人数はテーブルの値を優先（内訳が0でも合計は表示されるようにする）
      final total = record.totalCount > (adult + child) ? record.totalCount : (adult + child);
      
      results.add(MonthlyReportItem(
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
    return (select(attendanceRecords)..where((r) => r.date.isBiggerOrEqualValue(start) & r.date.isSmallerThanValue(end))..orderBy([(r) => OrderingTerm.asc(r.date)])).get();
  }

  // ============ ????????? ============

  Stream<List<MemberMilestone>> watchMilestonesForMember(int memberId) {
    return (select(memberMilestones)..where((m) => m.memberId.equals(memberId))..orderBy([(m) => OrderingTerm.desc(m.date)])).watch();
  }

  Future<int> insertMilestone(MemberMilestonesCompanion milestone) {
    return into(memberMilestones).insert(milestone);
  }

  Future<void> deleteMilestone(int id) {
    return (delete(memberMilestones)..where((m) => m.id.equals(id))).go();
  }

  // ============ ?????? ============

  Stream<List<MinistryRole>> watchRolesForMember(int memberId) {
    return (select(ministryRoles)..where((r) => r.memberId.equals(memberId))..orderBy([(r) => OrderingTerm.desc(r.startDate)])).watch();
  }

  Future<int> insertRole(MinistryRolesCompanion role) {
    return into(ministryRoles).insert(role);
  }

  Future<void> deleteRole(int id) {
    return (delete(ministryRoles)..where((r) => r.id.equals(id))).go();
  }

  // ============ ?????? ============

  Stream<List<FamilyRelationship>> watchFamilyForMember(int memberId) {
    return (select(familyRelationships)..where((f) => f.fromMemberId.equals(memberId) | f.toMemberId.equals(memberId))).watch();
  }

  Future<int> insertFamily(FamilyRelationshipsCompanion family) {
    return into(familyRelationships).insert(family);
  }

  Future<void> deleteFamily(int id) {
    return (delete(familyRelationships)..where((f) => f.id.equals(id))).go();
  }

  // ============ ?????? ============

  Stream<List<PastoralLog>> watchLogsForMember(int memberId) {
    return (select(pastoralLogs)..where((l) => l.memberId.equals(memberId))..orderBy([(l) => OrderingTerm.desc(l.recordedAt)])).watch();
  }

  Future<int> insertLog(PastoralLogsCompanion log) {
    return into(pastoralLogs).insert(log);
  }

  Future<void> deleteLog(int id) {
    return (delete(pastoralLogs)..where((l) => l.id.equals(id))).go();
  }

  // ============ 欠落メソッド追加 ============

  Future<List<Member>> searchMembers(String query) {
    return (select(members)
          ..where((m) => m.isActive.equals(true) & (m.name.contains(query) | m.furigana.contains(query)))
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
    return (select(attendanceRecords)..where((r) => r.date.isBiggerOrEqualValue(dateOnly) & r.date.isSmallerThanValue(nextDay) & r.meetingTypeId.equals(meetingTypeId))).watchSingleOrNull();
  }

  Stream<List<int>> watchAttendanceMemberIds(int attendanceId) {
    return (select(attendanceMembers)..where((m) => m.attendanceId.equals(attendanceId))).watch().map((list) => list.map((m) => m.memberId).toList());
  }

  Stream<List<int>> watchMeetingRegulars(int meetingTypeId) {
    return (select(meetingRegulars)..where((r) => r.meetingTypeId.equals(meetingTypeId))).watch().map((list) => list.map((r) => r.memberId).toList());
  }

  Future<void> upsertAttendanceRecord(DateTime date, int meetingTypeId, Map<int, AttendanceMethod> attendanceMap, {String? memo, String? specialEventName, int? offeringAmount, bool updateAttendanceMembers = true}) async {
    await transaction(() async {
      final dateOnly = DateTime(date.year, date.month, date.day);
      final existing = await getAttendanceRecord(dateOnly, meetingTypeId, specialEventName: specialEventName);
      int recordId;
      final now = DateTime.now();
      if (existing != null) {
        recordId = existing.id;
        if (updateAttendanceMembers) {
          await (delete(attendanceMembers)..where((m) => m.attendanceId.equals(recordId))).go();
        }
        await (update(attendanceRecords)..where((r) => r.id.equals(recordId))).write(AttendanceRecordsCompanion(
          memo: Value(memo),
          specialEventName: Value(specialEventName),
          offeringAmount: Value(offeringAmount),
          updatedAt: Value(now),
        ));
      } else {
        recordId = await into(attendanceRecords).insert(AttendanceRecordsCompanion.insert(
          date: dateOnly, 
          meetingTypeId: meetingTypeId, 
          memo: Value(memo),
          specialEventName: Value(specialEventName),
          offeringAmount: Value(offeringAmount),
          totalCount: const Value(0), 
          createdAt: now, 
          updatedAt: now,
        ));
      }
      if (updateAttendanceMembers) {
        for (final entry in attendanceMap.entries) {
          await into(attendanceMembers).insert(AttendanceMembersCompanion.insert(
            attendanceId: recordId, 
            memberId: entry.key, 
            checkedAt: now, 
            method: Value(entry.value),
          ));
        }
      }
      // メンバー情報の更新を行う場合のみ、人数を最新の状態に更新
      if (updateAttendanceMembers && attendanceMap.isNotEmpty) {
        await (update(attendanceRecords)..where((r) => r.id.equals(recordId))).write(AttendanceRecordsCompanion(
          totalCount: Value(attendanceMap.length), 
          updatedAt: Value(now),
        ));
      }
    });
  }

  Future<Map<int, AttendanceMethod>> getAttendanceDetails(int attendanceId) async {
    final list = await (select(attendanceMembers)..where((m) => m.attendanceId.equals(attendanceId))).get();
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
    return (select(attendanceRecords)..orderBy([(r) => OrderingTerm.desc(r.date)])..limit(limit)).get();
  }

  Future<List<AttendanceRecord>> getThisWeekAttendanceRecords() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final start = DateTime(weekStart.year, weekStart.month, weekStart.day);
    return (select(attendanceRecords)..where((r) => r.date.isBiggerOrEqualValue(start))..orderBy([(r) => OrderingTerm.desc(r.date)])).get();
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
    return (delete(ministryRoles)..where((r) => r.id.equals(id))).go();
  }

  Future<int> insertFamilyRelationship(FamilyRelationshipsCompanion family) {
    return into(familyRelationships).insert(family);
  }

  Future<void> deleteFamilyRelationship(int id) {
    return (delete(familyRelationships)..where((f) => f.id.equals(id))).go();
  }

  Future<int> insertPastoralLog(PastoralLogsCompanion log) {
    return into(pastoralLogs).insert(log);
  }

  Future<Map<MemberCategory, int>> getMemberCountsByCategory() async {
    final allMembers = await (select(members)..where((m) => m.isActive.equals(true))).get();
    final Map<MemberCategory, int> counts = {};
    for (final cat in MemberCategory.values) {
      counts[cat] = allMembers.where((m) => m.category == cat).length;
    }
    return counts;
  }

  Future<Map<MinistryGroup, int>> getMemberCountsByGroup() async {
    final allMembers = await (select(members)..where((m) => m.isActive.equals(true))).get();
    final Map<MinistryGroup, int> counts = {};
    for (final grp in MinistryGroup.values) {
      counts[grp] = allMembers.where((m) => m.ministryGroup == grp).length;
    }
    return counts;
  }

  Future<Map<Gender, int>> getMemberCountsByGender() async {
    final allMembers = await (select(members)..where((m) => m.isActive.equals(true))).get();
    final Map<Gender, int> counts = {};
    for (final gender in Gender.values) {
      counts[gender] = allMembers.where((m) => m.gender == gender).length;
    }
    return counts;
  }

  Future<Map<int, double>> getAverageAttendanceByMeetingType(DateTime start, DateTime end) async {
    final records = await (select(attendanceRecords)..where((r) => r.date.isBiggerOrEqualValue(start) & r.date.isSmallerThanValue(end))).get();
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
      ..where((r) => r.date.isBiggerOrEqualValue(start) & r.date.isSmallerThanValue(end)))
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
      ..where((am) => am.attendanceId.equals(recordId)))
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
    
    return breakdown;
  }
}
