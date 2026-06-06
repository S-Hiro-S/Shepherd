import 'package:drift/drift.dart';
import '../models/member_category.dart';
import '../models/attendance_method.dart';
import '../models/ministry_group.dart';
import '../models/gender.dart';

/// メンバー（教会員）テーブル
class Members extends Table {
  /// ID（主キー、自動インクリメント）
  IntColumn get id => integer().autoIncrement()();

  /// 氏名（必須）
  TextColumn get name => text().withLength(min: 1, max: 100)();

  /// 顔写真URL（任意）
  TextColumn get photoUrl => text().nullable()();

  /// ふりがな（任意）
  TextColumn get furigana => text().nullable()();

  /// 電話番号（任意）
  TextColumn get phoneNumber => text().nullable()();

  /// メールアドレス（任意）
  TextColumn get email => text().nullable()();

  /// 住所（任意）
  TextColumn get address => text().nullable()();

  /// 登録日
  DateTimeColumn get joinDate => dateTime()();

  /// 生年月日（任意）
  DateTimeColumn get birthDate => dateTime().nullable()();

  /// 誕生日年不明フラグ
  BoolColumn get isBirthYearUnknown => boolean().withDefault(const Constant(false))();

  /// 誕生日月日不明フラグ（年のみ判明）
  BoolColumn get isBirthDayUnknown => boolean().withDefault(const Constant(false))();

  /// 受洗日（任意）
  DateTimeColumn get baptismDate => dateTime().nullable()();

  /// 受洗日年不明フラグ
  BoolColumn get isBaptismYearUnknown => boolean().withDefault(const Constant(false))();

  /// 受洗日月日不明フラグ（年のみ判明）
  BoolColumn get isBaptismDayUnknown => boolean().withDefault(const Constant(false))();

  /// メンバー種別（任意、Enum indexで保存）
  IntColumn get category => intEnum<MemberCategory>().nullable()();

  /// 所属グループ（任意）
  IntColumn get ministryGroup => intEnum<MinistryGroup>().nullable()();

  /// 備考（任意）
  TextColumn get notes => text().nullable()();

  /// 好きな讃美歌（任意）
  TextColumn get favoriteHymn => text().nullable()();

  /// 召天日（任意）
  DateTimeColumn get deathDate => dateTime().nullable()();

  /// 別帳簿（あまり来ない人など）
  BoolColumn get isInSeparateList => boolean().withDefault(const Constant(false))();

  /// 性別（任意）
  IntColumn get gender => intEnum<Gender>().nullable()();

  /// 入会日・転入日（任意）
  DateTimeColumn get joinedAt => dateTime().nullable()();

  /// アクティブ状態
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  /// 削除フラグ（同期用）
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  /// 作成日時
  DateTimeColumn get createdAt => dateTime()();

  /// 更新日時
  DateTimeColumn get updatedAt => dateTime()();
}

/// 集会種別テーブル
class MeetingTypes extends Table {
  /// ID（主キー、自動インクリメント）
  IntColumn get id => integer().autoIncrement()();

  /// 集会名
  TextColumn get name => text().withLength(min: 1, max: 100)();

  /// 説明（任意）
  TextColumn get description => text().nullable()();

  /// 表示色（HEX形式）
  TextColumn get color => text().nullable()();

  /// 曜日設定 (1:月 ～ 7:日, null:未設定)
  IntColumn get dayOfWeek => integer().nullable()();

  /// 表示順序
  IntColumn get displayOrder => integer().withDefault(const Constant(0))();

  /// アクティブ状態
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  /// 削除フラグ（同期用）
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  /// 作成日時
  DateTimeColumn get createdAt => dateTime()();

  /// 更新日時
  DateTimeColumn get updatedAt => dateTime()();
}

/// 出席記録テーブル
class AttendanceRecords extends Table {
  /// ID（主キー、自動インクリメント）
  IntColumn get id => integer().autoIncrement()();

  /// 日付
  DateTimeColumn get date => dateTime()();

  /// 集会種別ID
  IntColumn get meetingTypeId =>
      integer().references(MeetingTypes, #id)();

  /// 備考（任意）
  TextColumn get notes => text().nullable()();

  /// 集会メモ（任意）
  TextColumn get memo => text().nullable()();

  /// 特別集会名（特別集会の場合のみ使用、通常集会はnull）
  TextColumn get specialEventName => text().nullable()();

  /// 献金額（任意）
  IntColumn get offeringAmount => integer().nullable()();

  /// 出席人数（計算値）
  IntColumn get totalCount => integer().withDefault(const Constant(0))();

  /// 簡易入力モード（人数のみ直接入力、メンバー操作で変更しない）
  BoolColumn get isSummaryOnly => boolean().withDefault(const Constant(false))();

  /// 手動入力時の大人人数
  IntColumn get manualAdultCount => integer().nullable()();

  /// 手動入力時の子供人数
  IntColumn get manualChildCount => integer().nullable()();

  /// 同期管理用（将来用）
  TextColumn get cloudDocId => text().nullable()();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();
  BoolColumn get needsSync => boolean().withDefault(const Constant(false))();

  /// 削除フラグ（同期用）
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  /// 作成日時
  DateTimeColumn get createdAt => dateTime()();

  /// 更新日時
  DateTimeColumn get updatedAt => dateTime()();

  /// 更新者（デバイスID、将来用）
  TextColumn get updatedBy => text().nullable()();
}

/// 出席メンバー中間テーブル（多対多）
class AttendanceMembers extends Table {
  /// 出席記録ID
  IntColumn get attendanceId =>
      integer().references(AttendanceRecords, #id)();

  /// メンバーID
  IntColumn get memberId => integer().references(Members, #id)();

  /// チェック日時
  DateTimeColumn get checkedAt => dateTime()();

  /// 出席方法（任意、nullの場合は会堂扱いとするか、意図的な未設定）
  IntColumn get method => intEnum<AttendanceMethod>().nullable()();

  /// 個別メモ（任意）
  TextColumn get memo => text().nullable()();

  /// 削除フラグ（同期用）
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  /// 更新日時
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {attendanceId, memberId};
}

/// 集会ごとの常連（スター）メンバーテーブル
class MeetingRegulars extends Table {
  /// 集会種別ID
  IntColumn get meetingTypeId => integer().references(MeetingTypes, #id)();

  /// メンバーID
  IntColumn get memberId => integer().references(Members, #id)();

  /// 作成日時
  DateTimeColumn get createdAt => dateTime()();

  /// 削除フラグ（同期用）
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  /// 更新日時
  DateTimeColumn get updatedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {meetingTypeId, memberId};
}

/// メンバーのライフイベント（マイルストーン）
class MemberMilestones extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get memberId => integer().references(Members, #id)();
  DateTimeColumn get date => dateTime()();
  TextColumn get title => text().withLength(min: 1, max: 100)();
  TextColumn get description => text().nullable()();
  
  DateTimeColumn get createdAt => dateTime()();
  
  /// 削除フラグ（同期用）
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  DateTimeColumn get updatedAt => dateTime()();
}

/// 奉仕履歴
class MinistryRoles extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get memberId => integer().references(Members, #id)();
  TextColumn get role => text().withLength(min: 1, max: 100)();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  
  DateTimeColumn get createdAt => dateTime()();
  
  /// 削除フラグ（同期用）
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  DateTimeColumn get updatedAt => dateTime()();
}

/// 家族関係
class FamilyRelationships extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get fromMemberId => integer().references(Members, #id)();
  IntColumn get toMemberId => integer().references(Members, #id)();
  TextColumn get relationship => text().withLength(min: 1, max: 50)(); // e.g. "Spouse", "Parent"
  
  DateTimeColumn get createdAt => dateTime()();
  
  /// 削除フラグ（同期用）
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  DateTimeColumn get updatedAt => dateTime()();
}

/// 牧会ログ
class PastoralLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get memberId => integer().references(Members, #id)();
  DateTimeColumn get recordedAt => dateTime()();
  TextColumn get content => text()();
  
  DateTimeColumn get createdAt => dateTime()();
  
  /// 削除フラグ（同期用）
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  DateTimeColumn get updatedAt => dateTime()();
}

/// カスタマイズ可能なメンバー種別テーブル
class CustomCategories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get color => text().nullable()();
  IntColumn get displayOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  
  /// 削除フラグ（同期用）
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  DateTimeColumn get updatedAt => dateTime()();
}

/// カスタマイズ可能な奉仕グループテーブル
class CustomMinistryGroups extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get color => text().nullable()();
  IntColumn get displayOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
  
  /// 削除フラグ（同期用）
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  DateTimeColumn get updatedAt => dateTime()();
}

/// ゲスト（新来者・非対面）登録テーブル
class AttendanceGuests extends Table {
  /// ID
  IntColumn get id => integer().autoIncrement()();

  /// 出席記録ID
  IntColumn get attendanceId =>
      integer().references(AttendanceRecords, #id)();

  /// ゲスト名（メモ・備忘録用）
  TextColumn get guestName => text().withLength(min: 1, max: 100)();

  /// 大人男性数
  IntColumn get adultMaleCount => integer().withDefault(const Constant(0))();

  /// 大人女性数
  IntColumn get adultFemaleCount => integer().withDefault(const Constant(0))();

  /// 子供男性数
  IntColumn get childMaleCount => integer().withDefault(const Constant(0))();

  /// 子供女性数
  IntColumn get childFemaleCount => integer().withDefault(const Constant(0))();

  /// 作成日時
  DateTimeColumn get createdAt => dateTime()();

  /// 削除フラグ（同期用）
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  /// 更新日時
  DateTimeColumn get updatedAt => dateTime()();
}

/// システム設定テーブル
class SystemSettings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get churchName => text().withDefault(const Constant('Shepherd'))();
  BoolColumn get isSetupCompleted => boolean().withDefault(const Constant(false))();

  TextColumn get inPersonLabel => text().withDefault(const Constant('会堂'))();
  TextColumn get youtubeLabel => text().withDefault(const Constant('YouTube'))();
  TextColumn get meetLabel => text().withDefault(const Constant('Meet'))();
  BoolColumn get isYoutubeEnabled => boolean().withDefault(const Constant(true))();
  BoolColumn get isMeetEnabled => boolean().withDefault(const Constant(true))();

  /// 削除フラグ（同期用）
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}
