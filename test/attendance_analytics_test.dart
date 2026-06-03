import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart';
import 'package:shepherd/database/app_database.dart';
import 'package:shepherd/models/gender.dart';
import 'package:shepherd/models/attendance_method.dart';
import 'package:shepherd/services/attendance_analytics_service.dart';

void main() {
  late AppDatabase db;
  late AttendanceAnalyticsService service;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    service = AttendanceAnalyticsService(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('Attendance analytics logic test', () async {
    final now = DateTime.now();
    final targetMonth = DateTime(2026, 6, 1);

    // 1. 集会タイプの追加 (主日礼拝: id=1)
    await db.into(db.meetingTypes).insert(
      MeetingTypesCompanion.insert(
        id: const Value(1),
        name: '主日礼拝',
        dayOfWeek: const Value(7),
        color: const Value('#6366F1'),
        displayOrder: const Value(0),
        createdAt: now,
        updatedAt: now,
      ),
    );

    // 2. メンバーの追加
    // 男性、30代 (1990年生まれ、2026年時点で36歳)
    await db.into(db.members).insert(
      MembersCompanion.insert(
        id: const Value(1),
        name: '男性メンバー',
        gender: const Value(Gender.male),
        birthDate: Value(DateTime(1990, 5, 15)),
        isBirthYearUnknown: const Value(false),
        joinDate: now,
        createdAt: now,
        updatedAt: now,
      ),
    );

    // 女性、10代 (2010年生まれ、2026年時点で16歳)
    await db.into(db.members).insert(
      MembersCompanion.insert(
        id: const Value(2),
        name: '女性メンバー',
        gender: const Value(Gender.female),
        birthDate: Value(DateTime(2010, 8, 20)),
        isBirthYearUnknown: const Value(false),
        joinDate: now,
        createdAt: now,
        updatedAt: now,
      ),
    );

    // 性別未設定、年齢未設定
    await db.into(db.members).insert(
      MembersCompanion.insert(
        id: const Value(3),
        name: '未設定メンバー',
        gender: const Value(null),
        birthDate: const Value(null),
        isBirthYearUnknown: const Value(true),
        joinDate: now,
        createdAt: now,
        updatedAt: now,
      ),
    );

    // 3. 出席記録の追加 (2026年6月7日 日曜日)
    await db.into(db.attendanceRecords).insert(
      AttendanceRecordsCompanion.insert(
        id: const Value(10),
        meetingTypeId: 1,
        date: DateTime(2026, 6, 7),
        createdAt: now,
        updatedAt: now,
      ),
    );

    // 4. メンバーの出席詳細追加 (checkedAtを追加)
    // メンバー1: 会堂出席
    await db.into(db.attendanceMembers).insert(
      AttendanceMembersCompanion.insert(
        attendanceId: 10,
        memberId: 1,
        method: const Value(AttendanceMethod.inPerson),
        checkedAt: now,
      ),
    );

    // メンバー2: リモート出席
    await db.into(db.attendanceMembers).insert(
      AttendanceMembersCompanion.insert(
        attendanceId: 10,
        memberId: 2,
        method: const Value(AttendanceMethod.youtube),
        checkedAt: now,
      ),
    );

    // メンバー3: 会堂出席 (デフォルト)
    await db.into(db.attendanceMembers).insert(
      AttendanceMembersCompanion.insert(
        attendanceId: 10,
        memberId: 3,
        method: const Value(null),
        checkedAt: now,
      ),
    );

    // 5. ゲストの出席詳細追加 (attendanceId, guestNameはValueで包まず直接指定、adultMaleCountなどはValueで包む)
    // 大人男性: 1, 大人女性: 1, 子供男性: 1, 子供女性: 1 (大人2=30代, 子供2=10代未満に分類される)
    await db.into(db.attendanceGuests).insert(
      AttendanceGuestsCompanion.insert(
        attendanceId: 10,
        guestName: 'テストゲスト',
        adultMaleCount: const Value(1),
        adultFemaleCount: const Value(1),
        childMaleCount: const Value(1),
        childFemaleCount: const Value(1),
        createdAt: now,
        updatedAt: now,
      ),
    );

    // 分析の実行
    final statsList = await service.getMonthlyAnalytics(targetMonth, meetingTypeId: 1);

    expect(statsList.length, 1);
    final stats = statsList[0];

    // 会堂出席数: メンバー1(対面) + メンバー3(対面) + ゲスト4 = 6人
    expect(stats.inPersonCount, 6);
    // リモート出席数: メンバー2(youtube) = 1人
    expect(stats.remoteCount, 1);
    expect(stats.totalCount, 7);

    // 男女比:
    // 男性: メンバー1(男) + ゲスト(大人男1 + 子供男1) = 3人
    expect(stats.maleCount, 3);
    // 女性: メンバー2(女) + ゲスト(大人女1 + 子供女1) = 3人
    expect(stats.femaleCount, 3);
    // 不明: メンバー3 = 1人
    expect(stats.genderUnknownCount, 1);

    // 年齢層:
    // 30代: メンバー1(36歳) + ゲスト大人2 = 3人
    expect(stats.generationStats['30代'], 3);
    // 10代: メンバー2(16歳) = 1人
    expect(stats.generationStats['10代'], 1);
    // 10代未満: ゲスト子供2 = 2人
    expect(stats.generationStats['10代未満'], 2);
    // 未設定: メンバー3 = 1人
    expect(stats.generationStats['未設定'], 1);

    // JSON変換の検証
    final json = stats.toJson();
    expect(json['inPersonCount'], 6);
    expect(json['remoteCount'], 1);
    expect(json['totalCount'], 7);
    expect(json['genderStats']['male'], 3);
    expect(json['genderStats']['female'], 3);
    expect(json['genderStats']['unknown'], 1);
    expect(json['generationStats']['30代'], 3);
  });

  test('Member attendance history query test', () async {
    final now = DateTime.now();

    // 1. 集会タイプの追加 (主日礼拝: id=1)
    await db.into(db.meetingTypes).insert(
      MeetingTypesCompanion.insert(
        id: const Value(1),
        name: '主日礼拝',
        dayOfWeek: const Value(7),
        color: const Value('#6366F1'),
        displayOrder: const Value(0),
        createdAt: now,
        updatedAt: now,
      ),
    );

    // 2. メンバーの追加
    await db.into(db.members).insert(
      MembersCompanion.insert(
        id: const Value(1),
        name: 'テストメンバー',
        gender: const Value(Gender.male),
        joinDate: now,
        createdAt: now,
        updatedAt: now,
      ),
    );

    // 3. 出席記録の追加 (2026年6月7日 日曜日、2026年6月14日 日曜日)
    await db.into(db.attendanceRecords).insert(
      AttendanceRecordsCompanion.insert(
        id: const Value(10),
        meetingTypeId: 1,
        date: DateTime(2026, 6, 7),
        createdAt: now,
        updatedAt: now,
      ),
    );

    await db.into(db.attendanceRecords).insert(
      AttendanceRecordsCompanion.insert(
        id: const Value(11),
        meetingTypeId: 1,
        date: DateTime(2026, 6, 14),
        createdAt: now,
        updatedAt: now,
      ),
    );

    // 4. メンバーの出席詳細追加
    // 6月7日: 会堂出席、メモ「良好」
    await db.into(db.attendanceMembers).insert(
      AttendanceMembersCompanion.insert(
        attendanceId: 10,
        memberId: 1,
        method: const Value(AttendanceMethod.inPerson),
        memo: const Value('良好'),
        checkedAt: now,
      ),
    );

    // 6月14日: リモート出席(meet)
    await db.into(db.attendanceMembers).insert(
      AttendanceMembersCompanion.insert(
        attendanceId: 11,
        memberId: 1,
        method: const Value(AttendanceMethod.meet),
        memo: const Value('オンライン'),
        checkedAt: now,
      ),
    );

    // 履歴取得の実行
    final history = await db.getMemberAttendanceHistory(1);

    expect(history.length, 2);
    
    // 降順ソートのはずなので、最初が 6月14日
    expect(history[0].attendanceRecordId, 11);
    expect(history[0].date, DateTime(2026, 6, 14));
    expect(history[0].meetingName, '主日礼拝');
    expect(history[0].method, AttendanceMethod.meet);
    expect(history[0].memo, 'オンライン');

    // 2番目が 6月7日
    expect(history[1].attendanceRecordId, 10);
    expect(history[1].date, DateTime(2026, 6, 7));
    expect(history[1].meetingName, '主日礼拝');
    expect(history[1].method, AttendanceMethod.inPerson);
    expect(history[1].memo, '良好');
  });

  test('Attendance analytics logic test with periodMonths', () async {
    final now = DateTime.now();

    // 1. 集会タイプの追加 (主日礼拝: id=1)
    await db.into(db.meetingTypes).insert(
      MeetingTypesCompanion.insert(
        id: const Value(1),
        name: '主日礼拝',
        dayOfWeek: const Value(7),
        color: const Value('#6366F1'),
        displayOrder: const Value(0),
        createdAt: now,
        updatedAt: now,
      ),
    );

    // 2. メンバーの追加
    await db.into(db.members).insert(
      MembersCompanion.insert(
        id: const Value(1),
        name: 'テストメンバー',
        gender: const Value(Gender.male),
        birthDate: Value(DateTime(1990, 5, 15)),
        isBirthYearUnknown: const Value(false),
        joinDate: now,
        createdAt: now,
        updatedAt: now,
      ),
    );

    // 3. 出席記録の追加 (2026年6月7日 と 2026年5月10日)
    await db.into(db.attendanceRecords).insert(
      AttendanceRecordsCompanion.insert(
        id: const Value(10),
        meetingTypeId: 1,
        date: DateTime(2026, 6, 7),
        createdAt: now,
        updatedAt: now,
      ),
    );

    await db.into(db.attendanceRecords).insert(
      AttendanceRecordsCompanion.insert(
        id: const Value(11),
        meetingTypeId: 1,
        date: DateTime(2026, 5, 10),
        createdAt: now,
        updatedAt: now,
      ),
    );

    // メンバーの出席詳細
    await db.into(db.attendanceMembers).insert(
      AttendanceMembersCompanion.insert(
        attendanceId: 10,
        memberId: 1,
        method: const Value(AttendanceMethod.inPerson),
        checkedAt: now,
      ),
    );

    await db.into(db.attendanceMembers).insert(
      AttendanceMembersCompanion.insert(
        attendanceId: 11,
        memberId: 1,
        method: const Value(AttendanceMethod.inPerson),
        checkedAt: now,
      ),
    );

    final targetMonth = DateTime(2026, 6, 1);

    // 1ヶ月のみ
    final statsList1 = await service.getMonthlyAnalytics(targetMonth, meetingTypeId: 1, periodMonths: 1);
    expect(statsList1.length, 1);
    expect(statsList1[0].date, DateTime(2026, 6, 7));

    // 2ヶ月遡る
    final statsList2 = await service.getMonthlyAnalytics(targetMonth, meetingTypeId: 1, periodMonths: 2);
    expect(statsList2.length, 2);
    expect(statsList2[0].date, DateTime(2026, 5, 10));
    expect(statsList2[1].date, DateTime(2026, 6, 7));
  });
}
