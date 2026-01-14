import 'dart:math';
import 'package:drift/drift.dart';
import '../database/app_database.dart';
import '../database/app_database.dart';
import '../models/member_category.dart';
import '../models/attendance_method.dart';

class DummyDataGenerator {
  final AppDatabase db;

  DummyDataGenerator(this.db);

  /// 全データをクリア
  Future<void> clearAll() async {
    await db.delete(db.attendanceMembers).go();
    await db.delete(db.attendanceRecords).go();
    await db.delete(db.members).go();
  }

  /// ダミーデータを生成
  Future<void> generateInBatches() async {
    await _generateMembers();
    await _generateAttendance();
  }

  Future<void> _generateMembers() async {
    final names = [
      ('佐藤', 'さとう'), ('鈴木', 'すずき'), ('高橋', 'たかはし'), ('田中', 'たなか'),
      ('伊藤', 'いとう'), ('渡辺', 'わたなべ'), ('山本', 'やまもと'), ('中村', 'なかむら'),
      ('小林', 'こばやし'), ('加藤', 'かとう')
    ];
    final firstNames = [
      ('太郎', 'たろう'), ('次郎', 'じろう'), ('花子', 'はなこ'), ('一郎', 'いちろう'),
      ('美咲', 'みさき'), ('健太', 'けんた'), ('結衣', 'ゆい'), ('翔', 'かける'),
      ('陽菜', 'ひな'), ('誠', 'まこと')
    ];

    final random = Random();
    
    // Generate 50 members
    for (var i = 0; i < 50; i++) {
      final lastName = names[random.nextInt(names.length)];
      final firstName = firstNames[random.nextInt(firstNames.length)];
      final category = MemberCategory.values[random.nextInt(MemberCategory.values.length)];
      
      await db.insertMember(MembersCompanion.insert(
        name: '${lastName.$1} ${firstName.$1}',
        furigana: Value('${lastName.$2} ${firstName.$2}'),
        category: Value(category),
        joinDate: DateTime.now().subtract(Duration(days: random.nextInt(365 * 10))),
        isActive: const Value(true),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        photoUrl: random.nextBool() ? Value('https://api.dicebear.com/7.x/avataaars/png?seed=$i') : const Value.absent(),
      ));
    }
  }

  Future<void> _generateAttendance() async {
    final members = await db.getAllActiveMembers();
    final meetingTypes = await db.getAllActiveMeetingTypes();
    if (meetingTypes.isEmpty) return;

    final random = Random();
    final now = DateTime.now();

    // Generate for last 12 weeks
    for (var i = 0; i < 12; i++) {
      final sunday = now.subtract(Duration(days: now.weekday + (7 * i)));
      
      // Sunday Service
      final type = meetingTypes.firstWhere((t) => t.name == '主日礼拝', orElse: () => meetingTypes.first);
      
      final attendeesCount = 20 + random.nextInt(20); // 20-40 attendees
      final shuffledMembers = List<Member>.from(members)..shuffle(random);
      final attendeesList = shuffledMembers.take(attendeesCount).map((m) => m.id).toList();
      
      final attendanceMap = <int, AttendanceMethod>{};
      for (final memberId in attendeesList) {
        // 80% InPerson, 10% YouTube, 10% Meet
        final r = random.nextDouble();
        if (r < 0.8) {
          attendanceMap[memberId] = AttendanceMethod.inPerson;
        } else if (r < 0.9) {
          attendanceMap[memberId] = AttendanceMethod.youtube;
        } else {
          attendanceMap[memberId] = AttendanceMethod.meet;
        }
      }

      await db.upsertAttendanceRecord(sunday, type.id, attendanceMap);
    }
  }
}
