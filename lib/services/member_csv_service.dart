import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import '../database/app_database.dart';
import '../models/member_category.dart';
import '../models/ministry_group.dart';
import '../models/gender.dart';

/// メンバーCSVインポート/エクスポートサービス
class MemberCsvService {
  static const String _header = 'No,氏名,ふりがな,電話番号,メールアドレス,住所,誕生年,誕生月日,受洗年,受洗月日,メンバー種別,性別,区分,好きな讃美歌,召天年,召天月日,教会員になった年,教会員になった月日,備考';
  static const String _sampleRow = 'サンプル,江戸 太郎,えど たろう,012-345-6789,edo-tarou@gmail.com,,1977,0325,2000,1102,現住陪餐会員,男性,壮年,,,,,,';

  /// テンプレートCSVを生成
  String generateTemplate() {
    return '$_header\n$_sampleRow\n';
  }

  /// メンバーリストをCSVにエクスポート
  String exportMembers(List<Member> members) {
    final buffer = StringBuffer();
    buffer.writeln(_header);
    buffer.writeln(_sampleRow);

    for (int i = 0; i < members.length; i++) {
      final m = members[i];
      final row = _memberToRow(i + 1, m);
      buffer.writeln(row);
    }

    return buffer.toString();
  }

  /// CSVからメンバーリストをパース（3行目以降）
  List<MembersCompanion> parseMembers(String csvContent) {
    final lines = const LineSplitter().convert(csvContent);
    final members = <MembersCompanion>[];

    // 3行目（インデックス2）から処理
    for (int i = 2; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      final fields = _parseCsvLine(line);
      if (fields.length < 19) continue; // 不完全な行はスキップ

      final companion = _rowToMember(fields);
      if (companion != null) {
        members.add(companion);
      }
    }

    return members;
  }

  String _memberToRow(int no, Member m) {
    final fields = <String>[
      no.toString(),
      _escapeField(m.name),
      _escapeField(m.furigana ?? ''),
      _escapeField(m.phoneNumber ?? ''),
      _escapeField(m.email ?? ''),
      _escapeField(m.address ?? ''),
      _formatYear(m.birthDate),
      _formatMonthDay(m.birthDate),
      _formatYear(m.baptismDate),
      _formatMonthDay(m.baptismDate),
      m.category?.label ?? '',
      m.gender?.label ?? '',
      m.ministryGroup?.label ?? '',
      _escapeField(m.favoriteHymn ?? ''),
      _formatYear(m.deathDate),
      _formatMonthDay(m.deathDate),
      _formatYear(m.joinedAt),
      _formatMonthDay(m.joinedAt),
      _escapeField(m.notes ?? ''),
    ];
    return fields.join(',');
  }

  MembersCompanion? _rowToMember(List<String> fields) {
    // fields[0] = No (無視)
    final name = fields[1].trim();
    if (name.isEmpty || name == 'サンプル') return null;

    final furigana = fields[2].trim();
    final phone = fields[3].trim();
    final email = fields[4].trim();
    final address = fields[5].trim();
    final birthDate = _parseDate(fields[6], fields[7]);
    final baptismDate = _parseDate(fields[8], fields[9]);
    final category = _parseCategory(fields[10]);
    final gender = _parseGender(fields[11]);
    final group = _parseMinistryGroup(fields[12]);
    final hymn = fields[13].trim();
    final deathDate = _parseDate(fields[14], fields[15]);
    final joinedAt = _parseDate(fields[16], fields[17]);
    final notes = fields.length > 18 ? fields[18].trim() : '';
    final now = DateTime.now();

    return MembersCompanion.insert(
      name: name,
      furigana: Value(furigana.isEmpty ? null : furigana),
      phoneNumber: Value(phone.isEmpty ? null : phone),
      email: Value(email.isEmpty ? null : email),
      address: Value(address.isEmpty ? null : address),
      birthDate: Value(birthDate),
      baptismDate: Value(baptismDate),
      category: Value(category),
      gender: Value(gender),
      ministryGroup: Value(group),
      favoriteHymn: Value(hymn.isEmpty ? null : hymn),
      deathDate: Value(deathDate),
      joinedAt: Value(joinedAt),
      notes: Value(notes.isEmpty ? null : notes),
      joinDate: now,
      createdAt: now,
      updatedAt: now,
    );
  }

  // CSVの1行をパース（カンマ区切り、ダブルクォート対応）
  List<String> _parseCsvLine(String line) {
    final fields = <String>[];
    final buffer = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final char = line[i];
      if (char == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          buffer.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (char == ',' && !inQuotes) {
        fields.add(buffer.toString());
        buffer.clear();
      } else {
        buffer.write(char);
      }
    }
    fields.add(buffer.toString());

    return fields;
  }

  String _escapeField(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  String _formatYear(DateTime? date) {
    if (date == null) return '';
    return date.year.toString();
  }

  String _formatMonthDay(DateTime? date) {
    if (date == null) return '';
    return DateFormat('MMdd').format(date);
  }

  DateTime? _parseDate(String yearStr, String monthDayStr) {
    final year = int.tryParse(yearStr.trim());
    if (year == null) return null;

    final monthDay = monthDayStr.trim().padLeft(4, '0');
    final month = int.tryParse(monthDay.substring(0, 2)) ?? 1;
    final day = int.tryParse(monthDay.substring(2, 4)) ?? 1;

    try {
      return DateTime(year, month, day);
    } catch (e) {
      return DateTime(year, 1, 1);
    }
  }

  MemberCategory? _parseCategory(String label) {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return null;
    return MemberCategory.values.where((c) => c.label == trimmed).firstOrNull;
  }

  Gender? _parseGender(String label) {
    final trimmed = label.trim().toUpperCase();
    if (trimmed.isEmpty) return null;
    
    // 男性: 男性, 男, M
    if (trimmed == '男性' || trimmed == '男' || trimmed == 'M') {
      return Gender.male;
    }
    // 女性: 女性, 女, F
    if (trimmed == '女性' || trimmed == '女' || trimmed == 'F') {
      return Gender.female;
    }
    
    return Gender.values.where((g) => g.label == label.trim()).firstOrNull;
  }

  MinistryGroup? _parseMinistryGroup(String label) {
    final trimmed = label.trim();
    if (trimmed.isEmpty) return null;
    return MinistryGroup.values.where((g) => g.label == trimmed).firstOrNull;
  }
}
