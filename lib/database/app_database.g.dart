// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MembersTable extends Members with TableInfo<$MembersTable, Member> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _photoUrlMeta =
      const VerificationMeta('photoUrl');
  @override
  late final GeneratedColumn<String> photoUrl = GeneratedColumn<String>(
      'photo_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _furiganaMeta =
      const VerificationMeta('furigana');
  @override
  late final GeneratedColumn<String> furigana = GeneratedColumn<String>(
      'furigana', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _phoneNumberMeta =
      const VerificationMeta('phoneNumber');
  @override
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
      'phone_number', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _addressMeta =
      const VerificationMeta('address');
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
      'address', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _joinDateMeta =
      const VerificationMeta('joinDate');
  @override
  late final GeneratedColumn<DateTime> joinDate = GeneratedColumn<DateTime>(
      'join_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _birthDateMeta =
      const VerificationMeta('birthDate');
  @override
  late final GeneratedColumn<DateTime> birthDate = GeneratedColumn<DateTime>(
      'birth_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _isBirthYearUnknownMeta =
      const VerificationMeta('isBirthYearUnknown');
  @override
  late final GeneratedColumn<bool> isBirthYearUnknown = GeneratedColumn<bool>(
      'is_birth_year_unknown', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_birth_year_unknown" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isBirthDayUnknownMeta =
      const VerificationMeta('isBirthDayUnknown');
  @override
  late final GeneratedColumn<bool> isBirthDayUnknown = GeneratedColumn<bool>(
      'is_birth_day_unknown', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_birth_day_unknown" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _baptismDateMeta =
      const VerificationMeta('baptismDate');
  @override
  late final GeneratedColumn<DateTime> baptismDate = GeneratedColumn<DateTime>(
      'baptism_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _isBaptismYearUnknownMeta =
      const VerificationMeta('isBaptismYearUnknown');
  @override
  late final GeneratedColumn<bool> isBaptismYearUnknown = GeneratedColumn<bool>(
      'is_baptism_year_unknown', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_baptism_year_unknown" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isBaptismDayUnknownMeta =
      const VerificationMeta('isBaptismDayUnknown');
  @override
  late final GeneratedColumn<bool> isBaptismDayUnknown = GeneratedColumn<bool>(
      'is_baptism_day_unknown', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_baptism_day_unknown" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  late final GeneratedColumnWithTypeConverter<MemberCategory?, int> category =
      GeneratedColumn<int>('category', aliasedName, true,
              type: DriftSqlType.int, requiredDuringInsert: false)
          .withConverter<MemberCategory?>($MembersTable.$convertercategoryn);
  @override
  late final GeneratedColumnWithTypeConverter<MinistryGroup?, int>
      ministryGroup = GeneratedColumn<int>('ministry_group', aliasedName, true,
              type: DriftSqlType.int, requiredDuringInsert: false)
          .withConverter<MinistryGroup?>(
              $MembersTable.$converterministryGroupn);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _favoriteHymnMeta =
      const VerificationMeta('favoriteHymn');
  @override
  late final GeneratedColumn<String> favoriteHymn = GeneratedColumn<String>(
      'favorite_hymn', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _deathDateMeta =
      const VerificationMeta('deathDate');
  @override
  late final GeneratedColumn<DateTime> deathDate = GeneratedColumn<DateTime>(
      'death_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _isInSeparateListMeta =
      const VerificationMeta('isInSeparateList');
  @override
  late final GeneratedColumn<bool> isInSeparateList = GeneratedColumn<bool>(
      'is_in_separate_list', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_in_separate_list" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  late final GeneratedColumnWithTypeConverter<Gender?, int> gender =
      GeneratedColumn<int>('gender', aliasedName, true,
              type: DriftSqlType.int, requiredDuringInsert: false)
          .withConverter<Gender?>($MembersTable.$convertergendern);
  static const VerificationMeta _joinedAtMeta =
      const VerificationMeta('joinedAt');
  @override
  late final GeneratedColumn<DateTime> joinedAt = GeneratedColumn<DateTime>(
      'joined_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        photoUrl,
        furigana,
        phoneNumber,
        email,
        address,
        joinDate,
        birthDate,
        isBirthYearUnknown,
        isBirthDayUnknown,
        baptismDate,
        isBaptismYearUnknown,
        isBaptismDayUnknown,
        category,
        ministryGroup,
        notes,
        favoriteHymn,
        deathDate,
        isInSeparateList,
        gender,
        joinedAt,
        isActive,
        isDeleted,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'members';
  @override
  VerificationContext validateIntegrity(Insertable<Member> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('photo_url')) {
      context.handle(_photoUrlMeta,
          photoUrl.isAcceptableOrUnknown(data['photo_url']!, _photoUrlMeta));
    }
    if (data.containsKey('furigana')) {
      context.handle(_furiganaMeta,
          furigana.isAcceptableOrUnknown(data['furigana']!, _furiganaMeta));
    }
    if (data.containsKey('phone_number')) {
      context.handle(
          _phoneNumberMeta,
          phoneNumber.isAcceptableOrUnknown(
              data['phone_number']!, _phoneNumberMeta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('address')) {
      context.handle(_addressMeta,
          address.isAcceptableOrUnknown(data['address']!, _addressMeta));
    }
    if (data.containsKey('join_date')) {
      context.handle(_joinDateMeta,
          joinDate.isAcceptableOrUnknown(data['join_date']!, _joinDateMeta));
    } else if (isInserting) {
      context.missing(_joinDateMeta);
    }
    if (data.containsKey('birth_date')) {
      context.handle(_birthDateMeta,
          birthDate.isAcceptableOrUnknown(data['birth_date']!, _birthDateMeta));
    }
    if (data.containsKey('is_birth_year_unknown')) {
      context.handle(
          _isBirthYearUnknownMeta,
          isBirthYearUnknown.isAcceptableOrUnknown(
              data['is_birth_year_unknown']!, _isBirthYearUnknownMeta));
    }
    if (data.containsKey('is_birth_day_unknown')) {
      context.handle(
          _isBirthDayUnknownMeta,
          isBirthDayUnknown.isAcceptableOrUnknown(
              data['is_birth_day_unknown']!, _isBirthDayUnknownMeta));
    }
    if (data.containsKey('baptism_date')) {
      context.handle(
          _baptismDateMeta,
          baptismDate.isAcceptableOrUnknown(
              data['baptism_date']!, _baptismDateMeta));
    }
    if (data.containsKey('is_baptism_year_unknown')) {
      context.handle(
          _isBaptismYearUnknownMeta,
          isBaptismYearUnknown.isAcceptableOrUnknown(
              data['is_baptism_year_unknown']!, _isBaptismYearUnknownMeta));
    }
    if (data.containsKey('is_baptism_day_unknown')) {
      context.handle(
          _isBaptismDayUnknownMeta,
          isBaptismDayUnknown.isAcceptableOrUnknown(
              data['is_baptism_day_unknown']!, _isBaptismDayUnknownMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('favorite_hymn')) {
      context.handle(
          _favoriteHymnMeta,
          favoriteHymn.isAcceptableOrUnknown(
              data['favorite_hymn']!, _favoriteHymnMeta));
    }
    if (data.containsKey('death_date')) {
      context.handle(_deathDateMeta,
          deathDate.isAcceptableOrUnknown(data['death_date']!, _deathDateMeta));
    }
    if (data.containsKey('is_in_separate_list')) {
      context.handle(
          _isInSeparateListMeta,
          isInSeparateList.isAcceptableOrUnknown(
              data['is_in_separate_list']!, _isInSeparateListMeta));
    }
    if (data.containsKey('joined_at')) {
      context.handle(_joinedAtMeta,
          joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Member map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Member(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      photoUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}photo_url']),
      furigana: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}furigana']),
      phoneNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone_number']),
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email']),
      address: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}address']),
      joinDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}join_date'])!,
      birthDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}birth_date']),
      isBirthYearUnknown: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_birth_year_unknown'])!,
      isBirthDayUnknown: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_birth_day_unknown'])!,
      baptismDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}baptism_date']),
      isBaptismYearUnknown: attachedDatabase.typeMapping.read(DriftSqlType.bool,
          data['${effectivePrefix}is_baptism_year_unknown'])!,
      isBaptismDayUnknown: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_baptism_day_unknown'])!,
      category: $MembersTable.$convertercategoryn.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}category'])),
      ministryGroup: $MembersTable.$converterministryGroupn.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.int, data['${effectivePrefix}ministry_group'])),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      favoriteHymn: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}favorite_hymn']),
      deathDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}death_date']),
      isInSeparateList: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_in_separate_list'])!,
      gender: $MembersTable.$convertergendern.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}gender'])),
      joinedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}joined_at']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $MembersTable createAlias(String alias) {
    return $MembersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MemberCategory, int, int> $convertercategory =
      const EnumIndexConverter<MemberCategory>(MemberCategory.values);
  static JsonTypeConverter2<MemberCategory?, int?, int?> $convertercategoryn =
      JsonTypeConverter2.asNullable($convertercategory);
  static JsonTypeConverter2<MinistryGroup, int, int> $converterministryGroup =
      const EnumIndexConverter<MinistryGroup>(MinistryGroup.values);
  static JsonTypeConverter2<MinistryGroup?, int?, int?>
      $converterministryGroupn =
      JsonTypeConverter2.asNullable($converterministryGroup);
  static JsonTypeConverter2<Gender, int, int> $convertergender =
      const EnumIndexConverter<Gender>(Gender.values);
  static JsonTypeConverter2<Gender?, int?, int?> $convertergendern =
      JsonTypeConverter2.asNullable($convertergender);
}

class Member extends DataClass implements Insertable<Member> {
  /// ID（主キー、自動インクリメント）
  final int id;

  /// 氏名（必須）
  final String name;

  /// 顔写真URL（任意）
  final String? photoUrl;

  /// ふりがな（任意）
  final String? furigana;

  /// 電話番号（任意）
  final String? phoneNumber;

  /// メールアドレス（任意）
  final String? email;

  /// 住所（任意）
  final String? address;

  /// 登録日
  final DateTime joinDate;

  /// 生年月日（任意）
  final DateTime? birthDate;

  /// 誕生日年不明フラグ
  final bool isBirthYearUnknown;

  /// 誕生日月日不明フラグ（年のみ判明）
  final bool isBirthDayUnknown;

  /// 受洗日（任意）
  final DateTime? baptismDate;

  /// 受洗日年不明フラグ
  final bool isBaptismYearUnknown;

  /// 受洗日月日不明フラグ（年のみ判明）
  final bool isBaptismDayUnknown;

  /// メンバー種別（任意、Enum indexで保存）
  final MemberCategory? category;

  /// 所属グループ（任意）
  final MinistryGroup? ministryGroup;

  /// 備考（任意）
  final String? notes;

  /// 好きな讃美歌（任意）
  final String? favoriteHymn;

  /// 召天日（任意）
  final DateTime? deathDate;

  /// 別帳簿（あまり来ない人など）
  final bool isInSeparateList;

  /// 性別（任意）
  final Gender? gender;

  /// 入会日・転入日（任意）
  final DateTime? joinedAt;

  /// アクティブ状態
  final bool isActive;

  /// 削除フラグ（同期用）
  final bool isDeleted;

  /// 作成日時
  final DateTime createdAt;

  /// 更新日時
  final DateTime updatedAt;
  const Member(
      {required this.id,
      required this.name,
      this.photoUrl,
      this.furigana,
      this.phoneNumber,
      this.email,
      this.address,
      required this.joinDate,
      this.birthDate,
      required this.isBirthYearUnknown,
      required this.isBirthDayUnknown,
      this.baptismDate,
      required this.isBaptismYearUnknown,
      required this.isBaptismDayUnknown,
      this.category,
      this.ministryGroup,
      this.notes,
      this.favoriteHymn,
      this.deathDate,
      required this.isInSeparateList,
      this.gender,
      this.joinedAt,
      required this.isActive,
      required this.isDeleted,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || photoUrl != null) {
      map['photo_url'] = Variable<String>(photoUrl);
    }
    if (!nullToAbsent || furigana != null) {
      map['furigana'] = Variable<String>(furigana);
    }
    if (!nullToAbsent || phoneNumber != null) {
      map['phone_number'] = Variable<String>(phoneNumber);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    map['join_date'] = Variable<DateTime>(joinDate);
    if (!nullToAbsent || birthDate != null) {
      map['birth_date'] = Variable<DateTime>(birthDate);
    }
    map['is_birth_year_unknown'] = Variable<bool>(isBirthYearUnknown);
    map['is_birth_day_unknown'] = Variable<bool>(isBirthDayUnknown);
    if (!nullToAbsent || baptismDate != null) {
      map['baptism_date'] = Variable<DateTime>(baptismDate);
    }
    map['is_baptism_year_unknown'] = Variable<bool>(isBaptismYearUnknown);
    map['is_baptism_day_unknown'] = Variable<bool>(isBaptismDayUnknown);
    if (!nullToAbsent || category != null) {
      map['category'] =
          Variable<int>($MembersTable.$convertercategoryn.toSql(category));
    }
    if (!nullToAbsent || ministryGroup != null) {
      map['ministry_group'] = Variable<int>(
          $MembersTable.$converterministryGroupn.toSql(ministryGroup));
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || favoriteHymn != null) {
      map['favorite_hymn'] = Variable<String>(favoriteHymn);
    }
    if (!nullToAbsent || deathDate != null) {
      map['death_date'] = Variable<DateTime>(deathDate);
    }
    map['is_in_separate_list'] = Variable<bool>(isInSeparateList);
    if (!nullToAbsent || gender != null) {
      map['gender'] =
          Variable<int>($MembersTable.$convertergendern.toSql(gender));
    }
    if (!nullToAbsent || joinedAt != null) {
      map['joined_at'] = Variable<DateTime>(joinedAt);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MembersCompanion toCompanion(bool nullToAbsent) {
    return MembersCompanion(
      id: Value(id),
      name: Value(name),
      photoUrl: photoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(photoUrl),
      furigana: furigana == null && nullToAbsent
          ? const Value.absent()
          : Value(furigana),
      phoneNumber: phoneNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneNumber),
      email:
          email == null && nullToAbsent ? const Value.absent() : Value(email),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      joinDate: Value(joinDate),
      birthDate: birthDate == null && nullToAbsent
          ? const Value.absent()
          : Value(birthDate),
      isBirthYearUnknown: Value(isBirthYearUnknown),
      isBirthDayUnknown: Value(isBirthDayUnknown),
      baptismDate: baptismDate == null && nullToAbsent
          ? const Value.absent()
          : Value(baptismDate),
      isBaptismYearUnknown: Value(isBaptismYearUnknown),
      isBaptismDayUnknown: Value(isBaptismDayUnknown),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      ministryGroup: ministryGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(ministryGroup),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      favoriteHymn: favoriteHymn == null && nullToAbsent
          ? const Value.absent()
          : Value(favoriteHymn),
      deathDate: deathDate == null && nullToAbsent
          ? const Value.absent()
          : Value(deathDate),
      isInSeparateList: Value(isInSeparateList),
      gender:
          gender == null && nullToAbsent ? const Value.absent() : Value(gender),
      joinedAt: joinedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(joinedAt),
      isActive: Value(isActive),
      isDeleted: Value(isDeleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Member.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Member(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      photoUrl: serializer.fromJson<String?>(json['photoUrl']),
      furigana: serializer.fromJson<String?>(json['furigana']),
      phoneNumber: serializer.fromJson<String?>(json['phoneNumber']),
      email: serializer.fromJson<String?>(json['email']),
      address: serializer.fromJson<String?>(json['address']),
      joinDate: serializer.fromJson<DateTime>(json['joinDate']),
      birthDate: serializer.fromJson<DateTime?>(json['birthDate']),
      isBirthYearUnknown: serializer.fromJson<bool>(json['isBirthYearUnknown']),
      isBirthDayUnknown: serializer.fromJson<bool>(json['isBirthDayUnknown']),
      baptismDate: serializer.fromJson<DateTime?>(json['baptismDate']),
      isBaptismYearUnknown:
          serializer.fromJson<bool>(json['isBaptismYearUnknown']),
      isBaptismDayUnknown:
          serializer.fromJson<bool>(json['isBaptismDayUnknown']),
      category: $MembersTable.$convertercategoryn
          .fromJson(serializer.fromJson<int?>(json['category'])),
      ministryGroup: $MembersTable.$converterministryGroupn
          .fromJson(serializer.fromJson<int?>(json['ministryGroup'])),
      notes: serializer.fromJson<String?>(json['notes']),
      favoriteHymn: serializer.fromJson<String?>(json['favoriteHymn']),
      deathDate: serializer.fromJson<DateTime?>(json['deathDate']),
      isInSeparateList: serializer.fromJson<bool>(json['isInSeparateList']),
      gender: $MembersTable.$convertergendern
          .fromJson(serializer.fromJson<int?>(json['gender'])),
      joinedAt: serializer.fromJson<DateTime?>(json['joinedAt']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'photoUrl': serializer.toJson<String?>(photoUrl),
      'furigana': serializer.toJson<String?>(furigana),
      'phoneNumber': serializer.toJson<String?>(phoneNumber),
      'email': serializer.toJson<String?>(email),
      'address': serializer.toJson<String?>(address),
      'joinDate': serializer.toJson<DateTime>(joinDate),
      'birthDate': serializer.toJson<DateTime?>(birthDate),
      'isBirthYearUnknown': serializer.toJson<bool>(isBirthYearUnknown),
      'isBirthDayUnknown': serializer.toJson<bool>(isBirthDayUnknown),
      'baptismDate': serializer.toJson<DateTime?>(baptismDate),
      'isBaptismYearUnknown': serializer.toJson<bool>(isBaptismYearUnknown),
      'isBaptismDayUnknown': serializer.toJson<bool>(isBaptismDayUnknown),
      'category': serializer
          .toJson<int?>($MembersTable.$convertercategoryn.toJson(category)),
      'ministryGroup': serializer.toJson<int?>(
          $MembersTable.$converterministryGroupn.toJson(ministryGroup)),
      'notes': serializer.toJson<String?>(notes),
      'favoriteHymn': serializer.toJson<String?>(favoriteHymn),
      'deathDate': serializer.toJson<DateTime?>(deathDate),
      'isInSeparateList': serializer.toJson<bool>(isInSeparateList),
      'gender': serializer
          .toJson<int?>($MembersTable.$convertergendern.toJson(gender)),
      'joinedAt': serializer.toJson<DateTime?>(joinedAt),
      'isActive': serializer.toJson<bool>(isActive),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Member copyWith(
          {int? id,
          String? name,
          Value<String?> photoUrl = const Value.absent(),
          Value<String?> furigana = const Value.absent(),
          Value<String?> phoneNumber = const Value.absent(),
          Value<String?> email = const Value.absent(),
          Value<String?> address = const Value.absent(),
          DateTime? joinDate,
          Value<DateTime?> birthDate = const Value.absent(),
          bool? isBirthYearUnknown,
          bool? isBirthDayUnknown,
          Value<DateTime?> baptismDate = const Value.absent(),
          bool? isBaptismYearUnknown,
          bool? isBaptismDayUnknown,
          Value<MemberCategory?> category = const Value.absent(),
          Value<MinistryGroup?> ministryGroup = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          Value<String?> favoriteHymn = const Value.absent(),
          Value<DateTime?> deathDate = const Value.absent(),
          bool? isInSeparateList,
          Value<Gender?> gender = const Value.absent(),
          Value<DateTime?> joinedAt = const Value.absent(),
          bool? isActive,
          bool? isDeleted,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      Member(
        id: id ?? this.id,
        name: name ?? this.name,
        photoUrl: photoUrl.present ? photoUrl.value : this.photoUrl,
        furigana: furigana.present ? furigana.value : this.furigana,
        phoneNumber: phoneNumber.present ? phoneNumber.value : this.phoneNumber,
        email: email.present ? email.value : this.email,
        address: address.present ? address.value : this.address,
        joinDate: joinDate ?? this.joinDate,
        birthDate: birthDate.present ? birthDate.value : this.birthDate,
        isBirthYearUnknown: isBirthYearUnknown ?? this.isBirthYearUnknown,
        isBirthDayUnknown: isBirthDayUnknown ?? this.isBirthDayUnknown,
        baptismDate: baptismDate.present ? baptismDate.value : this.baptismDate,
        isBaptismYearUnknown: isBaptismYearUnknown ?? this.isBaptismYearUnknown,
        isBaptismDayUnknown: isBaptismDayUnknown ?? this.isBaptismDayUnknown,
        category: category.present ? category.value : this.category,
        ministryGroup:
            ministryGroup.present ? ministryGroup.value : this.ministryGroup,
        notes: notes.present ? notes.value : this.notes,
        favoriteHymn:
            favoriteHymn.present ? favoriteHymn.value : this.favoriteHymn,
        deathDate: deathDate.present ? deathDate.value : this.deathDate,
        isInSeparateList: isInSeparateList ?? this.isInSeparateList,
        gender: gender.present ? gender.value : this.gender,
        joinedAt: joinedAt.present ? joinedAt.value : this.joinedAt,
        isActive: isActive ?? this.isActive,
        isDeleted: isDeleted ?? this.isDeleted,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Member copyWithCompanion(MembersCompanion data) {
    return Member(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      photoUrl: data.photoUrl.present ? data.photoUrl.value : this.photoUrl,
      furigana: data.furigana.present ? data.furigana.value : this.furigana,
      phoneNumber:
          data.phoneNumber.present ? data.phoneNumber.value : this.phoneNumber,
      email: data.email.present ? data.email.value : this.email,
      address: data.address.present ? data.address.value : this.address,
      joinDate: data.joinDate.present ? data.joinDate.value : this.joinDate,
      birthDate: data.birthDate.present ? data.birthDate.value : this.birthDate,
      isBirthYearUnknown: data.isBirthYearUnknown.present
          ? data.isBirthYearUnknown.value
          : this.isBirthYearUnknown,
      isBirthDayUnknown: data.isBirthDayUnknown.present
          ? data.isBirthDayUnknown.value
          : this.isBirthDayUnknown,
      baptismDate:
          data.baptismDate.present ? data.baptismDate.value : this.baptismDate,
      isBaptismYearUnknown: data.isBaptismYearUnknown.present
          ? data.isBaptismYearUnknown.value
          : this.isBaptismYearUnknown,
      isBaptismDayUnknown: data.isBaptismDayUnknown.present
          ? data.isBaptismDayUnknown.value
          : this.isBaptismDayUnknown,
      category: data.category.present ? data.category.value : this.category,
      ministryGroup: data.ministryGroup.present
          ? data.ministryGroup.value
          : this.ministryGroup,
      notes: data.notes.present ? data.notes.value : this.notes,
      favoriteHymn: data.favoriteHymn.present
          ? data.favoriteHymn.value
          : this.favoriteHymn,
      deathDate: data.deathDate.present ? data.deathDate.value : this.deathDate,
      isInSeparateList: data.isInSeparateList.present
          ? data.isInSeparateList.value
          : this.isInSeparateList,
      gender: data.gender.present ? data.gender.value : this.gender,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Member(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('furigana: $furigana, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('email: $email, ')
          ..write('address: $address, ')
          ..write('joinDate: $joinDate, ')
          ..write('birthDate: $birthDate, ')
          ..write('isBirthYearUnknown: $isBirthYearUnknown, ')
          ..write('isBirthDayUnknown: $isBirthDayUnknown, ')
          ..write('baptismDate: $baptismDate, ')
          ..write('isBaptismYearUnknown: $isBaptismYearUnknown, ')
          ..write('isBaptismDayUnknown: $isBaptismDayUnknown, ')
          ..write('category: $category, ')
          ..write('ministryGroup: $ministryGroup, ')
          ..write('notes: $notes, ')
          ..write('favoriteHymn: $favoriteHymn, ')
          ..write('deathDate: $deathDate, ')
          ..write('isInSeparateList: $isInSeparateList, ')
          ..write('gender: $gender, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('isActive: $isActive, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        photoUrl,
        furigana,
        phoneNumber,
        email,
        address,
        joinDate,
        birthDate,
        isBirthYearUnknown,
        isBirthDayUnknown,
        baptismDate,
        isBaptismYearUnknown,
        isBaptismDayUnknown,
        category,
        ministryGroup,
        notes,
        favoriteHymn,
        deathDate,
        isInSeparateList,
        gender,
        joinedAt,
        isActive,
        isDeleted,
        createdAt,
        updatedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Member &&
          other.id == this.id &&
          other.name == this.name &&
          other.photoUrl == this.photoUrl &&
          other.furigana == this.furigana &&
          other.phoneNumber == this.phoneNumber &&
          other.email == this.email &&
          other.address == this.address &&
          other.joinDate == this.joinDate &&
          other.birthDate == this.birthDate &&
          other.isBirthYearUnknown == this.isBirthYearUnknown &&
          other.isBirthDayUnknown == this.isBirthDayUnknown &&
          other.baptismDate == this.baptismDate &&
          other.isBaptismYearUnknown == this.isBaptismYearUnknown &&
          other.isBaptismDayUnknown == this.isBaptismDayUnknown &&
          other.category == this.category &&
          other.ministryGroup == this.ministryGroup &&
          other.notes == this.notes &&
          other.favoriteHymn == this.favoriteHymn &&
          other.deathDate == this.deathDate &&
          other.isInSeparateList == this.isInSeparateList &&
          other.gender == this.gender &&
          other.joinedAt == this.joinedAt &&
          other.isActive == this.isActive &&
          other.isDeleted == this.isDeleted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MembersCompanion extends UpdateCompanion<Member> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> photoUrl;
  final Value<String?> furigana;
  final Value<String?> phoneNumber;
  final Value<String?> email;
  final Value<String?> address;
  final Value<DateTime> joinDate;
  final Value<DateTime?> birthDate;
  final Value<bool> isBirthYearUnknown;
  final Value<bool> isBirthDayUnknown;
  final Value<DateTime?> baptismDate;
  final Value<bool> isBaptismYearUnknown;
  final Value<bool> isBaptismDayUnknown;
  final Value<MemberCategory?> category;
  final Value<MinistryGroup?> ministryGroup;
  final Value<String?> notes;
  final Value<String?> favoriteHymn;
  final Value<DateTime?> deathDate;
  final Value<bool> isInSeparateList;
  final Value<Gender?> gender;
  final Value<DateTime?> joinedAt;
  final Value<bool> isActive;
  final Value<bool> isDeleted;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const MembersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.furigana = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.email = const Value.absent(),
    this.address = const Value.absent(),
    this.joinDate = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.isBirthYearUnknown = const Value.absent(),
    this.isBirthDayUnknown = const Value.absent(),
    this.baptismDate = const Value.absent(),
    this.isBaptismYearUnknown = const Value.absent(),
    this.isBaptismDayUnknown = const Value.absent(),
    this.category = const Value.absent(),
    this.ministryGroup = const Value.absent(),
    this.notes = const Value.absent(),
    this.favoriteHymn = const Value.absent(),
    this.deathDate = const Value.absent(),
    this.isInSeparateList = const Value.absent(),
    this.gender = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MembersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.photoUrl = const Value.absent(),
    this.furigana = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.email = const Value.absent(),
    this.address = const Value.absent(),
    required DateTime joinDate,
    this.birthDate = const Value.absent(),
    this.isBirthYearUnknown = const Value.absent(),
    this.isBirthDayUnknown = const Value.absent(),
    this.baptismDate = const Value.absent(),
    this.isBaptismYearUnknown = const Value.absent(),
    this.isBaptismDayUnknown = const Value.absent(),
    this.category = const Value.absent(),
    this.ministryGroup = const Value.absent(),
    this.notes = const Value.absent(),
    this.favoriteHymn = const Value.absent(),
    this.deathDate = const Value.absent(),
    this.isInSeparateList = const Value.absent(),
    this.gender = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isDeleted = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  })  : name = Value(name),
        joinDate = Value(joinDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<Member> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? photoUrl,
    Expression<String>? furigana,
    Expression<String>? phoneNumber,
    Expression<String>? email,
    Expression<String>? address,
    Expression<DateTime>? joinDate,
    Expression<DateTime>? birthDate,
    Expression<bool>? isBirthYearUnknown,
    Expression<bool>? isBirthDayUnknown,
    Expression<DateTime>? baptismDate,
    Expression<bool>? isBaptismYearUnknown,
    Expression<bool>? isBaptismDayUnknown,
    Expression<int>? category,
    Expression<int>? ministryGroup,
    Expression<String>? notes,
    Expression<String>? favoriteHymn,
    Expression<DateTime>? deathDate,
    Expression<bool>? isInSeparateList,
    Expression<int>? gender,
    Expression<DateTime>? joinedAt,
    Expression<bool>? isActive,
    Expression<bool>? isDeleted,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (photoUrl != null) 'photo_url': photoUrl,
      if (furigana != null) 'furigana': furigana,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (email != null) 'email': email,
      if (address != null) 'address': address,
      if (joinDate != null) 'join_date': joinDate,
      if (birthDate != null) 'birth_date': birthDate,
      if (isBirthYearUnknown != null)
        'is_birth_year_unknown': isBirthYearUnknown,
      if (isBirthDayUnknown != null) 'is_birth_day_unknown': isBirthDayUnknown,
      if (baptismDate != null) 'baptism_date': baptismDate,
      if (isBaptismYearUnknown != null)
        'is_baptism_year_unknown': isBaptismYearUnknown,
      if (isBaptismDayUnknown != null)
        'is_baptism_day_unknown': isBaptismDayUnknown,
      if (category != null) 'category': category,
      if (ministryGroup != null) 'ministry_group': ministryGroup,
      if (notes != null) 'notes': notes,
      if (favoriteHymn != null) 'favorite_hymn': favoriteHymn,
      if (deathDate != null) 'death_date': deathDate,
      if (isInSeparateList != null) 'is_in_separate_list': isInSeparateList,
      if (gender != null) 'gender': gender,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (isActive != null) 'is_active': isActive,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MembersCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String?>? photoUrl,
      Value<String?>? furigana,
      Value<String?>? phoneNumber,
      Value<String?>? email,
      Value<String?>? address,
      Value<DateTime>? joinDate,
      Value<DateTime?>? birthDate,
      Value<bool>? isBirthYearUnknown,
      Value<bool>? isBirthDayUnknown,
      Value<DateTime?>? baptismDate,
      Value<bool>? isBaptismYearUnknown,
      Value<bool>? isBaptismDayUnknown,
      Value<MemberCategory?>? category,
      Value<MinistryGroup?>? ministryGroup,
      Value<String?>? notes,
      Value<String?>? favoriteHymn,
      Value<DateTime?>? deathDate,
      Value<bool>? isInSeparateList,
      Value<Gender?>? gender,
      Value<DateTime?>? joinedAt,
      Value<bool>? isActive,
      Value<bool>? isDeleted,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return MembersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      furigana: furigana ?? this.furigana,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      address: address ?? this.address,
      joinDate: joinDate ?? this.joinDate,
      birthDate: birthDate ?? this.birthDate,
      isBirthYearUnknown: isBirthYearUnknown ?? this.isBirthYearUnknown,
      isBirthDayUnknown: isBirthDayUnknown ?? this.isBirthDayUnknown,
      baptismDate: baptismDate ?? this.baptismDate,
      isBaptismYearUnknown: isBaptismYearUnknown ?? this.isBaptismYearUnknown,
      isBaptismDayUnknown: isBaptismDayUnknown ?? this.isBaptismDayUnknown,
      category: category ?? this.category,
      ministryGroup: ministryGroup ?? this.ministryGroup,
      notes: notes ?? this.notes,
      favoriteHymn: favoriteHymn ?? this.favoriteHymn,
      deathDate: deathDate ?? this.deathDate,
      isInSeparateList: isInSeparateList ?? this.isInSeparateList,
      gender: gender ?? this.gender,
      joinedAt: joinedAt ?? this.joinedAt,
      isActive: isActive ?? this.isActive,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (photoUrl.present) {
      map['photo_url'] = Variable<String>(photoUrl.value);
    }
    if (furigana.present) {
      map['furigana'] = Variable<String>(furigana.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (joinDate.present) {
      map['join_date'] = Variable<DateTime>(joinDate.value);
    }
    if (birthDate.present) {
      map['birth_date'] = Variable<DateTime>(birthDate.value);
    }
    if (isBirthYearUnknown.present) {
      map['is_birth_year_unknown'] = Variable<bool>(isBirthYearUnknown.value);
    }
    if (isBirthDayUnknown.present) {
      map['is_birth_day_unknown'] = Variable<bool>(isBirthDayUnknown.value);
    }
    if (baptismDate.present) {
      map['baptism_date'] = Variable<DateTime>(baptismDate.value);
    }
    if (isBaptismYearUnknown.present) {
      map['is_baptism_year_unknown'] =
          Variable<bool>(isBaptismYearUnknown.value);
    }
    if (isBaptismDayUnknown.present) {
      map['is_baptism_day_unknown'] = Variable<bool>(isBaptismDayUnknown.value);
    }
    if (category.present) {
      map['category'] = Variable<int>(
          $MembersTable.$convertercategoryn.toSql(category.value));
    }
    if (ministryGroup.present) {
      map['ministry_group'] = Variable<int>(
          $MembersTable.$converterministryGroupn.toSql(ministryGroup.value));
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (favoriteHymn.present) {
      map['favorite_hymn'] = Variable<String>(favoriteHymn.value);
    }
    if (deathDate.present) {
      map['death_date'] = Variable<DateTime>(deathDate.value);
    }
    if (isInSeparateList.present) {
      map['is_in_separate_list'] = Variable<bool>(isInSeparateList.value);
    }
    if (gender.present) {
      map['gender'] =
          Variable<int>($MembersTable.$convertergendern.toSql(gender.value));
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<DateTime>(joinedAt.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('furigana: $furigana, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('email: $email, ')
          ..write('address: $address, ')
          ..write('joinDate: $joinDate, ')
          ..write('birthDate: $birthDate, ')
          ..write('isBirthYearUnknown: $isBirthYearUnknown, ')
          ..write('isBirthDayUnknown: $isBirthDayUnknown, ')
          ..write('baptismDate: $baptismDate, ')
          ..write('isBaptismYearUnknown: $isBaptismYearUnknown, ')
          ..write('isBaptismDayUnknown: $isBaptismDayUnknown, ')
          ..write('category: $category, ')
          ..write('ministryGroup: $ministryGroup, ')
          ..write('notes: $notes, ')
          ..write('favoriteHymn: $favoriteHymn, ')
          ..write('deathDate: $deathDate, ')
          ..write('isInSeparateList: $isInSeparateList, ')
          ..write('gender: $gender, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('isActive: $isActive, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MeetingTypesTable extends MeetingTypes
    with TableInfo<$MeetingTypesTable, MeetingType> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeetingTypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
      'color', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _dayOfWeekMeta =
      const VerificationMeta('dayOfWeek');
  @override
  late final GeneratedColumn<int> dayOfWeek = GeneratedColumn<int>(
      'day_of_week', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _displayOrderMeta =
      const VerificationMeta('displayOrder');
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
      'display_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        description,
        color,
        dayOfWeek,
        displayOrder,
        isActive,
        isDeleted,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meeting_types';
  @override
  VerificationContext validateIntegrity(Insertable<MeetingType> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('color')) {
      context.handle(
          _colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    if (data.containsKey('day_of_week')) {
      context.handle(
          _dayOfWeekMeta,
          dayOfWeek.isAcceptableOrUnknown(
              data['day_of_week']!, _dayOfWeekMeta));
    }
    if (data.containsKey('display_order')) {
      context.handle(
          _displayOrderMeta,
          displayOrder.isAcceptableOrUnknown(
              data['display_order']!, _displayOrderMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MeetingType map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MeetingType(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      color: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}color']),
      dayOfWeek: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}day_of_week']),
      displayOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}display_order'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $MeetingTypesTable createAlias(String alias) {
    return $MeetingTypesTable(attachedDatabase, alias);
  }
}

class MeetingType extends DataClass implements Insertable<MeetingType> {
  /// ID（主キー、自動インクリメント）
  final int id;

  /// 集会名
  final String name;

  /// 説明（任意）
  final String? description;

  /// 表示色（HEX形式）
  final String? color;

  /// 曜日設定 (1:月 ～ 7:日, null:未設定)
  final int? dayOfWeek;

  /// 表示順序
  final int displayOrder;

  /// アクティブ状態
  final bool isActive;

  /// 削除フラグ（同期用）
  final bool isDeleted;

  /// 作成日時
  final DateTime createdAt;

  /// 更新日時
  final DateTime updatedAt;
  const MeetingType(
      {required this.id,
      required this.name,
      this.description,
      this.color,
      this.dayOfWeek,
      required this.displayOrder,
      required this.isActive,
      required this.isDeleted,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    if (!nullToAbsent || dayOfWeek != null) {
      map['day_of_week'] = Variable<int>(dayOfWeek);
    }
    map['display_order'] = Variable<int>(displayOrder);
    map['is_active'] = Variable<bool>(isActive);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MeetingTypesCompanion toCompanion(bool nullToAbsent) {
    return MeetingTypesCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      color:
          color == null && nullToAbsent ? const Value.absent() : Value(color),
      dayOfWeek: dayOfWeek == null && nullToAbsent
          ? const Value.absent()
          : Value(dayOfWeek),
      displayOrder: Value(displayOrder),
      isActive: Value(isActive),
      isDeleted: Value(isDeleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MeetingType.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MeetingType(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      color: serializer.fromJson<String?>(json['color']),
      dayOfWeek: serializer.fromJson<int?>(json['dayOfWeek']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'color': serializer.toJson<String?>(color),
      'dayOfWeek': serializer.toJson<int?>(dayOfWeek),
      'displayOrder': serializer.toJson<int>(displayOrder),
      'isActive': serializer.toJson<bool>(isActive),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MeetingType copyWith(
          {int? id,
          String? name,
          Value<String?> description = const Value.absent(),
          Value<String?> color = const Value.absent(),
          Value<int?> dayOfWeek = const Value.absent(),
          int? displayOrder,
          bool? isActive,
          bool? isDeleted,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      MeetingType(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description.present ? description.value : this.description,
        color: color.present ? color.value : this.color,
        dayOfWeek: dayOfWeek.present ? dayOfWeek.value : this.dayOfWeek,
        displayOrder: displayOrder ?? this.displayOrder,
        isActive: isActive ?? this.isActive,
        isDeleted: isDeleted ?? this.isDeleted,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  MeetingType copyWithCompanion(MeetingTypesCompanion data) {
    return MeetingType(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description:
          data.description.present ? data.description.value : this.description,
      color: data.color.present ? data.color.value : this.color,
      dayOfWeek: data.dayOfWeek.present ? data.dayOfWeek.value : this.dayOfWeek,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MeetingType(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('color: $color, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('isActive: $isActive, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, description, color, dayOfWeek,
      displayOrder, isActive, isDeleted, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MeetingType &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.color == this.color &&
          other.dayOfWeek == this.dayOfWeek &&
          other.displayOrder == this.displayOrder &&
          other.isActive == this.isActive &&
          other.isDeleted == this.isDeleted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MeetingTypesCompanion extends UpdateCompanion<MeetingType> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<String?> color;
  final Value<int?> dayOfWeek;
  final Value<int> displayOrder;
  final Value<bool> isActive;
  final Value<bool> isDeleted;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const MeetingTypesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.color = const Value.absent(),
    this.dayOfWeek = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MeetingTypesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.color = const Value.absent(),
    this.dayOfWeek = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isDeleted = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  })  : name = Value(name),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<MeetingType> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? color,
    Expression<int>? dayOfWeek,
    Expression<int>? displayOrder,
    Expression<bool>? isActive,
    Expression<bool>? isDeleted,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (color != null) 'color': color,
      if (dayOfWeek != null) 'day_of_week': dayOfWeek,
      if (displayOrder != null) 'display_order': displayOrder,
      if (isActive != null) 'is_active': isActive,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MeetingTypesCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String?>? description,
      Value<String?>? color,
      Value<int?>? dayOfWeek,
      Value<int>? displayOrder,
      Value<bool>? isActive,
      Value<bool>? isDeleted,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return MeetingTypesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      displayOrder: displayOrder ?? this.displayOrder,
      isActive: isActive ?? this.isActive,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (dayOfWeek.present) {
      map['day_of_week'] = Variable<int>(dayOfWeek.value);
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeetingTypesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('color: $color, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('isActive: $isActive, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AttendanceRecordsTable extends AttendanceRecords
    with TableInfo<$AttendanceRecordsTable, AttendanceRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _meetingTypeIdMeta =
      const VerificationMeta('meetingTypeId');
  @override
  late final GeneratedColumn<int> meetingTypeId = GeneratedColumn<int>(
      'meeting_type_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES meeting_types (id)'));
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  @override
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
      'memo', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _specialEventNameMeta =
      const VerificationMeta('specialEventName');
  @override
  late final GeneratedColumn<String> specialEventName = GeneratedColumn<String>(
      'special_event_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _offeringAmountMeta =
      const VerificationMeta('offeringAmount');
  @override
  late final GeneratedColumn<int> offeringAmount = GeneratedColumn<int>(
      'offering_amount', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _totalCountMeta =
      const VerificationMeta('totalCount');
  @override
  late final GeneratedColumn<int> totalCount = GeneratedColumn<int>(
      'total_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isSummaryOnlyMeta =
      const VerificationMeta('isSummaryOnly');
  @override
  late final GeneratedColumn<bool> isSummaryOnly = GeneratedColumn<bool>(
      'is_summary_only', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_summary_only" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _manualAdultCountMeta =
      const VerificationMeta('manualAdultCount');
  @override
  late final GeneratedColumn<int> manualAdultCount = GeneratedColumn<int>(
      'manual_adult_count', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _manualChildCountMeta =
      const VerificationMeta('manualChildCount');
  @override
  late final GeneratedColumn<int> manualChildCount = GeneratedColumn<int>(
      'manual_child_count', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _cloudDocIdMeta =
      const VerificationMeta('cloudDocId');
  @override
  late final GeneratedColumn<String> cloudDocId = GeneratedColumn<String>(
      'cloud_doc_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastSyncedAtMeta =
      const VerificationMeta('lastSyncedAt');
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
      'last_synced_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _needsSyncMeta =
      const VerificationMeta('needsSync');
  @override
  late final GeneratedColumn<bool> needsSync = GeneratedColumn<bool>(
      'needs_sync', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("needs_sync" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedByMeta =
      const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
      'updated_by', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        date,
        meetingTypeId,
        notes,
        memo,
        specialEventName,
        offeringAmount,
        totalCount,
        isSummaryOnly,
        manualAdultCount,
        manualChildCount,
        cloudDocId,
        lastSyncedAt,
        needsSync,
        isDeleted,
        createdAt,
        updatedAt,
        updatedBy
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_records';
  @override
  VerificationContext validateIntegrity(Insertable<AttendanceRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('meeting_type_id')) {
      context.handle(
          _meetingTypeIdMeta,
          meetingTypeId.isAcceptableOrUnknown(
              data['meeting_type_id']!, _meetingTypeIdMeta));
    } else if (isInserting) {
      context.missing(_meetingTypeIdMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('memo')) {
      context.handle(
          _memoMeta, memo.isAcceptableOrUnknown(data['memo']!, _memoMeta));
    }
    if (data.containsKey('special_event_name')) {
      context.handle(
          _specialEventNameMeta,
          specialEventName.isAcceptableOrUnknown(
              data['special_event_name']!, _specialEventNameMeta));
    }
    if (data.containsKey('offering_amount')) {
      context.handle(
          _offeringAmountMeta,
          offeringAmount.isAcceptableOrUnknown(
              data['offering_amount']!, _offeringAmountMeta));
    }
    if (data.containsKey('total_count')) {
      context.handle(
          _totalCountMeta,
          totalCount.isAcceptableOrUnknown(
              data['total_count']!, _totalCountMeta));
    }
    if (data.containsKey('is_summary_only')) {
      context.handle(
          _isSummaryOnlyMeta,
          isSummaryOnly.isAcceptableOrUnknown(
              data['is_summary_only']!, _isSummaryOnlyMeta));
    }
    if (data.containsKey('manual_adult_count')) {
      context.handle(
          _manualAdultCountMeta,
          manualAdultCount.isAcceptableOrUnknown(
              data['manual_adult_count']!, _manualAdultCountMeta));
    }
    if (data.containsKey('manual_child_count')) {
      context.handle(
          _manualChildCountMeta,
          manualChildCount.isAcceptableOrUnknown(
              data['manual_child_count']!, _manualChildCountMeta));
    }
    if (data.containsKey('cloud_doc_id')) {
      context.handle(
          _cloudDocIdMeta,
          cloudDocId.isAcceptableOrUnknown(
              data['cloud_doc_id']!, _cloudDocIdMeta));
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
          _lastSyncedAtMeta,
          lastSyncedAt.isAcceptableOrUnknown(
              data['last_synced_at']!, _lastSyncedAtMeta));
    }
    if (data.containsKey('needs_sync')) {
      context.handle(_needsSyncMeta,
          needsSync.isAcceptableOrUnknown(data['needs_sync']!, _needsSyncMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta,
          updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttendanceRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      meetingTypeId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}meeting_type_id'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      memo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}memo']),
      specialEventName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}special_event_name']),
      offeringAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}offering_amount']),
      totalCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_count'])!,
      isSummaryOnly: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_summary_only'])!,
      manualAdultCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}manual_adult_count']),
      manualChildCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}manual_child_count']),
      cloudDocId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cloud_doc_id']),
      lastSyncedAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_synced_at']),
      needsSync: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}needs_sync'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      updatedBy: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}updated_by']),
    );
  }

  @override
  $AttendanceRecordsTable createAlias(String alias) {
    return $AttendanceRecordsTable(attachedDatabase, alias);
  }
}

class AttendanceRecord extends DataClass
    implements Insertable<AttendanceRecord> {
  /// ID（主キー、自動インクリメント）
  final int id;

  /// 日付
  final DateTime date;

  /// 集会種別ID
  final int meetingTypeId;

  /// 備考（任意）
  final String? notes;

  /// 集会メモ（任意）
  final String? memo;

  /// 特別集会名（特別集会の場合のみ使用、通常集会はnull）
  final String? specialEventName;

  /// 献金額（任意）
  final int? offeringAmount;

  /// 出席人数（計算値）
  final int totalCount;

  /// 簡易入力モード（人数のみ直接入力、メンバー操作で変更しない）
  final bool isSummaryOnly;

  /// 手動入力時の大人人数
  final int? manualAdultCount;

  /// 手動入力時の子供人数
  final int? manualChildCount;

  /// 同期管理用（将来用）
  final String? cloudDocId;
  final DateTime? lastSyncedAt;
  final bool needsSync;

  /// 削除フラグ（同期用）
  final bool isDeleted;

  /// 作成日時
  final DateTime createdAt;

  /// 更新日時
  final DateTime updatedAt;

  /// 更新者（デバイスID、将来用）
  final String? updatedBy;
  const AttendanceRecord(
      {required this.id,
      required this.date,
      required this.meetingTypeId,
      this.notes,
      this.memo,
      this.specialEventName,
      this.offeringAmount,
      required this.totalCount,
      required this.isSummaryOnly,
      this.manualAdultCount,
      this.manualChildCount,
      this.cloudDocId,
      this.lastSyncedAt,
      required this.needsSync,
      required this.isDeleted,
      required this.createdAt,
      required this.updatedAt,
      this.updatedBy});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<DateTime>(date);
    map['meeting_type_id'] = Variable<int>(meetingTypeId);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    if (!nullToAbsent || specialEventName != null) {
      map['special_event_name'] = Variable<String>(specialEventName);
    }
    if (!nullToAbsent || offeringAmount != null) {
      map['offering_amount'] = Variable<int>(offeringAmount);
    }
    map['total_count'] = Variable<int>(totalCount);
    map['is_summary_only'] = Variable<bool>(isSummaryOnly);
    if (!nullToAbsent || manualAdultCount != null) {
      map['manual_adult_count'] = Variable<int>(manualAdultCount);
    }
    if (!nullToAbsent || manualChildCount != null) {
      map['manual_child_count'] = Variable<int>(manualChildCount);
    }
    if (!nullToAbsent || cloudDocId != null) {
      map['cloud_doc_id'] = Variable<String>(cloudDocId);
    }
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    map['needs_sync'] = Variable<bool>(needsSync);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || updatedBy != null) {
      map['updated_by'] = Variable<String>(updatedBy);
    }
    return map;
  }

  AttendanceRecordsCompanion toCompanion(bool nullToAbsent) {
    return AttendanceRecordsCompanion(
      id: Value(id),
      date: Value(date),
      meetingTypeId: Value(meetingTypeId),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
      specialEventName: specialEventName == null && nullToAbsent
          ? const Value.absent()
          : Value(specialEventName),
      offeringAmount: offeringAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(offeringAmount),
      totalCount: Value(totalCount),
      isSummaryOnly: Value(isSummaryOnly),
      manualAdultCount: manualAdultCount == null && nullToAbsent
          ? const Value.absent()
          : Value(manualAdultCount),
      manualChildCount: manualChildCount == null && nullToAbsent
          ? const Value.absent()
          : Value(manualChildCount),
      cloudDocId: cloudDocId == null && nullToAbsent
          ? const Value.absent()
          : Value(cloudDocId),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      needsSync: Value(needsSync),
      isDeleted: Value(isDeleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      updatedBy: updatedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedBy),
    );
  }

  factory AttendanceRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceRecord(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<DateTime>(json['date']),
      meetingTypeId: serializer.fromJson<int>(json['meetingTypeId']),
      notes: serializer.fromJson<String?>(json['notes']),
      memo: serializer.fromJson<String?>(json['memo']),
      specialEventName: serializer.fromJson<String?>(json['specialEventName']),
      offeringAmount: serializer.fromJson<int?>(json['offeringAmount']),
      totalCount: serializer.fromJson<int>(json['totalCount']),
      isSummaryOnly: serializer.fromJson<bool>(json['isSummaryOnly']),
      manualAdultCount: serializer.fromJson<int?>(json['manualAdultCount']),
      manualChildCount: serializer.fromJson<int?>(json['manualChildCount']),
      cloudDocId: serializer.fromJson<String?>(json['cloudDocId']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      needsSync: serializer.fromJson<bool>(json['needsSync']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      updatedBy: serializer.fromJson<String?>(json['updatedBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<DateTime>(date),
      'meetingTypeId': serializer.toJson<int>(meetingTypeId),
      'notes': serializer.toJson<String?>(notes),
      'memo': serializer.toJson<String?>(memo),
      'specialEventName': serializer.toJson<String?>(specialEventName),
      'offeringAmount': serializer.toJson<int?>(offeringAmount),
      'totalCount': serializer.toJson<int>(totalCount),
      'isSummaryOnly': serializer.toJson<bool>(isSummaryOnly),
      'manualAdultCount': serializer.toJson<int?>(manualAdultCount),
      'manualChildCount': serializer.toJson<int?>(manualChildCount),
      'cloudDocId': serializer.toJson<String?>(cloudDocId),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'needsSync': serializer.toJson<bool>(needsSync),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'updatedBy': serializer.toJson<String?>(updatedBy),
    };
  }

  AttendanceRecord copyWith(
          {int? id,
          DateTime? date,
          int? meetingTypeId,
          Value<String?> notes = const Value.absent(),
          Value<String?> memo = const Value.absent(),
          Value<String?> specialEventName = const Value.absent(),
          Value<int?> offeringAmount = const Value.absent(),
          int? totalCount,
          bool? isSummaryOnly,
          Value<int?> manualAdultCount = const Value.absent(),
          Value<int?> manualChildCount = const Value.absent(),
          Value<String?> cloudDocId = const Value.absent(),
          Value<DateTime?> lastSyncedAt = const Value.absent(),
          bool? needsSync,
          bool? isDeleted,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<String?> updatedBy = const Value.absent()}) =>
      AttendanceRecord(
        id: id ?? this.id,
        date: date ?? this.date,
        meetingTypeId: meetingTypeId ?? this.meetingTypeId,
        notes: notes.present ? notes.value : this.notes,
        memo: memo.present ? memo.value : this.memo,
        specialEventName: specialEventName.present
            ? specialEventName.value
            : this.specialEventName,
        offeringAmount:
            offeringAmount.present ? offeringAmount.value : this.offeringAmount,
        totalCount: totalCount ?? this.totalCount,
        isSummaryOnly: isSummaryOnly ?? this.isSummaryOnly,
        manualAdultCount: manualAdultCount.present
            ? manualAdultCount.value
            : this.manualAdultCount,
        manualChildCount: manualChildCount.present
            ? manualChildCount.value
            : this.manualChildCount,
        cloudDocId: cloudDocId.present ? cloudDocId.value : this.cloudDocId,
        lastSyncedAt:
            lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
        needsSync: needsSync ?? this.needsSync,
        isDeleted: isDeleted ?? this.isDeleted,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        updatedBy: updatedBy.present ? updatedBy.value : this.updatedBy,
      );
  AttendanceRecord copyWithCompanion(AttendanceRecordsCompanion data) {
    return AttendanceRecord(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      meetingTypeId: data.meetingTypeId.present
          ? data.meetingTypeId.value
          : this.meetingTypeId,
      notes: data.notes.present ? data.notes.value : this.notes,
      memo: data.memo.present ? data.memo.value : this.memo,
      specialEventName: data.specialEventName.present
          ? data.specialEventName.value
          : this.specialEventName,
      offeringAmount: data.offeringAmount.present
          ? data.offeringAmount.value
          : this.offeringAmount,
      totalCount:
          data.totalCount.present ? data.totalCount.value : this.totalCount,
      isSummaryOnly: data.isSummaryOnly.present
          ? data.isSummaryOnly.value
          : this.isSummaryOnly,
      manualAdultCount: data.manualAdultCount.present
          ? data.manualAdultCount.value
          : this.manualAdultCount,
      manualChildCount: data.manualChildCount.present
          ? data.manualChildCount.value
          : this.manualChildCount,
      cloudDocId:
          data.cloudDocId.present ? data.cloudDocId.value : this.cloudDocId,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      needsSync: data.needsSync.present ? data.needsSync.value : this.needsSync,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceRecord(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('meetingTypeId: $meetingTypeId, ')
          ..write('notes: $notes, ')
          ..write('memo: $memo, ')
          ..write('specialEventName: $specialEventName, ')
          ..write('offeringAmount: $offeringAmount, ')
          ..write('totalCount: $totalCount, ')
          ..write('isSummaryOnly: $isSummaryOnly, ')
          ..write('manualAdultCount: $manualAdultCount, ')
          ..write('manualChildCount: $manualChildCount, ')
          ..write('cloudDocId: $cloudDocId, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('needsSync: $needsSync, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      date,
      meetingTypeId,
      notes,
      memo,
      specialEventName,
      offeringAmount,
      totalCount,
      isSummaryOnly,
      manualAdultCount,
      manualChildCount,
      cloudDocId,
      lastSyncedAt,
      needsSync,
      isDeleted,
      createdAt,
      updatedAt,
      updatedBy);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceRecord &&
          other.id == this.id &&
          other.date == this.date &&
          other.meetingTypeId == this.meetingTypeId &&
          other.notes == this.notes &&
          other.memo == this.memo &&
          other.specialEventName == this.specialEventName &&
          other.offeringAmount == this.offeringAmount &&
          other.totalCount == this.totalCount &&
          other.isSummaryOnly == this.isSummaryOnly &&
          other.manualAdultCount == this.manualAdultCount &&
          other.manualChildCount == this.manualChildCount &&
          other.cloudDocId == this.cloudDocId &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.needsSync == this.needsSync &&
          other.isDeleted == this.isDeleted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy);
}

class AttendanceRecordsCompanion extends UpdateCompanion<AttendanceRecord> {
  final Value<int> id;
  final Value<DateTime> date;
  final Value<int> meetingTypeId;
  final Value<String?> notes;
  final Value<String?> memo;
  final Value<String?> specialEventName;
  final Value<int?> offeringAmount;
  final Value<int> totalCount;
  final Value<bool> isSummaryOnly;
  final Value<int?> manualAdultCount;
  final Value<int?> manualChildCount;
  final Value<String?> cloudDocId;
  final Value<DateTime?> lastSyncedAt;
  final Value<bool> needsSync;
  final Value<bool> isDeleted;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<String?> updatedBy;
  const AttendanceRecordsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.meetingTypeId = const Value.absent(),
    this.notes = const Value.absent(),
    this.memo = const Value.absent(),
    this.specialEventName = const Value.absent(),
    this.offeringAmount = const Value.absent(),
    this.totalCount = const Value.absent(),
    this.isSummaryOnly = const Value.absent(),
    this.manualAdultCount = const Value.absent(),
    this.manualChildCount = const Value.absent(),
    this.cloudDocId = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.needsSync = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
  });
  AttendanceRecordsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime date,
    required int meetingTypeId,
    this.notes = const Value.absent(),
    this.memo = const Value.absent(),
    this.specialEventName = const Value.absent(),
    this.offeringAmount = const Value.absent(),
    this.totalCount = const Value.absent(),
    this.isSummaryOnly = const Value.absent(),
    this.manualAdultCount = const Value.absent(),
    this.manualChildCount = const Value.absent(),
    this.cloudDocId = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.needsSync = const Value.absent(),
    this.isDeleted = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.updatedBy = const Value.absent(),
  })  : date = Value(date),
        meetingTypeId = Value(meetingTypeId),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<AttendanceRecord> custom({
    Expression<int>? id,
    Expression<DateTime>? date,
    Expression<int>? meetingTypeId,
    Expression<String>? notes,
    Expression<String>? memo,
    Expression<String>? specialEventName,
    Expression<int>? offeringAmount,
    Expression<int>? totalCount,
    Expression<bool>? isSummaryOnly,
    Expression<int>? manualAdultCount,
    Expression<int>? manualChildCount,
    Expression<String>? cloudDocId,
    Expression<DateTime>? lastSyncedAt,
    Expression<bool>? needsSync,
    Expression<bool>? isDeleted,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? updatedBy,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (meetingTypeId != null) 'meeting_type_id': meetingTypeId,
      if (notes != null) 'notes': notes,
      if (memo != null) 'memo': memo,
      if (specialEventName != null) 'special_event_name': specialEventName,
      if (offeringAmount != null) 'offering_amount': offeringAmount,
      if (totalCount != null) 'total_count': totalCount,
      if (isSummaryOnly != null) 'is_summary_only': isSummaryOnly,
      if (manualAdultCount != null) 'manual_adult_count': manualAdultCount,
      if (manualChildCount != null) 'manual_child_count': manualChildCount,
      if (cloudDocId != null) 'cloud_doc_id': cloudDocId,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (needsSync != null) 'needs_sync': needsSync,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
    });
  }

  AttendanceRecordsCompanion copyWith(
      {Value<int>? id,
      Value<DateTime>? date,
      Value<int>? meetingTypeId,
      Value<String?>? notes,
      Value<String?>? memo,
      Value<String?>? specialEventName,
      Value<int?>? offeringAmount,
      Value<int>? totalCount,
      Value<bool>? isSummaryOnly,
      Value<int?>? manualAdultCount,
      Value<int?>? manualChildCount,
      Value<String?>? cloudDocId,
      Value<DateTime?>? lastSyncedAt,
      Value<bool>? needsSync,
      Value<bool>? isDeleted,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<String?>? updatedBy}) {
    return AttendanceRecordsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      meetingTypeId: meetingTypeId ?? this.meetingTypeId,
      notes: notes ?? this.notes,
      memo: memo ?? this.memo,
      specialEventName: specialEventName ?? this.specialEventName,
      offeringAmount: offeringAmount ?? this.offeringAmount,
      totalCount: totalCount ?? this.totalCount,
      isSummaryOnly: isSummaryOnly ?? this.isSummaryOnly,
      manualAdultCount: manualAdultCount ?? this.manualAdultCount,
      manualChildCount: manualChildCount ?? this.manualChildCount,
      cloudDocId: cloudDocId ?? this.cloudDocId,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      needsSync: needsSync ?? this.needsSync,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (meetingTypeId.present) {
      map['meeting_type_id'] = Variable<int>(meetingTypeId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (specialEventName.present) {
      map['special_event_name'] = Variable<String>(specialEventName.value);
    }
    if (offeringAmount.present) {
      map['offering_amount'] = Variable<int>(offeringAmount.value);
    }
    if (totalCount.present) {
      map['total_count'] = Variable<int>(totalCount.value);
    }
    if (isSummaryOnly.present) {
      map['is_summary_only'] = Variable<bool>(isSummaryOnly.value);
    }
    if (manualAdultCount.present) {
      map['manual_adult_count'] = Variable<int>(manualAdultCount.value);
    }
    if (manualChildCount.present) {
      map['manual_child_count'] = Variable<int>(manualChildCount.value);
    }
    if (cloudDocId.present) {
      map['cloud_doc_id'] = Variable<String>(cloudDocId.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (needsSync.present) {
      map['needs_sync'] = Variable<bool>(needsSync.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceRecordsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('meetingTypeId: $meetingTypeId, ')
          ..write('notes: $notes, ')
          ..write('memo: $memo, ')
          ..write('specialEventName: $specialEventName, ')
          ..write('offeringAmount: $offeringAmount, ')
          ..write('totalCount: $totalCount, ')
          ..write('isSummaryOnly: $isSummaryOnly, ')
          ..write('manualAdultCount: $manualAdultCount, ')
          ..write('manualChildCount: $manualChildCount, ')
          ..write('cloudDocId: $cloudDocId, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('needsSync: $needsSync, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy')
          ..write(')'))
        .toString();
  }
}

class $AttendanceMembersTable extends AttendanceMembers
    with TableInfo<$AttendanceMembersTable, AttendanceMember> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceMembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _attendanceIdMeta =
      const VerificationMeta('attendanceId');
  @override
  late final GeneratedColumn<int> attendanceId = GeneratedColumn<int>(
      'attendance_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES attendance_records (id)'));
  static const VerificationMeta _memberIdMeta =
      const VerificationMeta('memberId');
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
      'member_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES members (id)'));
  static const VerificationMeta _checkedAtMeta =
      const VerificationMeta('checkedAt');
  @override
  late final GeneratedColumn<DateTime> checkedAt = GeneratedColumn<DateTime>(
      'checked_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<AttendanceMethod?, int> method =
      GeneratedColumn<int>('method', aliasedName, true,
              type: DriftSqlType.int, requiredDuringInsert: false)
          .withConverter<AttendanceMethod?>(
              $AttendanceMembersTable.$convertermethodn);
  static const VerificationMeta _memoMeta = const VerificationMeta('memo');
  @override
  late final GeneratedColumn<String> memo = GeneratedColumn<String>(
      'memo', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [attendanceId, memberId, checkedAt, method, memo, isDeleted, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_members';
  @override
  VerificationContext validateIntegrity(Insertable<AttendanceMember> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('attendance_id')) {
      context.handle(
          _attendanceIdMeta,
          attendanceId.isAcceptableOrUnknown(
              data['attendance_id']!, _attendanceIdMeta));
    } else if (isInserting) {
      context.missing(_attendanceIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(_memberIdMeta,
          memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta));
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('checked_at')) {
      context.handle(_checkedAtMeta,
          checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta));
    } else if (isInserting) {
      context.missing(_checkedAtMeta);
    }
    if (data.containsKey('memo')) {
      context.handle(
          _memoMeta, memo.isAcceptableOrUnknown(data['memo']!, _memoMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {attendanceId, memberId};
  @override
  AttendanceMember map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceMember(
      attendanceId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attendance_id'])!,
      memberId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}member_id'])!,
      checkedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}checked_at'])!,
      method: $AttendanceMembersTable.$convertermethodn.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}method'])),
      memo: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}memo']),
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $AttendanceMembersTable createAlias(String alias) {
    return $AttendanceMembersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AttendanceMethod, int, int> $convertermethod =
      const EnumIndexConverter<AttendanceMethod>(AttendanceMethod.values);
  static JsonTypeConverter2<AttendanceMethod?, int?, int?> $convertermethodn =
      JsonTypeConverter2.asNullable($convertermethod);
}

class AttendanceMember extends DataClass
    implements Insertable<AttendanceMember> {
  /// 出席記録ID
  final int attendanceId;

  /// メンバーID
  final int memberId;

  /// チェック日時
  final DateTime checkedAt;

  /// 出席方法（任意、nullの場合は会堂扱いとするか、意図的な未設定）
  final AttendanceMethod? method;

  /// 個別メモ（任意）
  final String? memo;

  /// 削除フラグ（同期用）
  final bool isDeleted;

  /// 更新日時
  final DateTime? updatedAt;
  const AttendanceMember(
      {required this.attendanceId,
      required this.memberId,
      required this.checkedAt,
      this.method,
      this.memo,
      required this.isDeleted,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['attendance_id'] = Variable<int>(attendanceId);
    map['member_id'] = Variable<int>(memberId);
    map['checked_at'] = Variable<DateTime>(checkedAt);
    if (!nullToAbsent || method != null) {
      map['method'] = Variable<int>(
          $AttendanceMembersTable.$convertermethodn.toSql(method));
    }
    if (!nullToAbsent || memo != null) {
      map['memo'] = Variable<String>(memo);
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  AttendanceMembersCompanion toCompanion(bool nullToAbsent) {
    return AttendanceMembersCompanion(
      attendanceId: Value(attendanceId),
      memberId: Value(memberId),
      checkedAt: Value(checkedAt),
      method:
          method == null && nullToAbsent ? const Value.absent() : Value(method),
      memo: memo == null && nullToAbsent ? const Value.absent() : Value(memo),
      isDeleted: Value(isDeleted),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory AttendanceMember.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceMember(
      attendanceId: serializer.fromJson<int>(json['attendanceId']),
      memberId: serializer.fromJson<int>(json['memberId']),
      checkedAt: serializer.fromJson<DateTime>(json['checkedAt']),
      method: $AttendanceMembersTable.$convertermethodn
          .fromJson(serializer.fromJson<int?>(json['method'])),
      memo: serializer.fromJson<String?>(json['memo']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'attendanceId': serializer.toJson<int>(attendanceId),
      'memberId': serializer.toJson<int>(memberId),
      'checkedAt': serializer.toJson<DateTime>(checkedAt),
      'method': serializer.toJson<int?>(
          $AttendanceMembersTable.$convertermethodn.toJson(method)),
      'memo': serializer.toJson<String?>(memo),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  AttendanceMember copyWith(
          {int? attendanceId,
          int? memberId,
          DateTime? checkedAt,
          Value<AttendanceMethod?> method = const Value.absent(),
          Value<String?> memo = const Value.absent(),
          bool? isDeleted,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      AttendanceMember(
        attendanceId: attendanceId ?? this.attendanceId,
        memberId: memberId ?? this.memberId,
        checkedAt: checkedAt ?? this.checkedAt,
        method: method.present ? method.value : this.method,
        memo: memo.present ? memo.value : this.memo,
        isDeleted: isDeleted ?? this.isDeleted,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  AttendanceMember copyWithCompanion(AttendanceMembersCompanion data) {
    return AttendanceMember(
      attendanceId: data.attendanceId.present
          ? data.attendanceId.value
          : this.attendanceId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
      method: data.method.present ? data.method.value : this.method,
      memo: data.memo.present ? data.memo.value : this.memo,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceMember(')
          ..write('attendanceId: $attendanceId, ')
          ..write('memberId: $memberId, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('method: $method, ')
          ..write('memo: $memo, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      attendanceId, memberId, checkedAt, method, memo, isDeleted, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceMember &&
          other.attendanceId == this.attendanceId &&
          other.memberId == this.memberId &&
          other.checkedAt == this.checkedAt &&
          other.method == this.method &&
          other.memo == this.memo &&
          other.isDeleted == this.isDeleted &&
          other.updatedAt == this.updatedAt);
}

class AttendanceMembersCompanion extends UpdateCompanion<AttendanceMember> {
  final Value<int> attendanceId;
  final Value<int> memberId;
  final Value<DateTime> checkedAt;
  final Value<AttendanceMethod?> method;
  final Value<String?> memo;
  final Value<bool> isDeleted;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const AttendanceMembersCompanion({
    this.attendanceId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.method = const Value.absent(),
    this.memo = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttendanceMembersCompanion.insert({
    required int attendanceId,
    required int memberId,
    required DateTime checkedAt,
    this.method = const Value.absent(),
    this.memo = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : attendanceId = Value(attendanceId),
        memberId = Value(memberId),
        checkedAt = Value(checkedAt);
  static Insertable<AttendanceMember> custom({
    Expression<int>? attendanceId,
    Expression<int>? memberId,
    Expression<DateTime>? checkedAt,
    Expression<int>? method,
    Expression<String>? memo,
    Expression<bool>? isDeleted,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (attendanceId != null) 'attendance_id': attendanceId,
      if (memberId != null) 'member_id': memberId,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (method != null) 'method': method,
      if (memo != null) 'memo': memo,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttendanceMembersCompanion copyWith(
      {Value<int>? attendanceId,
      Value<int>? memberId,
      Value<DateTime>? checkedAt,
      Value<AttendanceMethod?>? method,
      Value<String?>? memo,
      Value<bool>? isDeleted,
      Value<DateTime?>? updatedAt,
      Value<int>? rowid}) {
    return AttendanceMembersCompanion(
      attendanceId: attendanceId ?? this.attendanceId,
      memberId: memberId ?? this.memberId,
      checkedAt: checkedAt ?? this.checkedAt,
      method: method ?? this.method,
      memo: memo ?? this.memo,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (attendanceId.present) {
      map['attendance_id'] = Variable<int>(attendanceId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<DateTime>(checkedAt.value);
    }
    if (method.present) {
      map['method'] = Variable<int>(
          $AttendanceMembersTable.$convertermethodn.toSql(method.value));
    }
    if (memo.present) {
      map['memo'] = Variable<String>(memo.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceMembersCompanion(')
          ..write('attendanceId: $attendanceId, ')
          ..write('memberId: $memberId, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('method: $method, ')
          ..write('memo: $memo, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MeetingRegularsTable extends MeetingRegulars
    with TableInfo<$MeetingRegularsTable, MeetingRegular> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeetingRegularsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _meetingTypeIdMeta =
      const VerificationMeta('meetingTypeId');
  @override
  late final GeneratedColumn<int> meetingTypeId = GeneratedColumn<int>(
      'meeting_type_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES meeting_types (id)'));
  static const VerificationMeta _memberIdMeta =
      const VerificationMeta('memberId');
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
      'member_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES members (id)'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [meetingTypeId, memberId, createdAt, isDeleted, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meeting_regulars';
  @override
  VerificationContext validateIntegrity(Insertable<MeetingRegular> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('meeting_type_id')) {
      context.handle(
          _meetingTypeIdMeta,
          meetingTypeId.isAcceptableOrUnknown(
              data['meeting_type_id']!, _meetingTypeIdMeta));
    } else if (isInserting) {
      context.missing(_meetingTypeIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(_memberIdMeta,
          memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta));
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {meetingTypeId, memberId};
  @override
  MeetingRegular map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MeetingRegular(
      meetingTypeId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}meeting_type_id'])!,
      memberId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}member_id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at']),
    );
  }

  @override
  $MeetingRegularsTable createAlias(String alias) {
    return $MeetingRegularsTable(attachedDatabase, alias);
  }
}

class MeetingRegular extends DataClass implements Insertable<MeetingRegular> {
  /// 集会種別ID
  final int meetingTypeId;

  /// メンバーID
  final int memberId;

  /// 作成日時
  final DateTime createdAt;

  /// 削除フラグ（同期用）
  final bool isDeleted;

  /// 更新日時
  final DateTime? updatedAt;
  const MeetingRegular(
      {required this.meetingTypeId,
      required this.memberId,
      required this.createdAt,
      required this.isDeleted,
      this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['meeting_type_id'] = Variable<int>(meetingTypeId);
    map['member_id'] = Variable<int>(memberId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  MeetingRegularsCompanion toCompanion(bool nullToAbsent) {
    return MeetingRegularsCompanion(
      meetingTypeId: Value(meetingTypeId),
      memberId: Value(memberId),
      createdAt: Value(createdAt),
      isDeleted: Value(isDeleted),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory MeetingRegular.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MeetingRegular(
      meetingTypeId: serializer.fromJson<int>(json['meetingTypeId']),
      memberId: serializer.fromJson<int>(json['memberId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'meetingTypeId': serializer.toJson<int>(meetingTypeId),
      'memberId': serializer.toJson<int>(memberId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  MeetingRegular copyWith(
          {int? meetingTypeId,
          int? memberId,
          DateTime? createdAt,
          bool? isDeleted,
          Value<DateTime?> updatedAt = const Value.absent()}) =>
      MeetingRegular(
        meetingTypeId: meetingTypeId ?? this.meetingTypeId,
        memberId: memberId ?? this.memberId,
        createdAt: createdAt ?? this.createdAt,
        isDeleted: isDeleted ?? this.isDeleted,
        updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
      );
  MeetingRegular copyWithCompanion(MeetingRegularsCompanion data) {
    return MeetingRegular(
      meetingTypeId: data.meetingTypeId.present
          ? data.meetingTypeId.value
          : this.meetingTypeId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MeetingRegular(')
          ..write('meetingTypeId: $meetingTypeId, ')
          ..write('memberId: $memberId, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(meetingTypeId, memberId, createdAt, isDeleted, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MeetingRegular &&
          other.meetingTypeId == this.meetingTypeId &&
          other.memberId == this.memberId &&
          other.createdAt == this.createdAt &&
          other.isDeleted == this.isDeleted &&
          other.updatedAt == this.updatedAt);
}

class MeetingRegularsCompanion extends UpdateCompanion<MeetingRegular> {
  final Value<int> meetingTypeId;
  final Value<int> memberId;
  final Value<DateTime> createdAt;
  final Value<bool> isDeleted;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const MeetingRegularsCompanion({
    this.meetingTypeId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MeetingRegularsCompanion.insert({
    required int meetingTypeId,
    required int memberId,
    required DateTime createdAt,
    this.isDeleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : meetingTypeId = Value(meetingTypeId),
        memberId = Value(memberId),
        createdAt = Value(createdAt);
  static Insertable<MeetingRegular> custom({
    Expression<int>? meetingTypeId,
    Expression<int>? memberId,
    Expression<DateTime>? createdAt,
    Expression<bool>? isDeleted,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (meetingTypeId != null) 'meeting_type_id': meetingTypeId,
      if (memberId != null) 'member_id': memberId,
      if (createdAt != null) 'created_at': createdAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MeetingRegularsCompanion copyWith(
      {Value<int>? meetingTypeId,
      Value<int>? memberId,
      Value<DateTime>? createdAt,
      Value<bool>? isDeleted,
      Value<DateTime?>? updatedAt,
      Value<int>? rowid}) {
    return MeetingRegularsCompanion(
      meetingTypeId: meetingTypeId ?? this.meetingTypeId,
      memberId: memberId ?? this.memberId,
      createdAt: createdAt ?? this.createdAt,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (meetingTypeId.present) {
      map['meeting_type_id'] = Variable<int>(meetingTypeId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeetingRegularsCompanion(')
          ..write('meetingTypeId: $meetingTypeId, ')
          ..write('memberId: $memberId, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MemberMilestonesTable extends MemberMilestones
    with TableInfo<$MemberMilestonesTable, MemberMilestone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemberMilestonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _memberIdMeta =
      const VerificationMeta('memberId');
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
      'member_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES members (id)'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, memberId, date, title, description, createdAt, isDeleted, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'member_milestones';
  @override
  VerificationContext validateIntegrity(Insertable<MemberMilestone> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('member_id')) {
      context.handle(_memberIdMeta,
          memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta));
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemberMilestone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemberMilestone(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      memberId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}member_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $MemberMilestonesTable createAlias(String alias) {
    return $MemberMilestonesTable(attachedDatabase, alias);
  }
}

class MemberMilestone extends DataClass implements Insertable<MemberMilestone> {
  final int id;
  final int memberId;
  final DateTime date;
  final String title;
  final String? description;
  final DateTime createdAt;

  /// 削除フラグ（同期用）
  final bool isDeleted;
  final DateTime updatedAt;
  const MemberMilestone(
      {required this.id,
      required this.memberId,
      required this.date,
      required this.title,
      this.description,
      required this.createdAt,
      required this.isDeleted,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['member_id'] = Variable<int>(memberId);
    map['date'] = Variable<DateTime>(date);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MemberMilestonesCompanion toCompanion(bool nullToAbsent) {
    return MemberMilestonesCompanion(
      id: Value(id),
      memberId: Value(memberId),
      date: Value(date),
      title: Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      createdAt: Value(createdAt),
      isDeleted: Value(isDeleted),
      updatedAt: Value(updatedAt),
    );
  }

  factory MemberMilestone.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemberMilestone(
      id: serializer.fromJson<int>(json['id']),
      memberId: serializer.fromJson<int>(json['memberId']),
      date: serializer.fromJson<DateTime>(json['date']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'memberId': serializer.toJson<int>(memberId),
      'date': serializer.toJson<DateTime>(date),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String?>(description),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MemberMilestone copyWith(
          {int? id,
          int? memberId,
          DateTime? date,
          String? title,
          Value<String?> description = const Value.absent(),
          DateTime? createdAt,
          bool? isDeleted,
          DateTime? updatedAt}) =>
      MemberMilestone(
        id: id ?? this.id,
        memberId: memberId ?? this.memberId,
        date: date ?? this.date,
        title: title ?? this.title,
        description: description.present ? description.value : this.description,
        createdAt: createdAt ?? this.createdAt,
        isDeleted: isDeleted ?? this.isDeleted,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  MemberMilestone copyWithCompanion(MemberMilestonesCompanion data) {
    return MemberMilestone(
      id: data.id.present ? data.id.value : this.id,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      date: data.date.present ? data.date.value : this.date,
      title: data.title.present ? data.title.value : this.title,
      description:
          data.description.present ? data.description.value : this.description,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemberMilestone(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('date: $date, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, memberId, date, title, description, createdAt, isDeleted, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemberMilestone &&
          other.id == this.id &&
          other.memberId == this.memberId &&
          other.date == this.date &&
          other.title == this.title &&
          other.description == this.description &&
          other.createdAt == this.createdAt &&
          other.isDeleted == this.isDeleted &&
          other.updatedAt == this.updatedAt);
}

class MemberMilestonesCompanion extends UpdateCompanion<MemberMilestone> {
  final Value<int> id;
  final Value<int> memberId;
  final Value<DateTime> date;
  final Value<String> title;
  final Value<String?> description;
  final Value<DateTime> createdAt;
  final Value<bool> isDeleted;
  final Value<DateTime> updatedAt;
  const MemberMilestonesCompanion({
    this.id = const Value.absent(),
    this.memberId = const Value.absent(),
    this.date = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MemberMilestonesCompanion.insert({
    this.id = const Value.absent(),
    required int memberId,
    required DateTime date,
    required String title,
    this.description = const Value.absent(),
    required DateTime createdAt,
    this.isDeleted = const Value.absent(),
    required DateTime updatedAt,
  })  : memberId = Value(memberId),
        date = Value(date),
        title = Value(title),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<MemberMilestone> custom({
    Expression<int>? id,
    Expression<int>? memberId,
    Expression<DateTime>? date,
    Expression<String>? title,
    Expression<String>? description,
    Expression<DateTime>? createdAt,
    Expression<bool>? isDeleted,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memberId != null) 'member_id': memberId,
      if (date != null) 'date': date,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (createdAt != null) 'created_at': createdAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MemberMilestonesCompanion copyWith(
      {Value<int>? id,
      Value<int>? memberId,
      Value<DateTime>? date,
      Value<String>? title,
      Value<String?>? description,
      Value<DateTime>? createdAt,
      Value<bool>? isDeleted,
      Value<DateTime>? updatedAt}) {
    return MemberMilestonesCompanion(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      date: date ?? this.date,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemberMilestonesCompanion(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('date: $date, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MinistryRolesTable extends MinistryRoles
    with TableInfo<$MinistryRolesTable, MinistryRole> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MinistryRolesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _memberIdMeta =
      const VerificationMeta('memberId');
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
      'member_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES members (id)'));
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
      'start_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
      'end_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, memberId, role, startDate, endDate, createdAt, isDeleted, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ministry_roles';
  @override
  VerificationContext validateIntegrity(Insertable<MinistryRole> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('member_id')) {
      context.handle(_memberIdMeta,
          memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta));
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MinistryRole map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MinistryRole(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      memberId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}member_id'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}start_date'])!,
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}end_date']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $MinistryRolesTable createAlias(String alias) {
    return $MinistryRolesTable(attachedDatabase, alias);
  }
}

class MinistryRole extends DataClass implements Insertable<MinistryRole> {
  final int id;
  final int memberId;
  final String role;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime createdAt;

  /// 削除フラグ（同期用）
  final bool isDeleted;
  final DateTime updatedAt;
  const MinistryRole(
      {required this.id,
      required this.memberId,
      required this.role,
      required this.startDate,
      this.endDate,
      required this.createdAt,
      required this.isDeleted,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['member_id'] = Variable<int>(memberId);
    map['role'] = Variable<String>(role);
    map['start_date'] = Variable<DateTime>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MinistryRolesCompanion toCompanion(bool nullToAbsent) {
    return MinistryRolesCompanion(
      id: Value(id),
      memberId: Value(memberId),
      role: Value(role),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      createdAt: Value(createdAt),
      isDeleted: Value(isDeleted),
      updatedAt: Value(updatedAt),
    );
  }

  factory MinistryRole.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MinistryRole(
      id: serializer.fromJson<int>(json['id']),
      memberId: serializer.fromJson<int>(json['memberId']),
      role: serializer.fromJson<String>(json['role']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'memberId': serializer.toJson<int>(memberId),
      'role': serializer.toJson<String>(role),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MinistryRole copyWith(
          {int? id,
          int? memberId,
          String? role,
          DateTime? startDate,
          Value<DateTime?> endDate = const Value.absent(),
          DateTime? createdAt,
          bool? isDeleted,
          DateTime? updatedAt}) =>
      MinistryRole(
        id: id ?? this.id,
        memberId: memberId ?? this.memberId,
        role: role ?? this.role,
        startDate: startDate ?? this.startDate,
        endDate: endDate.present ? endDate.value : this.endDate,
        createdAt: createdAt ?? this.createdAt,
        isDeleted: isDeleted ?? this.isDeleted,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  MinistryRole copyWithCompanion(MinistryRolesCompanion data) {
    return MinistryRole(
      id: data.id.present ? data.id.value : this.id,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      role: data.role.present ? data.role.value : this.role,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MinistryRole(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('role: $role, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, memberId, role, startDate, endDate, createdAt, isDeleted, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MinistryRole &&
          other.id == this.id &&
          other.memberId == this.memberId &&
          other.role == this.role &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.createdAt == this.createdAt &&
          other.isDeleted == this.isDeleted &&
          other.updatedAt == this.updatedAt);
}

class MinistryRolesCompanion extends UpdateCompanion<MinistryRole> {
  final Value<int> id;
  final Value<int> memberId;
  final Value<String> role;
  final Value<DateTime> startDate;
  final Value<DateTime?> endDate;
  final Value<DateTime> createdAt;
  final Value<bool> isDeleted;
  final Value<DateTime> updatedAt;
  const MinistryRolesCompanion({
    this.id = const Value.absent(),
    this.memberId = const Value.absent(),
    this.role = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  MinistryRolesCompanion.insert({
    this.id = const Value.absent(),
    required int memberId,
    required String role,
    required DateTime startDate,
    this.endDate = const Value.absent(),
    required DateTime createdAt,
    this.isDeleted = const Value.absent(),
    required DateTime updatedAt,
  })  : memberId = Value(memberId),
        role = Value(role),
        startDate = Value(startDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<MinistryRole> custom({
    Expression<int>? id,
    Expression<int>? memberId,
    Expression<String>? role,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<DateTime>? createdAt,
    Expression<bool>? isDeleted,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memberId != null) 'member_id': memberId,
      if (role != null) 'role': role,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (createdAt != null) 'created_at': createdAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  MinistryRolesCompanion copyWith(
      {Value<int>? id,
      Value<int>? memberId,
      Value<String>? role,
      Value<DateTime>? startDate,
      Value<DateTime?>? endDate,
      Value<DateTime>? createdAt,
      Value<bool>? isDeleted,
      Value<DateTime>? updatedAt}) {
    return MinistryRolesCompanion(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      role: role ?? this.role,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MinistryRolesCompanion(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('role: $role, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $FamilyRelationshipsTable extends FamilyRelationships
    with TableInfo<$FamilyRelationshipsTable, FamilyRelationship> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FamilyRelationshipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _fromMemberIdMeta =
      const VerificationMeta('fromMemberId');
  @override
  late final GeneratedColumn<int> fromMemberId = GeneratedColumn<int>(
      'from_member_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES members (id)'));
  static const VerificationMeta _toMemberIdMeta =
      const VerificationMeta('toMemberId');
  @override
  late final GeneratedColumn<int> toMemberId = GeneratedColumn<int>(
      'to_member_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES members (id)'));
  static const VerificationMeta _relationshipMeta =
      const VerificationMeta('relationship');
  @override
  late final GeneratedColumn<String> relationship = GeneratedColumn<String>(
      'relationship', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 50),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        fromMemberId,
        toMemberId,
        relationship,
        createdAt,
        isDeleted,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'family_relationships';
  @override
  VerificationContext validateIntegrity(Insertable<FamilyRelationship> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('from_member_id')) {
      context.handle(
          _fromMemberIdMeta,
          fromMemberId.isAcceptableOrUnknown(
              data['from_member_id']!, _fromMemberIdMeta));
    } else if (isInserting) {
      context.missing(_fromMemberIdMeta);
    }
    if (data.containsKey('to_member_id')) {
      context.handle(
          _toMemberIdMeta,
          toMemberId.isAcceptableOrUnknown(
              data['to_member_id']!, _toMemberIdMeta));
    } else if (isInserting) {
      context.missing(_toMemberIdMeta);
    }
    if (data.containsKey('relationship')) {
      context.handle(
          _relationshipMeta,
          relationship.isAcceptableOrUnknown(
              data['relationship']!, _relationshipMeta));
    } else if (isInserting) {
      context.missing(_relationshipMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FamilyRelationship map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FamilyRelationship(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      fromMemberId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}from_member_id'])!,
      toMemberId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}to_member_id'])!,
      relationship: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}relationship'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $FamilyRelationshipsTable createAlias(String alias) {
    return $FamilyRelationshipsTable(attachedDatabase, alias);
  }
}

class FamilyRelationship extends DataClass
    implements Insertable<FamilyRelationship> {
  final int id;
  final int fromMemberId;
  final int toMemberId;
  final String relationship;
  final DateTime createdAt;

  /// 削除フラグ（同期用）
  final bool isDeleted;
  final DateTime updatedAt;
  const FamilyRelationship(
      {required this.id,
      required this.fromMemberId,
      required this.toMemberId,
      required this.relationship,
      required this.createdAt,
      required this.isDeleted,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['from_member_id'] = Variable<int>(fromMemberId);
    map['to_member_id'] = Variable<int>(toMemberId);
    map['relationship'] = Variable<String>(relationship);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  FamilyRelationshipsCompanion toCompanion(bool nullToAbsent) {
    return FamilyRelationshipsCompanion(
      id: Value(id),
      fromMemberId: Value(fromMemberId),
      toMemberId: Value(toMemberId),
      relationship: Value(relationship),
      createdAt: Value(createdAt),
      isDeleted: Value(isDeleted),
      updatedAt: Value(updatedAt),
    );
  }

  factory FamilyRelationship.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FamilyRelationship(
      id: serializer.fromJson<int>(json['id']),
      fromMemberId: serializer.fromJson<int>(json['fromMemberId']),
      toMemberId: serializer.fromJson<int>(json['toMemberId']),
      relationship: serializer.fromJson<String>(json['relationship']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fromMemberId': serializer.toJson<int>(fromMemberId),
      'toMemberId': serializer.toJson<int>(toMemberId),
      'relationship': serializer.toJson<String>(relationship),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  FamilyRelationship copyWith(
          {int? id,
          int? fromMemberId,
          int? toMemberId,
          String? relationship,
          DateTime? createdAt,
          bool? isDeleted,
          DateTime? updatedAt}) =>
      FamilyRelationship(
        id: id ?? this.id,
        fromMemberId: fromMemberId ?? this.fromMemberId,
        toMemberId: toMemberId ?? this.toMemberId,
        relationship: relationship ?? this.relationship,
        createdAt: createdAt ?? this.createdAt,
        isDeleted: isDeleted ?? this.isDeleted,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  FamilyRelationship copyWithCompanion(FamilyRelationshipsCompanion data) {
    return FamilyRelationship(
      id: data.id.present ? data.id.value : this.id,
      fromMemberId: data.fromMemberId.present
          ? data.fromMemberId.value
          : this.fromMemberId,
      toMemberId:
          data.toMemberId.present ? data.toMemberId.value : this.toMemberId,
      relationship: data.relationship.present
          ? data.relationship.value
          : this.relationship,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FamilyRelationship(')
          ..write('id: $id, ')
          ..write('fromMemberId: $fromMemberId, ')
          ..write('toMemberId: $toMemberId, ')
          ..write('relationship: $relationship, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fromMemberId, toMemberId, relationship,
      createdAt, isDeleted, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FamilyRelationship &&
          other.id == this.id &&
          other.fromMemberId == this.fromMemberId &&
          other.toMemberId == this.toMemberId &&
          other.relationship == this.relationship &&
          other.createdAt == this.createdAt &&
          other.isDeleted == this.isDeleted &&
          other.updatedAt == this.updatedAt);
}

class FamilyRelationshipsCompanion extends UpdateCompanion<FamilyRelationship> {
  final Value<int> id;
  final Value<int> fromMemberId;
  final Value<int> toMemberId;
  final Value<String> relationship;
  final Value<DateTime> createdAt;
  final Value<bool> isDeleted;
  final Value<DateTime> updatedAt;
  const FamilyRelationshipsCompanion({
    this.id = const Value.absent(),
    this.fromMemberId = const Value.absent(),
    this.toMemberId = const Value.absent(),
    this.relationship = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  FamilyRelationshipsCompanion.insert({
    this.id = const Value.absent(),
    required int fromMemberId,
    required int toMemberId,
    required String relationship,
    required DateTime createdAt,
    this.isDeleted = const Value.absent(),
    required DateTime updatedAt,
  })  : fromMemberId = Value(fromMemberId),
        toMemberId = Value(toMemberId),
        relationship = Value(relationship),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<FamilyRelationship> custom({
    Expression<int>? id,
    Expression<int>? fromMemberId,
    Expression<int>? toMemberId,
    Expression<String>? relationship,
    Expression<DateTime>? createdAt,
    Expression<bool>? isDeleted,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fromMemberId != null) 'from_member_id': fromMemberId,
      if (toMemberId != null) 'to_member_id': toMemberId,
      if (relationship != null) 'relationship': relationship,
      if (createdAt != null) 'created_at': createdAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  FamilyRelationshipsCompanion copyWith(
      {Value<int>? id,
      Value<int>? fromMemberId,
      Value<int>? toMemberId,
      Value<String>? relationship,
      Value<DateTime>? createdAt,
      Value<bool>? isDeleted,
      Value<DateTime>? updatedAt}) {
    return FamilyRelationshipsCompanion(
      id: id ?? this.id,
      fromMemberId: fromMemberId ?? this.fromMemberId,
      toMemberId: toMemberId ?? this.toMemberId,
      relationship: relationship ?? this.relationship,
      createdAt: createdAt ?? this.createdAt,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fromMemberId.present) {
      map['from_member_id'] = Variable<int>(fromMemberId.value);
    }
    if (toMemberId.present) {
      map['to_member_id'] = Variable<int>(toMemberId.value);
    }
    if (relationship.present) {
      map['relationship'] = Variable<String>(relationship.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FamilyRelationshipsCompanion(')
          ..write('id: $id, ')
          ..write('fromMemberId: $fromMemberId, ')
          ..write('toMemberId: $toMemberId, ')
          ..write('relationship: $relationship, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PastoralLogsTable extends PastoralLogs
    with TableInfo<$PastoralLogsTable, PastoralLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PastoralLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _memberIdMeta =
      const VerificationMeta('memberId');
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
      'member_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES members (id)'));
  static const VerificationMeta _recordedAtMeta =
      const VerificationMeta('recordedAt');
  @override
  late final GeneratedColumn<DateTime> recordedAt = GeneratedColumn<DateTime>(
      'recorded_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _contentMeta =
      const VerificationMeta('content');
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
      'content', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, memberId, recordedAt, content, createdAt, isDeleted, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pastoral_logs';
  @override
  VerificationContext validateIntegrity(Insertable<PastoralLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('member_id')) {
      context.handle(_memberIdMeta,
          memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta));
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
          _recordedAtMeta,
          recordedAt.isAcceptableOrUnknown(
              data['recorded_at']!, _recordedAtMeta));
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('content')) {
      context.handle(_contentMeta,
          content.isAcceptableOrUnknown(data['content']!, _contentMeta));
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PastoralLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PastoralLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      memberId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}member_id'])!,
      recordedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}recorded_at'])!,
      content: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $PastoralLogsTable createAlias(String alias) {
    return $PastoralLogsTable(attachedDatabase, alias);
  }
}

class PastoralLog extends DataClass implements Insertable<PastoralLog> {
  final int id;
  final int memberId;
  final DateTime recordedAt;
  final String content;
  final DateTime createdAt;

  /// 削除フラグ（同期用）
  final bool isDeleted;
  final DateTime updatedAt;
  const PastoralLog(
      {required this.id,
      required this.memberId,
      required this.recordedAt,
      required this.content,
      required this.createdAt,
      required this.isDeleted,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['member_id'] = Variable<int>(memberId);
    map['recorded_at'] = Variable<DateTime>(recordedAt);
    map['content'] = Variable<String>(content);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PastoralLogsCompanion toCompanion(bool nullToAbsent) {
    return PastoralLogsCompanion(
      id: Value(id),
      memberId: Value(memberId),
      recordedAt: Value(recordedAt),
      content: Value(content),
      createdAt: Value(createdAt),
      isDeleted: Value(isDeleted),
      updatedAt: Value(updatedAt),
    );
  }

  factory PastoralLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PastoralLog(
      id: serializer.fromJson<int>(json['id']),
      memberId: serializer.fromJson<int>(json['memberId']),
      recordedAt: serializer.fromJson<DateTime>(json['recordedAt']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'memberId': serializer.toJson<int>(memberId),
      'recordedAt': serializer.toJson<DateTime>(recordedAt),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PastoralLog copyWith(
          {int? id,
          int? memberId,
          DateTime? recordedAt,
          String? content,
          DateTime? createdAt,
          bool? isDeleted,
          DateTime? updatedAt}) =>
      PastoralLog(
        id: id ?? this.id,
        memberId: memberId ?? this.memberId,
        recordedAt: recordedAt ?? this.recordedAt,
        content: content ?? this.content,
        createdAt: createdAt ?? this.createdAt,
        isDeleted: isDeleted ?? this.isDeleted,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  PastoralLog copyWithCompanion(PastoralLogsCompanion data) {
    return PastoralLog(
      id: data.id.present ? data.id.value : this.id,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      recordedAt:
          data.recordedAt.present ? data.recordedAt.value : this.recordedAt,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PastoralLog(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, memberId, recordedAt, content, createdAt, isDeleted, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PastoralLog &&
          other.id == this.id &&
          other.memberId == this.memberId &&
          other.recordedAt == this.recordedAt &&
          other.content == this.content &&
          other.createdAt == this.createdAt &&
          other.isDeleted == this.isDeleted &&
          other.updatedAt == this.updatedAt);
}

class PastoralLogsCompanion extends UpdateCompanion<PastoralLog> {
  final Value<int> id;
  final Value<int> memberId;
  final Value<DateTime> recordedAt;
  final Value<String> content;
  final Value<DateTime> createdAt;
  final Value<bool> isDeleted;
  final Value<DateTime> updatedAt;
  const PastoralLogsCompanion({
    this.id = const Value.absent(),
    this.memberId = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PastoralLogsCompanion.insert({
    this.id = const Value.absent(),
    required int memberId,
    required DateTime recordedAt,
    required String content,
    required DateTime createdAt,
    this.isDeleted = const Value.absent(),
    required DateTime updatedAt,
  })  : memberId = Value(memberId),
        recordedAt = Value(recordedAt),
        content = Value(content),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<PastoralLog> custom({
    Expression<int>? id,
    Expression<int>? memberId,
    Expression<DateTime>? recordedAt,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
    Expression<bool>? isDeleted,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memberId != null) 'member_id': memberId,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (content != null) 'content': content,
      if (createdAt != null) 'created_at': createdAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PastoralLogsCompanion copyWith(
      {Value<int>? id,
      Value<int>? memberId,
      Value<DateTime>? recordedAt,
      Value<String>? content,
      Value<DateTime>? createdAt,
      Value<bool>? isDeleted,
      Value<DateTime>? updatedAt}) {
    return PastoralLogsCompanion(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      recordedAt: recordedAt ?? this.recordedAt,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<DateTime>(recordedAt.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PastoralLogsCompanion(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CustomCategoriesTable extends CustomCategories
    with TableInfo<$CustomCategoriesTable, CustomCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 50),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
      'color', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _displayOrderMeta =
      const VerificationMeta('displayOrder');
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
      'display_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        color,
        displayOrder,
        isActive,
        createdAt,
        isDeleted,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_categories';
  @override
  VerificationContext validateIntegrity(Insertable<CustomCategory> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
          _colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    if (data.containsKey('display_order')) {
      context.handle(
          _displayOrderMeta,
          displayOrder.isAcceptableOrUnknown(
              data['display_order']!, _displayOrderMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomCategory(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      color: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}color']),
      displayOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}display_order'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $CustomCategoriesTable createAlias(String alias) {
    return $CustomCategoriesTable(attachedDatabase, alias);
  }
}

class CustomCategory extends DataClass implements Insertable<CustomCategory> {
  final int id;
  final String name;
  final String? color;
  final int displayOrder;
  final bool isActive;
  final DateTime createdAt;

  /// 削除フラグ（同期用）
  final bool isDeleted;
  final DateTime updatedAt;
  const CustomCategory(
      {required this.id,
      required this.name,
      this.color,
      required this.displayOrder,
      required this.isActive,
      required this.createdAt,
      required this.isDeleted,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['display_order'] = Variable<int>(displayOrder);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CustomCategoriesCompanion toCompanion(bool nullToAbsent) {
    return CustomCategoriesCompanion(
      id: Value(id),
      name: Value(name),
      color:
          color == null && nullToAbsent ? const Value.absent() : Value(color),
      displayOrder: Value(displayOrder),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      isDeleted: Value(isDeleted),
      updatedAt: Value(updatedAt),
    );
  }

  factory CustomCategory.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomCategory(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<String?>(json['color']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<String?>(color),
      'displayOrder': serializer.toJson<int>(displayOrder),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CustomCategory copyWith(
          {int? id,
          String? name,
          Value<String?> color = const Value.absent(),
          int? displayOrder,
          bool? isActive,
          DateTime? createdAt,
          bool? isDeleted,
          DateTime? updatedAt}) =>
      CustomCategory(
        id: id ?? this.id,
        name: name ?? this.name,
        color: color.present ? color.value : this.color,
        displayOrder: displayOrder ?? this.displayOrder,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
        isDeleted: isDeleted ?? this.isDeleted,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  CustomCategory copyWithCompanion(CustomCategoriesCompanion data) {
    return CustomCategory(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomCategory(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, name, color, displayOrder, isActive, createdAt, isDeleted, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomCategory &&
          other.id == this.id &&
          other.name == this.name &&
          other.color == this.color &&
          other.displayOrder == this.displayOrder &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.isDeleted == this.isDeleted &&
          other.updatedAt == this.updatedAt);
}

class CustomCategoriesCompanion extends UpdateCompanion<CustomCategory> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> color;
  final Value<int> displayOrder;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<bool> isDeleted;
  final Value<DateTime> updatedAt;
  const CustomCategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CustomCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.color = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    this.isDeleted = const Value.absent(),
    required DateTime updatedAt,
  })  : name = Value(name),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<CustomCategory> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? color,
    Expression<int>? displayOrder,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<bool>? isDeleted,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (displayOrder != null) 'display_order': displayOrder,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CustomCategoriesCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String?>? color,
      Value<int>? displayOrder,
      Value<bool>? isActive,
      Value<DateTime>? createdAt,
      Value<bool>? isDeleted,
      Value<DateTime>? updatedAt}) {
    return CustomCategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      displayOrder: displayOrder ?? this.displayOrder,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CustomMinistryGroupsTable extends CustomMinistryGroups
    with TableInfo<$CustomMinistryGroupsTable, CustomMinistryGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomMinistryGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 50),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
      'color', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _displayOrderMeta =
      const VerificationMeta('displayOrder');
  @override
  late final GeneratedColumn<int> displayOrder = GeneratedColumn<int>(
      'display_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        color,
        displayOrder,
        isActive,
        createdAt,
        isDeleted,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_ministry_groups';
  @override
  VerificationContext validateIntegrity(
      Insertable<CustomMinistryGroup> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
          _colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    if (data.containsKey('display_order')) {
      context.handle(
          _displayOrderMeta,
          displayOrder.isAcceptableOrUnknown(
              data['display_order']!, _displayOrderMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomMinistryGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomMinistryGroup(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      color: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}color']),
      displayOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}display_order'])!,
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $CustomMinistryGroupsTable createAlias(String alias) {
    return $CustomMinistryGroupsTable(attachedDatabase, alias);
  }
}

class CustomMinistryGroup extends DataClass
    implements Insertable<CustomMinistryGroup> {
  final int id;
  final String name;
  final String? color;
  final int displayOrder;
  final bool isActive;
  final DateTime createdAt;

  /// 削除フラグ（同期用）
  final bool isDeleted;
  final DateTime updatedAt;
  const CustomMinistryGroup(
      {required this.id,
      required this.name,
      this.color,
      required this.displayOrder,
      required this.isActive,
      required this.createdAt,
      required this.isDeleted,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['display_order'] = Variable<int>(displayOrder);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CustomMinistryGroupsCompanion toCompanion(bool nullToAbsent) {
    return CustomMinistryGroupsCompanion(
      id: Value(id),
      name: Value(name),
      color:
          color == null && nullToAbsent ? const Value.absent() : Value(color),
      displayOrder: Value(displayOrder),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      isDeleted: Value(isDeleted),
      updatedAt: Value(updatedAt),
    );
  }

  factory CustomMinistryGroup.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomMinistryGroup(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      color: serializer.fromJson<String?>(json['color']),
      displayOrder: serializer.fromJson<int>(json['displayOrder']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'color': serializer.toJson<String?>(color),
      'displayOrder': serializer.toJson<int>(displayOrder),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CustomMinistryGroup copyWith(
          {int? id,
          String? name,
          Value<String?> color = const Value.absent(),
          int? displayOrder,
          bool? isActive,
          DateTime? createdAt,
          bool? isDeleted,
          DateTime? updatedAt}) =>
      CustomMinistryGroup(
        id: id ?? this.id,
        name: name ?? this.name,
        color: color.present ? color.value : this.color,
        displayOrder: displayOrder ?? this.displayOrder,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
        isDeleted: isDeleted ?? this.isDeleted,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  CustomMinistryGroup copyWithCompanion(CustomMinistryGroupsCompanion data) {
    return CustomMinistryGroup(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      color: data.color.present ? data.color.value : this.color,
      displayOrder: data.displayOrder.present
          ? data.displayOrder.value
          : this.displayOrder,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomMinistryGroup(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, name, color, displayOrder, isActive, createdAt, isDeleted, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomMinistryGroup &&
          other.id == this.id &&
          other.name == this.name &&
          other.color == this.color &&
          other.displayOrder == this.displayOrder &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.isDeleted == this.isDeleted &&
          other.updatedAt == this.updatedAt);
}

class CustomMinistryGroupsCompanion
    extends UpdateCompanion<CustomMinistryGroup> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> color;
  final Value<int> displayOrder;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<bool> isDeleted;
  final Value<DateTime> updatedAt;
  const CustomMinistryGroupsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.color = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  CustomMinistryGroupsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.color = const Value.absent(),
    this.displayOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    this.isDeleted = const Value.absent(),
    required DateTime updatedAt,
  })  : name = Value(name),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<CustomMinistryGroup> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? color,
    Expression<int>? displayOrder,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<bool>? isDeleted,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (color != null) 'color': color,
      if (displayOrder != null) 'display_order': displayOrder,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  CustomMinistryGroupsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String?>? color,
      Value<int>? displayOrder,
      Value<bool>? isActive,
      Value<DateTime>? createdAt,
      Value<bool>? isDeleted,
      Value<DateTime>? updatedAt}) {
    return CustomMinistryGroupsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      displayOrder: displayOrder ?? this.displayOrder,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (displayOrder.present) {
      map['display_order'] = Variable<int>(displayOrder.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomMinistryGroupsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('color: $color, ')
          ..write('displayOrder: $displayOrder, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AttendanceGuestsTable extends AttendanceGuests
    with TableInfo<$AttendanceGuestsTable, AttendanceGuest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttendanceGuestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _attendanceIdMeta =
      const VerificationMeta('attendanceId');
  @override
  late final GeneratedColumn<int> attendanceId = GeneratedColumn<int>(
      'attendance_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES attendance_records (id)'));
  static const VerificationMeta _guestNameMeta =
      const VerificationMeta('guestName');
  @override
  late final GeneratedColumn<String> guestName = GeneratedColumn<String>(
      'guest_name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _adultMaleCountMeta =
      const VerificationMeta('adultMaleCount');
  @override
  late final GeneratedColumn<int> adultMaleCount = GeneratedColumn<int>(
      'adult_male_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _adultFemaleCountMeta =
      const VerificationMeta('adultFemaleCount');
  @override
  late final GeneratedColumn<int> adultFemaleCount = GeneratedColumn<int>(
      'adult_female_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _childMaleCountMeta =
      const VerificationMeta('childMaleCount');
  @override
  late final GeneratedColumn<int> childMaleCount = GeneratedColumn<int>(
      'child_male_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _childFemaleCountMeta =
      const VerificationMeta('childFemaleCount');
  @override
  late final GeneratedColumn<int> childFemaleCount = GeneratedColumn<int>(
      'child_female_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        attendanceId,
        guestName,
        adultMaleCount,
        adultFemaleCount,
        childMaleCount,
        childFemaleCount,
        createdAt,
        isDeleted,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attendance_guests';
  @override
  VerificationContext validateIntegrity(Insertable<AttendanceGuest> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('attendance_id')) {
      context.handle(
          _attendanceIdMeta,
          attendanceId.isAcceptableOrUnknown(
              data['attendance_id']!, _attendanceIdMeta));
    } else if (isInserting) {
      context.missing(_attendanceIdMeta);
    }
    if (data.containsKey('guest_name')) {
      context.handle(_guestNameMeta,
          guestName.isAcceptableOrUnknown(data['guest_name']!, _guestNameMeta));
    } else if (isInserting) {
      context.missing(_guestNameMeta);
    }
    if (data.containsKey('adult_male_count')) {
      context.handle(
          _adultMaleCountMeta,
          adultMaleCount.isAcceptableOrUnknown(
              data['adult_male_count']!, _adultMaleCountMeta));
    }
    if (data.containsKey('adult_female_count')) {
      context.handle(
          _adultFemaleCountMeta,
          adultFemaleCount.isAcceptableOrUnknown(
              data['adult_female_count']!, _adultFemaleCountMeta));
    }
    if (data.containsKey('child_male_count')) {
      context.handle(
          _childMaleCountMeta,
          childMaleCount.isAcceptableOrUnknown(
              data['child_male_count']!, _childMaleCountMeta));
    }
    if (data.containsKey('child_female_count')) {
      context.handle(
          _childFemaleCountMeta,
          childFemaleCount.isAcceptableOrUnknown(
              data['child_female_count']!, _childFemaleCountMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttendanceGuest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttendanceGuest(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      attendanceId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attendance_id'])!,
      guestName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}guest_name'])!,
      adultMaleCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}adult_male_count'])!,
      adultFemaleCount: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}adult_female_count'])!,
      childMaleCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}child_male_count'])!,
      childFemaleCount: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}child_female_count'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $AttendanceGuestsTable createAlias(String alias) {
    return $AttendanceGuestsTable(attachedDatabase, alias);
  }
}

class AttendanceGuest extends DataClass implements Insertable<AttendanceGuest> {
  /// ID
  final int id;

  /// 出席記録ID
  final int attendanceId;

  /// ゲスト名（メモ・備忘録用）
  final String guestName;

  /// 大人男性数
  final int adultMaleCount;

  /// 大人女性数
  final int adultFemaleCount;

  /// 子供男性数
  final int childMaleCount;

  /// 子供女性数
  final int childFemaleCount;

  /// 作成日時
  final DateTime createdAt;

  /// 削除フラグ（同期用）
  final bool isDeleted;

  /// 更新日時
  final DateTime updatedAt;
  const AttendanceGuest(
      {required this.id,
      required this.attendanceId,
      required this.guestName,
      required this.adultMaleCount,
      required this.adultFemaleCount,
      required this.childMaleCount,
      required this.childFemaleCount,
      required this.createdAt,
      required this.isDeleted,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['attendance_id'] = Variable<int>(attendanceId);
    map['guest_name'] = Variable<String>(guestName);
    map['adult_male_count'] = Variable<int>(adultMaleCount);
    map['adult_female_count'] = Variable<int>(adultFemaleCount);
    map['child_male_count'] = Variable<int>(childMaleCount);
    map['child_female_count'] = Variable<int>(childFemaleCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AttendanceGuestsCompanion toCompanion(bool nullToAbsent) {
    return AttendanceGuestsCompanion(
      id: Value(id),
      attendanceId: Value(attendanceId),
      guestName: Value(guestName),
      adultMaleCount: Value(adultMaleCount),
      adultFemaleCount: Value(adultFemaleCount),
      childMaleCount: Value(childMaleCount),
      childFemaleCount: Value(childFemaleCount),
      createdAt: Value(createdAt),
      isDeleted: Value(isDeleted),
      updatedAt: Value(updatedAt),
    );
  }

  factory AttendanceGuest.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttendanceGuest(
      id: serializer.fromJson<int>(json['id']),
      attendanceId: serializer.fromJson<int>(json['attendanceId']),
      guestName: serializer.fromJson<String>(json['guestName']),
      adultMaleCount: serializer.fromJson<int>(json['adultMaleCount']),
      adultFemaleCount: serializer.fromJson<int>(json['adultFemaleCount']),
      childMaleCount: serializer.fromJson<int>(json['childMaleCount']),
      childFemaleCount: serializer.fromJson<int>(json['childFemaleCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'attendanceId': serializer.toJson<int>(attendanceId),
      'guestName': serializer.toJson<String>(guestName),
      'adultMaleCount': serializer.toJson<int>(adultMaleCount),
      'adultFemaleCount': serializer.toJson<int>(adultFemaleCount),
      'childMaleCount': serializer.toJson<int>(childMaleCount),
      'childFemaleCount': serializer.toJson<int>(childFemaleCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AttendanceGuest copyWith(
          {int? id,
          int? attendanceId,
          String? guestName,
          int? adultMaleCount,
          int? adultFemaleCount,
          int? childMaleCount,
          int? childFemaleCount,
          DateTime? createdAt,
          bool? isDeleted,
          DateTime? updatedAt}) =>
      AttendanceGuest(
        id: id ?? this.id,
        attendanceId: attendanceId ?? this.attendanceId,
        guestName: guestName ?? this.guestName,
        adultMaleCount: adultMaleCount ?? this.adultMaleCount,
        adultFemaleCount: adultFemaleCount ?? this.adultFemaleCount,
        childMaleCount: childMaleCount ?? this.childMaleCount,
        childFemaleCount: childFemaleCount ?? this.childFemaleCount,
        createdAt: createdAt ?? this.createdAt,
        isDeleted: isDeleted ?? this.isDeleted,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  AttendanceGuest copyWithCompanion(AttendanceGuestsCompanion data) {
    return AttendanceGuest(
      id: data.id.present ? data.id.value : this.id,
      attendanceId: data.attendanceId.present
          ? data.attendanceId.value
          : this.attendanceId,
      guestName: data.guestName.present ? data.guestName.value : this.guestName,
      adultMaleCount: data.adultMaleCount.present
          ? data.adultMaleCount.value
          : this.adultMaleCount,
      adultFemaleCount: data.adultFemaleCount.present
          ? data.adultFemaleCount.value
          : this.adultFemaleCount,
      childMaleCount: data.childMaleCount.present
          ? data.childMaleCount.value
          : this.childMaleCount,
      childFemaleCount: data.childFemaleCount.present
          ? data.childFemaleCount.value
          : this.childFemaleCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceGuest(')
          ..write('id: $id, ')
          ..write('attendanceId: $attendanceId, ')
          ..write('guestName: $guestName, ')
          ..write('adultMaleCount: $adultMaleCount, ')
          ..write('adultFemaleCount: $adultFemaleCount, ')
          ..write('childMaleCount: $childMaleCount, ')
          ..write('childFemaleCount: $childFemaleCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      attendanceId,
      guestName,
      adultMaleCount,
      adultFemaleCount,
      childMaleCount,
      childFemaleCount,
      createdAt,
      isDeleted,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttendanceGuest &&
          other.id == this.id &&
          other.attendanceId == this.attendanceId &&
          other.guestName == this.guestName &&
          other.adultMaleCount == this.adultMaleCount &&
          other.adultFemaleCount == this.adultFemaleCount &&
          other.childMaleCount == this.childMaleCount &&
          other.childFemaleCount == this.childFemaleCount &&
          other.createdAt == this.createdAt &&
          other.isDeleted == this.isDeleted &&
          other.updatedAt == this.updatedAt);
}

class AttendanceGuestsCompanion extends UpdateCompanion<AttendanceGuest> {
  final Value<int> id;
  final Value<int> attendanceId;
  final Value<String> guestName;
  final Value<int> adultMaleCount;
  final Value<int> adultFemaleCount;
  final Value<int> childMaleCount;
  final Value<int> childFemaleCount;
  final Value<DateTime> createdAt;
  final Value<bool> isDeleted;
  final Value<DateTime> updatedAt;
  const AttendanceGuestsCompanion({
    this.id = const Value.absent(),
    this.attendanceId = const Value.absent(),
    this.guestName = const Value.absent(),
    this.adultMaleCount = const Value.absent(),
    this.adultFemaleCount = const Value.absent(),
    this.childMaleCount = const Value.absent(),
    this.childFemaleCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AttendanceGuestsCompanion.insert({
    this.id = const Value.absent(),
    required int attendanceId,
    required String guestName,
    this.adultMaleCount = const Value.absent(),
    this.adultFemaleCount = const Value.absent(),
    this.childMaleCount = const Value.absent(),
    this.childFemaleCount = const Value.absent(),
    required DateTime createdAt,
    this.isDeleted = const Value.absent(),
    required DateTime updatedAt,
  })  : attendanceId = Value(attendanceId),
        guestName = Value(guestName),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<AttendanceGuest> custom({
    Expression<int>? id,
    Expression<int>? attendanceId,
    Expression<String>? guestName,
    Expression<int>? adultMaleCount,
    Expression<int>? adultFemaleCount,
    Expression<int>? childMaleCount,
    Expression<int>? childFemaleCount,
    Expression<DateTime>? createdAt,
    Expression<bool>? isDeleted,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (attendanceId != null) 'attendance_id': attendanceId,
      if (guestName != null) 'guest_name': guestName,
      if (adultMaleCount != null) 'adult_male_count': adultMaleCount,
      if (adultFemaleCount != null) 'adult_female_count': adultFemaleCount,
      if (childMaleCount != null) 'child_male_count': childMaleCount,
      if (childFemaleCount != null) 'child_female_count': childFemaleCount,
      if (createdAt != null) 'created_at': createdAt,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AttendanceGuestsCompanion copyWith(
      {Value<int>? id,
      Value<int>? attendanceId,
      Value<String>? guestName,
      Value<int>? adultMaleCount,
      Value<int>? adultFemaleCount,
      Value<int>? childMaleCount,
      Value<int>? childFemaleCount,
      Value<DateTime>? createdAt,
      Value<bool>? isDeleted,
      Value<DateTime>? updatedAt}) {
    return AttendanceGuestsCompanion(
      id: id ?? this.id,
      attendanceId: attendanceId ?? this.attendanceId,
      guestName: guestName ?? this.guestName,
      adultMaleCount: adultMaleCount ?? this.adultMaleCount,
      adultFemaleCount: adultFemaleCount ?? this.adultFemaleCount,
      childMaleCount: childMaleCount ?? this.childMaleCount,
      childFemaleCount: childFemaleCount ?? this.childFemaleCount,
      createdAt: createdAt ?? this.createdAt,
      isDeleted: isDeleted ?? this.isDeleted,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (attendanceId.present) {
      map['attendance_id'] = Variable<int>(attendanceId.value);
    }
    if (guestName.present) {
      map['guest_name'] = Variable<String>(guestName.value);
    }
    if (adultMaleCount.present) {
      map['adult_male_count'] = Variable<int>(adultMaleCount.value);
    }
    if (adultFemaleCount.present) {
      map['adult_female_count'] = Variable<int>(adultFemaleCount.value);
    }
    if (childMaleCount.present) {
      map['child_male_count'] = Variable<int>(childMaleCount.value);
    }
    if (childFemaleCount.present) {
      map['child_female_count'] = Variable<int>(childFemaleCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttendanceGuestsCompanion(')
          ..write('id: $id, ')
          ..write('attendanceId: $attendanceId, ')
          ..write('guestName: $guestName, ')
          ..write('adultMaleCount: $adultMaleCount, ')
          ..write('adultFemaleCount: $adultFemaleCount, ')
          ..write('childMaleCount: $childMaleCount, ')
          ..write('childFemaleCount: $childFemaleCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SystemSettingsTable extends SystemSettings
    with TableInfo<$SystemSettingsTable, SystemSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SystemSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _churchNameMeta =
      const VerificationMeta('churchName');
  @override
  late final GeneratedColumn<String> churchName = GeneratedColumn<String>(
      'church_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Shepherd'));
  static const VerificationMeta _isSetupCompletedMeta =
      const VerificationMeta('isSetupCompleted');
  @override
  late final GeneratedColumn<bool> isSetupCompleted = GeneratedColumn<bool>(
      'is_setup_completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_setup_completed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _inPersonLabelMeta =
      const VerificationMeta('inPersonLabel');
  @override
  late final GeneratedColumn<String> inPersonLabel = GeneratedColumn<String>(
      'in_person_label', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('会堂'));
  static const VerificationMeta _youtubeLabelMeta =
      const VerificationMeta('youtubeLabel');
  @override
  late final GeneratedColumn<String> youtubeLabel = GeneratedColumn<String>(
      'youtube_label', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('YouTube'));
  static const VerificationMeta _meetLabelMeta =
      const VerificationMeta('meetLabel');
  @override
  late final GeneratedColumn<String> meetLabel = GeneratedColumn<String>(
      'meet_label', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Meet'));
  static const VerificationMeta _isYoutubeEnabledMeta =
      const VerificationMeta('isYoutubeEnabled');
  @override
  late final GeneratedColumn<bool> isYoutubeEnabled = GeneratedColumn<bool>(
      'is_youtube_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_youtube_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _isMeetEnabledMeta =
      const VerificationMeta('isMeetEnabled');
  @override
  late final GeneratedColumn<bool> isMeetEnabled = GeneratedColumn<bool>(
      'is_meet_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_meet_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  @override
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        churchName,
        isSetupCompleted,
        inPersonLabel,
        youtubeLabel,
        meetLabel,
        isYoutubeEnabled,
        isMeetEnabled,
        isDeleted,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'system_settings';
  @override
  VerificationContext validateIntegrity(Insertable<SystemSetting> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('church_name')) {
      context.handle(
          _churchNameMeta,
          churchName.isAcceptableOrUnknown(
              data['church_name']!, _churchNameMeta));
    }
    if (data.containsKey('is_setup_completed')) {
      context.handle(
          _isSetupCompletedMeta,
          isSetupCompleted.isAcceptableOrUnknown(
              data['is_setup_completed']!, _isSetupCompletedMeta));
    }
    if (data.containsKey('in_person_label')) {
      context.handle(
          _inPersonLabelMeta,
          inPersonLabel.isAcceptableOrUnknown(
              data['in_person_label']!, _inPersonLabelMeta));
    }
    if (data.containsKey('youtube_label')) {
      context.handle(
          _youtubeLabelMeta,
          youtubeLabel.isAcceptableOrUnknown(
              data['youtube_label']!, _youtubeLabelMeta));
    }
    if (data.containsKey('meet_label')) {
      context.handle(_meetLabelMeta,
          meetLabel.isAcceptableOrUnknown(data['meet_label']!, _meetLabelMeta));
    }
    if (data.containsKey('is_youtube_enabled')) {
      context.handle(
          _isYoutubeEnabledMeta,
          isYoutubeEnabled.isAcceptableOrUnknown(
              data['is_youtube_enabled']!, _isYoutubeEnabledMeta));
    }
    if (data.containsKey('is_meet_enabled')) {
      context.handle(
          _isMeetEnabledMeta,
          isMeetEnabled.isAcceptableOrUnknown(
              data['is_meet_enabled']!, _isMeetEnabledMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SystemSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SystemSetting(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      churchName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}church_name'])!,
      isSetupCompleted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_setup_completed'])!,
      inPersonLabel: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}in_person_label'])!,
      youtubeLabel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}youtube_label'])!,
      meetLabel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}meet_label'])!,
      isYoutubeEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}is_youtube_enabled'])!,
      isMeetEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_meet_enabled'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $SystemSettingsTable createAlias(String alias) {
    return $SystemSettingsTable(attachedDatabase, alias);
  }
}

class SystemSetting extends DataClass implements Insertable<SystemSetting> {
  final int id;
  final String churchName;
  final bool isSetupCompleted;
  final String inPersonLabel;
  final String youtubeLabel;
  final String meetLabel;
  final bool isYoutubeEnabled;
  final bool isMeetEnabled;

  /// 削除フラグ（同期用）
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SystemSetting(
      {required this.id,
      required this.churchName,
      required this.isSetupCompleted,
      required this.inPersonLabel,
      required this.youtubeLabel,
      required this.meetLabel,
      required this.isYoutubeEnabled,
      required this.isMeetEnabled,
      required this.isDeleted,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['church_name'] = Variable<String>(churchName);
    map['is_setup_completed'] = Variable<bool>(isSetupCompleted);
    map['in_person_label'] = Variable<String>(inPersonLabel);
    map['youtube_label'] = Variable<String>(youtubeLabel);
    map['meet_label'] = Variable<String>(meetLabel);
    map['is_youtube_enabled'] = Variable<bool>(isYoutubeEnabled);
    map['is_meet_enabled'] = Variable<bool>(isMeetEnabled);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SystemSettingsCompanion toCompanion(bool nullToAbsent) {
    return SystemSettingsCompanion(
      id: Value(id),
      churchName: Value(churchName),
      isSetupCompleted: Value(isSetupCompleted),
      inPersonLabel: Value(inPersonLabel),
      youtubeLabel: Value(youtubeLabel),
      meetLabel: Value(meetLabel),
      isYoutubeEnabled: Value(isYoutubeEnabled),
      isMeetEnabled: Value(isMeetEnabled),
      isDeleted: Value(isDeleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SystemSetting.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SystemSetting(
      id: serializer.fromJson<int>(json['id']),
      churchName: serializer.fromJson<String>(json['churchName']),
      isSetupCompleted: serializer.fromJson<bool>(json['isSetupCompleted']),
      inPersonLabel: serializer.fromJson<String>(json['inPersonLabel']),
      youtubeLabel: serializer.fromJson<String>(json['youtubeLabel']),
      meetLabel: serializer.fromJson<String>(json['meetLabel']),
      isYoutubeEnabled: serializer.fromJson<bool>(json['isYoutubeEnabled']),
      isMeetEnabled: serializer.fromJson<bool>(json['isMeetEnabled']),
      isDeleted: serializer.fromJson<bool>(json['isDeleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'churchName': serializer.toJson<String>(churchName),
      'isSetupCompleted': serializer.toJson<bool>(isSetupCompleted),
      'inPersonLabel': serializer.toJson<String>(inPersonLabel),
      'youtubeLabel': serializer.toJson<String>(youtubeLabel),
      'meetLabel': serializer.toJson<String>(meetLabel),
      'isYoutubeEnabled': serializer.toJson<bool>(isYoutubeEnabled),
      'isMeetEnabled': serializer.toJson<bool>(isMeetEnabled),
      'isDeleted': serializer.toJson<bool>(isDeleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SystemSetting copyWith(
          {int? id,
          String? churchName,
          bool? isSetupCompleted,
          String? inPersonLabel,
          String? youtubeLabel,
          String? meetLabel,
          bool? isYoutubeEnabled,
          bool? isMeetEnabled,
          bool? isDeleted,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      SystemSetting(
        id: id ?? this.id,
        churchName: churchName ?? this.churchName,
        isSetupCompleted: isSetupCompleted ?? this.isSetupCompleted,
        inPersonLabel: inPersonLabel ?? this.inPersonLabel,
        youtubeLabel: youtubeLabel ?? this.youtubeLabel,
        meetLabel: meetLabel ?? this.meetLabel,
        isYoutubeEnabled: isYoutubeEnabled ?? this.isYoutubeEnabled,
        isMeetEnabled: isMeetEnabled ?? this.isMeetEnabled,
        isDeleted: isDeleted ?? this.isDeleted,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SystemSetting copyWithCompanion(SystemSettingsCompanion data) {
    return SystemSetting(
      id: data.id.present ? data.id.value : this.id,
      churchName:
          data.churchName.present ? data.churchName.value : this.churchName,
      isSetupCompleted: data.isSetupCompleted.present
          ? data.isSetupCompleted.value
          : this.isSetupCompleted,
      inPersonLabel: data.inPersonLabel.present
          ? data.inPersonLabel.value
          : this.inPersonLabel,
      youtubeLabel: data.youtubeLabel.present
          ? data.youtubeLabel.value
          : this.youtubeLabel,
      meetLabel: data.meetLabel.present ? data.meetLabel.value : this.meetLabel,
      isYoutubeEnabled: data.isYoutubeEnabled.present
          ? data.isYoutubeEnabled.value
          : this.isYoutubeEnabled,
      isMeetEnabled: data.isMeetEnabled.present
          ? data.isMeetEnabled.value
          : this.isMeetEnabled,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SystemSetting(')
          ..write('id: $id, ')
          ..write('churchName: $churchName, ')
          ..write('isSetupCompleted: $isSetupCompleted, ')
          ..write('inPersonLabel: $inPersonLabel, ')
          ..write('youtubeLabel: $youtubeLabel, ')
          ..write('meetLabel: $meetLabel, ')
          ..write('isYoutubeEnabled: $isYoutubeEnabled, ')
          ..write('isMeetEnabled: $isMeetEnabled, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      churchName,
      isSetupCompleted,
      inPersonLabel,
      youtubeLabel,
      meetLabel,
      isYoutubeEnabled,
      isMeetEnabled,
      isDeleted,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SystemSetting &&
          other.id == this.id &&
          other.churchName == this.churchName &&
          other.isSetupCompleted == this.isSetupCompleted &&
          other.inPersonLabel == this.inPersonLabel &&
          other.youtubeLabel == this.youtubeLabel &&
          other.meetLabel == this.meetLabel &&
          other.isYoutubeEnabled == this.isYoutubeEnabled &&
          other.isMeetEnabled == this.isMeetEnabled &&
          other.isDeleted == this.isDeleted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SystemSettingsCompanion extends UpdateCompanion<SystemSetting> {
  final Value<int> id;
  final Value<String> churchName;
  final Value<bool> isSetupCompleted;
  final Value<String> inPersonLabel;
  final Value<String> youtubeLabel;
  final Value<String> meetLabel;
  final Value<bool> isYoutubeEnabled;
  final Value<bool> isMeetEnabled;
  final Value<bool> isDeleted;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const SystemSettingsCompanion({
    this.id = const Value.absent(),
    this.churchName = const Value.absent(),
    this.isSetupCompleted = const Value.absent(),
    this.inPersonLabel = const Value.absent(),
    this.youtubeLabel = const Value.absent(),
    this.meetLabel = const Value.absent(),
    this.isYoutubeEnabled = const Value.absent(),
    this.isMeetEnabled = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SystemSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.churchName = const Value.absent(),
    this.isSetupCompleted = const Value.absent(),
    this.inPersonLabel = const Value.absent(),
    this.youtubeLabel = const Value.absent(),
    this.meetLabel = const Value.absent(),
    this.isYoutubeEnabled = const Value.absent(),
    this.isMeetEnabled = const Value.absent(),
    this.isDeleted = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  })  : createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<SystemSetting> custom({
    Expression<int>? id,
    Expression<String>? churchName,
    Expression<bool>? isSetupCompleted,
    Expression<String>? inPersonLabel,
    Expression<String>? youtubeLabel,
    Expression<String>? meetLabel,
    Expression<bool>? isYoutubeEnabled,
    Expression<bool>? isMeetEnabled,
    Expression<bool>? isDeleted,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (churchName != null) 'church_name': churchName,
      if (isSetupCompleted != null) 'is_setup_completed': isSetupCompleted,
      if (inPersonLabel != null) 'in_person_label': inPersonLabel,
      if (youtubeLabel != null) 'youtube_label': youtubeLabel,
      if (meetLabel != null) 'meet_label': meetLabel,
      if (isYoutubeEnabled != null) 'is_youtube_enabled': isYoutubeEnabled,
      if (isMeetEnabled != null) 'is_meet_enabled': isMeetEnabled,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SystemSettingsCompanion copyWith(
      {Value<int>? id,
      Value<String>? churchName,
      Value<bool>? isSetupCompleted,
      Value<String>? inPersonLabel,
      Value<String>? youtubeLabel,
      Value<String>? meetLabel,
      Value<bool>? isYoutubeEnabled,
      Value<bool>? isMeetEnabled,
      Value<bool>? isDeleted,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return SystemSettingsCompanion(
      id: id ?? this.id,
      churchName: churchName ?? this.churchName,
      isSetupCompleted: isSetupCompleted ?? this.isSetupCompleted,
      inPersonLabel: inPersonLabel ?? this.inPersonLabel,
      youtubeLabel: youtubeLabel ?? this.youtubeLabel,
      meetLabel: meetLabel ?? this.meetLabel,
      isYoutubeEnabled: isYoutubeEnabled ?? this.isYoutubeEnabled,
      isMeetEnabled: isMeetEnabled ?? this.isMeetEnabled,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (churchName.present) {
      map['church_name'] = Variable<String>(churchName.value);
    }
    if (isSetupCompleted.present) {
      map['is_setup_completed'] = Variable<bool>(isSetupCompleted.value);
    }
    if (inPersonLabel.present) {
      map['in_person_label'] = Variable<String>(inPersonLabel.value);
    }
    if (youtubeLabel.present) {
      map['youtube_label'] = Variable<String>(youtubeLabel.value);
    }
    if (meetLabel.present) {
      map['meet_label'] = Variable<String>(meetLabel.value);
    }
    if (isYoutubeEnabled.present) {
      map['is_youtube_enabled'] = Variable<bool>(isYoutubeEnabled.value);
    }
    if (isMeetEnabled.present) {
      map['is_meet_enabled'] = Variable<bool>(isMeetEnabled.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SystemSettingsCompanion(')
          ..write('id: $id, ')
          ..write('churchName: $churchName, ')
          ..write('isSetupCompleted: $isSetupCompleted, ')
          ..write('inPersonLabel: $inPersonLabel, ')
          ..write('youtubeLabel: $youtubeLabel, ')
          ..write('meetLabel: $meetLabel, ')
          ..write('isYoutubeEnabled: $isYoutubeEnabled, ')
          ..write('isMeetEnabled: $isMeetEnabled, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MembersTable members = $MembersTable(this);
  late final $MeetingTypesTable meetingTypes = $MeetingTypesTable(this);
  late final $AttendanceRecordsTable attendanceRecords =
      $AttendanceRecordsTable(this);
  late final $AttendanceMembersTable attendanceMembers =
      $AttendanceMembersTable(this);
  late final $MeetingRegularsTable meetingRegulars =
      $MeetingRegularsTable(this);
  late final $MemberMilestonesTable memberMilestones =
      $MemberMilestonesTable(this);
  late final $MinistryRolesTable ministryRoles = $MinistryRolesTable(this);
  late final $FamilyRelationshipsTable familyRelationships =
      $FamilyRelationshipsTable(this);
  late final $PastoralLogsTable pastoralLogs = $PastoralLogsTable(this);
  late final $CustomCategoriesTable customCategories =
      $CustomCategoriesTable(this);
  late final $CustomMinistryGroupsTable customMinistryGroups =
      $CustomMinistryGroupsTable(this);
  late final $AttendanceGuestsTable attendanceGuests =
      $AttendanceGuestsTable(this);
  late final $SystemSettingsTable systemSettings = $SystemSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        members,
        meetingTypes,
        attendanceRecords,
        attendanceMembers,
        meetingRegulars,
        memberMilestones,
        ministryRoles,
        familyRelationships,
        pastoralLogs,
        customCategories,
        customMinistryGroups,
        attendanceGuests,
        systemSettings
      ];
}

typedef $$MembersTableCreateCompanionBuilder = MembersCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> photoUrl,
  Value<String?> furigana,
  Value<String?> phoneNumber,
  Value<String?> email,
  Value<String?> address,
  required DateTime joinDate,
  Value<DateTime?> birthDate,
  Value<bool> isBirthYearUnknown,
  Value<bool> isBirthDayUnknown,
  Value<DateTime?> baptismDate,
  Value<bool> isBaptismYearUnknown,
  Value<bool> isBaptismDayUnknown,
  Value<MemberCategory?> category,
  Value<MinistryGroup?> ministryGroup,
  Value<String?> notes,
  Value<String?> favoriteHymn,
  Value<DateTime?> deathDate,
  Value<bool> isInSeparateList,
  Value<Gender?> gender,
  Value<DateTime?> joinedAt,
  Value<bool> isActive,
  Value<bool> isDeleted,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $$MembersTableUpdateCompanionBuilder = MembersCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> photoUrl,
  Value<String?> furigana,
  Value<String?> phoneNumber,
  Value<String?> email,
  Value<String?> address,
  Value<DateTime> joinDate,
  Value<DateTime?> birthDate,
  Value<bool> isBirthYearUnknown,
  Value<bool> isBirthDayUnknown,
  Value<DateTime?> baptismDate,
  Value<bool> isBaptismYearUnknown,
  Value<bool> isBaptismDayUnknown,
  Value<MemberCategory?> category,
  Value<MinistryGroup?> ministryGroup,
  Value<String?> notes,
  Value<String?> favoriteHymn,
  Value<DateTime?> deathDate,
  Value<bool> isInSeparateList,
  Value<Gender?> gender,
  Value<DateTime?> joinedAt,
  Value<bool> isActive,
  Value<bool> isDeleted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$MembersTableReferences
    extends BaseReferences<_$AppDatabase, $MembersTable, Member> {
  $$MembersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AttendanceMembersTable, List<AttendanceMember>>
      _attendanceMembersRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.attendanceMembers,
              aliasName: $_aliasNameGenerator(
                  db.members.id, db.attendanceMembers.memberId));

  $$AttendanceMembersTableProcessedTableManager get attendanceMembersRefs {
    final manager =
        $$AttendanceMembersTableTableManager($_db, $_db.attendanceMembers)
            .filter((f) => f.memberId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_attendanceMembersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MeetingRegularsTable, List<MeetingRegular>>
      _meetingRegularsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.meetingRegulars,
              aliasName: $_aliasNameGenerator(
                  db.members.id, db.meetingRegulars.memberId));

  $$MeetingRegularsTableProcessedTableManager get meetingRegularsRefs {
    final manager =
        $$MeetingRegularsTableTableManager($_db, $_db.meetingRegulars)
            .filter((f) => f.memberId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_meetingRegularsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MemberMilestonesTable, List<MemberMilestone>>
      _memberMilestonesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.memberMilestones,
              aliasName: $_aliasNameGenerator(
                  db.members.id, db.memberMilestones.memberId));

  $$MemberMilestonesTableProcessedTableManager get memberMilestonesRefs {
    final manager =
        $$MemberMilestonesTableTableManager($_db, $_db.memberMilestones)
            .filter((f) => f.memberId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_memberMilestonesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MinistryRolesTable, List<MinistryRole>>
      _ministryRolesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.ministryRoles,
              aliasName: $_aliasNameGenerator(
                  db.members.id, db.ministryRoles.memberId));

  $$MinistryRolesTableProcessedTableManager get ministryRolesRefs {
    final manager = $$MinistryRolesTableTableManager($_db, $_db.ministryRoles)
        .filter((f) => f.memberId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ministryRolesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PastoralLogsTable, List<PastoralLog>>
      _pastoralLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.pastoralLogs,
          aliasName:
              $_aliasNameGenerator(db.members.id, db.pastoralLogs.memberId));

  $$PastoralLogsTableProcessedTableManager get pastoralLogsRefs {
    final manager = $$PastoralLogsTableTableManager($_db, $_db.pastoralLogs)
        .filter((f) => f.memberId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_pastoralLogsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$MembersTableFilterComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get photoUrl => $composableBuilder(
      column: $table.photoUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get furigana => $composableBuilder(
      column: $table.furigana, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get joinDate => $composableBuilder(
      column: $table.joinDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get birthDate => $composableBuilder(
      column: $table.birthDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isBirthYearUnknown => $composableBuilder(
      column: $table.isBirthYearUnknown,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isBirthDayUnknown => $composableBuilder(
      column: $table.isBirthDayUnknown,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get baptismDate => $composableBuilder(
      column: $table.baptismDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isBaptismYearUnknown => $composableBuilder(
      column: $table.isBaptismYearUnknown,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isBaptismDayUnknown => $composableBuilder(
      column: $table.isBaptismDayUnknown,
      builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<MemberCategory?, MemberCategory, int>
      get category => $composableBuilder(
          column: $table.category,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<MinistryGroup?, MinistryGroup, int>
      get ministryGroup => $composableBuilder(
          column: $table.ministryGroup,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get favoriteHymn => $composableBuilder(
      column: $table.favoriteHymn, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deathDate => $composableBuilder(
      column: $table.deathDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isInSeparateList => $composableBuilder(
      column: $table.isInSeparateList,
      builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Gender?, Gender, int> get gender =>
      $composableBuilder(
          column: $table.gender,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<DateTime> get joinedAt => $composableBuilder(
      column: $table.joinedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> attendanceMembersRefs(
      Expression<bool> Function($$AttendanceMembersTableFilterComposer f) f) {
    final $$AttendanceMembersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.attendanceMembers,
        getReferencedColumn: (t) => t.memberId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AttendanceMembersTableFilterComposer(
              $db: $db,
              $table: $db.attendanceMembers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> meetingRegularsRefs(
      Expression<bool> Function($$MeetingRegularsTableFilterComposer f) f) {
    final $$MeetingRegularsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.meetingRegulars,
        getReferencedColumn: (t) => t.memberId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MeetingRegularsTableFilterComposer(
              $db: $db,
              $table: $db.meetingRegulars,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> memberMilestonesRefs(
      Expression<bool> Function($$MemberMilestonesTableFilterComposer f) f) {
    final $$MemberMilestonesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.memberMilestones,
        getReferencedColumn: (t) => t.memberId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MemberMilestonesTableFilterComposer(
              $db: $db,
              $table: $db.memberMilestones,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> ministryRolesRefs(
      Expression<bool> Function($$MinistryRolesTableFilterComposer f) f) {
    final $$MinistryRolesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.ministryRoles,
        getReferencedColumn: (t) => t.memberId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MinistryRolesTableFilterComposer(
              $db: $db,
              $table: $db.ministryRoles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> pastoralLogsRefs(
      Expression<bool> Function($$PastoralLogsTableFilterComposer f) f) {
    final $$PastoralLogsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.pastoralLogs,
        getReferencedColumn: (t) => t.memberId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PastoralLogsTableFilterComposer(
              $db: $db,
              $table: $db.pastoralLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MembersTableOrderingComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get photoUrl => $composableBuilder(
      column: $table.photoUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get furigana => $composableBuilder(
      column: $table.furigana, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get address => $composableBuilder(
      column: $table.address, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get joinDate => $composableBuilder(
      column: $table.joinDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get birthDate => $composableBuilder(
      column: $table.birthDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isBirthYearUnknown => $composableBuilder(
      column: $table.isBirthYearUnknown,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isBirthDayUnknown => $composableBuilder(
      column: $table.isBirthDayUnknown,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get baptismDate => $composableBuilder(
      column: $table.baptismDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isBaptismYearUnknown => $composableBuilder(
      column: $table.isBaptismYearUnknown,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isBaptismDayUnknown => $composableBuilder(
      column: $table.isBaptismDayUnknown,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ministryGroup => $composableBuilder(
      column: $table.ministryGroup,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get favoriteHymn => $composableBuilder(
      column: $table.favoriteHymn,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deathDate => $composableBuilder(
      column: $table.deathDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isInSeparateList => $composableBuilder(
      column: $table.isInSeparateList,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get gender => $composableBuilder(
      column: $table.gender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get joinedAt => $composableBuilder(
      column: $table.joinedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$MembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get photoUrl =>
      $composableBuilder(column: $table.photoUrl, builder: (column) => column);

  GeneratedColumn<String> get furigana =>
      $composableBuilder(column: $table.furigana, builder: (column) => column);

  GeneratedColumn<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<DateTime> get joinDate =>
      $composableBuilder(column: $table.joinDate, builder: (column) => column);

  GeneratedColumn<DateTime> get birthDate =>
      $composableBuilder(column: $table.birthDate, builder: (column) => column);

  GeneratedColumn<bool> get isBirthYearUnknown => $composableBuilder(
      column: $table.isBirthYearUnknown, builder: (column) => column);

  GeneratedColumn<bool> get isBirthDayUnknown => $composableBuilder(
      column: $table.isBirthDayUnknown, builder: (column) => column);

  GeneratedColumn<DateTime> get baptismDate => $composableBuilder(
      column: $table.baptismDate, builder: (column) => column);

  GeneratedColumn<bool> get isBaptismYearUnknown => $composableBuilder(
      column: $table.isBaptismYearUnknown, builder: (column) => column);

  GeneratedColumn<bool> get isBaptismDayUnknown => $composableBuilder(
      column: $table.isBaptismDayUnknown, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MemberCategory?, int> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MinistryGroup?, int> get ministryGroup =>
      $composableBuilder(
          column: $table.ministryGroup, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get favoriteHymn => $composableBuilder(
      column: $table.favoriteHymn, builder: (column) => column);

  GeneratedColumn<DateTime> get deathDate =>
      $composableBuilder(column: $table.deathDate, builder: (column) => column);

  GeneratedColumn<bool> get isInSeparateList => $composableBuilder(
      column: $table.isInSeparateList, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Gender?, int> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<DateTime> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> attendanceMembersRefs<T extends Object>(
      Expression<T> Function($$AttendanceMembersTableAnnotationComposer a) f) {
    final $$AttendanceMembersTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.attendanceMembers,
            getReferencedColumn: (t) => t.memberId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$AttendanceMembersTableAnnotationComposer(
                  $db: $db,
                  $table: $db.attendanceMembers,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> meetingRegularsRefs<T extends Object>(
      Expression<T> Function($$MeetingRegularsTableAnnotationComposer a) f) {
    final $$MeetingRegularsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.meetingRegulars,
        getReferencedColumn: (t) => t.memberId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MeetingRegularsTableAnnotationComposer(
              $db: $db,
              $table: $db.meetingRegulars,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> memberMilestonesRefs<T extends Object>(
      Expression<T> Function($$MemberMilestonesTableAnnotationComposer a) f) {
    final $$MemberMilestonesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.memberMilestones,
        getReferencedColumn: (t) => t.memberId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MemberMilestonesTableAnnotationComposer(
              $db: $db,
              $table: $db.memberMilestones,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> ministryRolesRefs<T extends Object>(
      Expression<T> Function($$MinistryRolesTableAnnotationComposer a) f) {
    final $$MinistryRolesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.ministryRoles,
        getReferencedColumn: (t) => t.memberId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MinistryRolesTableAnnotationComposer(
              $db: $db,
              $table: $db.ministryRoles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> pastoralLogsRefs<T extends Object>(
      Expression<T> Function($$PastoralLogsTableAnnotationComposer a) f) {
    final $$PastoralLogsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.pastoralLogs,
        getReferencedColumn: (t) => t.memberId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PastoralLogsTableAnnotationComposer(
              $db: $db,
              $table: $db.pastoralLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MembersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MembersTable,
    Member,
    $$MembersTableFilterComposer,
    $$MembersTableOrderingComposer,
    $$MembersTableAnnotationComposer,
    $$MembersTableCreateCompanionBuilder,
    $$MembersTableUpdateCompanionBuilder,
    (Member, $$MembersTableReferences),
    Member,
    PrefetchHooks Function(
        {bool attendanceMembersRefs,
        bool meetingRegularsRefs,
        bool memberMilestonesRefs,
        bool ministryRolesRefs,
        bool pastoralLogsRefs})> {
  $$MembersTableTableManager(_$AppDatabase db, $MembersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> photoUrl = const Value.absent(),
            Value<String?> furigana = const Value.absent(),
            Value<String?> phoneNumber = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> address = const Value.absent(),
            Value<DateTime> joinDate = const Value.absent(),
            Value<DateTime?> birthDate = const Value.absent(),
            Value<bool> isBirthYearUnknown = const Value.absent(),
            Value<bool> isBirthDayUnknown = const Value.absent(),
            Value<DateTime?> baptismDate = const Value.absent(),
            Value<bool> isBaptismYearUnknown = const Value.absent(),
            Value<bool> isBaptismDayUnknown = const Value.absent(),
            Value<MemberCategory?> category = const Value.absent(),
            Value<MinistryGroup?> ministryGroup = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> favoriteHymn = const Value.absent(),
            Value<DateTime?> deathDate = const Value.absent(),
            Value<bool> isInSeparateList = const Value.absent(),
            Value<Gender?> gender = const Value.absent(),
            Value<DateTime?> joinedAt = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              MembersCompanion(
            id: id,
            name: name,
            photoUrl: photoUrl,
            furigana: furigana,
            phoneNumber: phoneNumber,
            email: email,
            address: address,
            joinDate: joinDate,
            birthDate: birthDate,
            isBirthYearUnknown: isBirthYearUnknown,
            isBirthDayUnknown: isBirthDayUnknown,
            baptismDate: baptismDate,
            isBaptismYearUnknown: isBaptismYearUnknown,
            isBaptismDayUnknown: isBaptismDayUnknown,
            category: category,
            ministryGroup: ministryGroup,
            notes: notes,
            favoriteHymn: favoriteHymn,
            deathDate: deathDate,
            isInSeparateList: isInSeparateList,
            gender: gender,
            joinedAt: joinedAt,
            isActive: isActive,
            isDeleted: isDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String?> photoUrl = const Value.absent(),
            Value<String?> furigana = const Value.absent(),
            Value<String?> phoneNumber = const Value.absent(),
            Value<String?> email = const Value.absent(),
            Value<String?> address = const Value.absent(),
            required DateTime joinDate,
            Value<DateTime?> birthDate = const Value.absent(),
            Value<bool> isBirthYearUnknown = const Value.absent(),
            Value<bool> isBirthDayUnknown = const Value.absent(),
            Value<DateTime?> baptismDate = const Value.absent(),
            Value<bool> isBaptismYearUnknown = const Value.absent(),
            Value<bool> isBaptismDayUnknown = const Value.absent(),
            Value<MemberCategory?> category = const Value.absent(),
            Value<MinistryGroup?> ministryGroup = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> favoriteHymn = const Value.absent(),
            Value<DateTime?> deathDate = const Value.absent(),
            Value<bool> isInSeparateList = const Value.absent(),
            Value<Gender?> gender = const Value.absent(),
            Value<DateTime?> joinedAt = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
          }) =>
              MembersCompanion.insert(
            id: id,
            name: name,
            photoUrl: photoUrl,
            furigana: furigana,
            phoneNumber: phoneNumber,
            email: email,
            address: address,
            joinDate: joinDate,
            birthDate: birthDate,
            isBirthYearUnknown: isBirthYearUnknown,
            isBirthDayUnknown: isBirthDayUnknown,
            baptismDate: baptismDate,
            isBaptismYearUnknown: isBaptismYearUnknown,
            isBaptismDayUnknown: isBaptismDayUnknown,
            category: category,
            ministryGroup: ministryGroup,
            notes: notes,
            favoriteHymn: favoriteHymn,
            deathDate: deathDate,
            isInSeparateList: isInSeparateList,
            gender: gender,
            joinedAt: joinedAt,
            isActive: isActive,
            isDeleted: isDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$MembersTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {attendanceMembersRefs = false,
              meetingRegularsRefs = false,
              memberMilestonesRefs = false,
              ministryRolesRefs = false,
              pastoralLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (attendanceMembersRefs) db.attendanceMembers,
                if (meetingRegularsRefs) db.meetingRegulars,
                if (memberMilestonesRefs) db.memberMilestones,
                if (ministryRolesRefs) db.ministryRoles,
                if (pastoralLogsRefs) db.pastoralLogs
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (attendanceMembersRefs)
                    await $_getPrefetchedData<Member, $MembersTable,
                            AttendanceMember>(
                        currentTable: table,
                        referencedTable: $$MembersTableReferences
                            ._attendanceMembersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MembersTableReferences(db, table, p0)
                                .attendanceMembersRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.memberId == item.id),
                        typedResults: items),
                  if (meetingRegularsRefs)
                    await $_getPrefetchedData<Member, $MembersTable,
                            MeetingRegular>(
                        currentTable: table,
                        referencedTable: $$MembersTableReferences
                            ._meetingRegularsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MembersTableReferences(db, table, p0)
                                .meetingRegularsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.memberId == item.id),
                        typedResults: items),
                  if (memberMilestonesRefs)
                    await $_getPrefetchedData<Member, $MembersTable,
                            MemberMilestone>(
                        currentTable: table,
                        referencedTable: $$MembersTableReferences
                            ._memberMilestonesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MembersTableReferences(db, table, p0)
                                .memberMilestonesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.memberId == item.id),
                        typedResults: items),
                  if (ministryRolesRefs)
                    await $_getPrefetchedData<Member, $MembersTable,
                            MinistryRole>(
                        currentTable: table,
                        referencedTable: $$MembersTableReferences
                            ._ministryRolesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MembersTableReferences(db, table, p0)
                                .ministryRolesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.memberId == item.id),
                        typedResults: items),
                  if (pastoralLogsRefs)
                    await $_getPrefetchedData<Member, $MembersTable,
                            PastoralLog>(
                        currentTable: table,
                        referencedTable:
                            $$MembersTableReferences._pastoralLogsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MembersTableReferences(db, table, p0)
                                .pastoralLogsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.memberId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$MembersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MembersTable,
    Member,
    $$MembersTableFilterComposer,
    $$MembersTableOrderingComposer,
    $$MembersTableAnnotationComposer,
    $$MembersTableCreateCompanionBuilder,
    $$MembersTableUpdateCompanionBuilder,
    (Member, $$MembersTableReferences),
    Member,
    PrefetchHooks Function(
        {bool attendanceMembersRefs,
        bool meetingRegularsRefs,
        bool memberMilestonesRefs,
        bool ministryRolesRefs,
        bool pastoralLogsRefs})>;
typedef $$MeetingTypesTableCreateCompanionBuilder = MeetingTypesCompanion
    Function({
  Value<int> id,
  required String name,
  Value<String?> description,
  Value<String?> color,
  Value<int?> dayOfWeek,
  Value<int> displayOrder,
  Value<bool> isActive,
  Value<bool> isDeleted,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $$MeetingTypesTableUpdateCompanionBuilder = MeetingTypesCompanion
    Function({
  Value<int> id,
  Value<String> name,
  Value<String?> description,
  Value<String?> color,
  Value<int?> dayOfWeek,
  Value<int> displayOrder,
  Value<bool> isActive,
  Value<bool> isDeleted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

final class $$MeetingTypesTableReferences
    extends BaseReferences<_$AppDatabase, $MeetingTypesTable, MeetingType> {
  $$MeetingTypesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AttendanceRecordsTable, List<AttendanceRecord>>
      _attendanceRecordsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.attendanceRecords,
              aliasName: $_aliasNameGenerator(
                  db.meetingTypes.id, db.attendanceRecords.meetingTypeId));

  $$AttendanceRecordsTableProcessedTableManager get attendanceRecordsRefs {
    final manager = $$AttendanceRecordsTableTableManager(
            $_db, $_db.attendanceRecords)
        .filter((f) => f.meetingTypeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_attendanceRecordsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MeetingRegularsTable, List<MeetingRegular>>
      _meetingRegularsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.meetingRegulars,
              aliasName: $_aliasNameGenerator(
                  db.meetingTypes.id, db.meetingRegulars.meetingTypeId));

  $$MeetingRegularsTableProcessedTableManager get meetingRegularsRefs {
    final manager = $$MeetingRegularsTableTableManager(
            $_db, $_db.meetingRegulars)
        .filter((f) => f.meetingTypeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_meetingRegularsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$MeetingTypesTableFilterComposer
    extends Composer<_$AppDatabase, $MeetingTypesTable> {
  $$MeetingTypesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dayOfWeek => $composableBuilder(
      column: $table.dayOfWeek, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get displayOrder => $composableBuilder(
      column: $table.displayOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> attendanceRecordsRefs(
      Expression<bool> Function($$AttendanceRecordsTableFilterComposer f) f) {
    final $$AttendanceRecordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.attendanceRecords,
        getReferencedColumn: (t) => t.meetingTypeId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AttendanceRecordsTableFilterComposer(
              $db: $db,
              $table: $db.attendanceRecords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> meetingRegularsRefs(
      Expression<bool> Function($$MeetingRegularsTableFilterComposer f) f) {
    final $$MeetingRegularsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.meetingRegulars,
        getReferencedColumn: (t) => t.meetingTypeId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MeetingRegularsTableFilterComposer(
              $db: $db,
              $table: $db.meetingRegulars,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MeetingTypesTableOrderingComposer
    extends Composer<_$AppDatabase, $MeetingTypesTable> {
  $$MeetingTypesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dayOfWeek => $composableBuilder(
      column: $table.dayOfWeek, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get displayOrder => $composableBuilder(
      column: $table.displayOrder,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$MeetingTypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MeetingTypesTable> {
  $$MeetingTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get dayOfWeek =>
      $composableBuilder(column: $table.dayOfWeek, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
      column: $table.displayOrder, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> attendanceRecordsRefs<T extends Object>(
      Expression<T> Function($$AttendanceRecordsTableAnnotationComposer a) f) {
    final $$AttendanceRecordsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.attendanceRecords,
            getReferencedColumn: (t) => t.meetingTypeId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$AttendanceRecordsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.attendanceRecords,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> meetingRegularsRefs<T extends Object>(
      Expression<T> Function($$MeetingRegularsTableAnnotationComposer a) f) {
    final $$MeetingRegularsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.meetingRegulars,
        getReferencedColumn: (t) => t.meetingTypeId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MeetingRegularsTableAnnotationComposer(
              $db: $db,
              $table: $db.meetingRegulars,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MeetingTypesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MeetingTypesTable,
    MeetingType,
    $$MeetingTypesTableFilterComposer,
    $$MeetingTypesTableOrderingComposer,
    $$MeetingTypesTableAnnotationComposer,
    $$MeetingTypesTableCreateCompanionBuilder,
    $$MeetingTypesTableUpdateCompanionBuilder,
    (MeetingType, $$MeetingTypesTableReferences),
    MeetingType,
    PrefetchHooks Function(
        {bool attendanceRecordsRefs, bool meetingRegularsRefs})> {
  $$MeetingTypesTableTableManager(_$AppDatabase db, $MeetingTypesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeetingTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeetingTypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MeetingTypesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<String?> color = const Value.absent(),
            Value<int?> dayOfWeek = const Value.absent(),
            Value<int> displayOrder = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              MeetingTypesCompanion(
            id: id,
            name: name,
            description: description,
            color: color,
            dayOfWeek: dayOfWeek,
            displayOrder: displayOrder,
            isActive: isActive,
            isDeleted: isDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String?> description = const Value.absent(),
            Value<String?> color = const Value.absent(),
            Value<int?> dayOfWeek = const Value.absent(),
            Value<int> displayOrder = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
          }) =>
              MeetingTypesCompanion.insert(
            id: id,
            name: name,
            description: description,
            color: color,
            dayOfWeek: dayOfWeek,
            displayOrder: displayOrder,
            isActive: isActive,
            isDeleted: isDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$MeetingTypesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {attendanceRecordsRefs = false, meetingRegularsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (attendanceRecordsRefs) db.attendanceRecords,
                if (meetingRegularsRefs) db.meetingRegulars
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (attendanceRecordsRefs)
                    await $_getPrefetchedData<MeetingType, $MeetingTypesTable, AttendanceRecord>(
                        currentTable: table,
                        referencedTable: $$MeetingTypesTableReferences
                            ._attendanceRecordsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MeetingTypesTableReferences(db, table, p0)
                                .attendanceRecordsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.meetingTypeId == item.id),
                        typedResults: items),
                  if (meetingRegularsRefs)
                    await $_getPrefetchedData<MeetingType, $MeetingTypesTable,
                            MeetingRegular>(
                        currentTable: table,
                        referencedTable: $$MeetingTypesTableReferences
                            ._meetingRegularsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MeetingTypesTableReferences(db, table, p0)
                                .meetingRegularsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.meetingTypeId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$MeetingTypesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MeetingTypesTable,
    MeetingType,
    $$MeetingTypesTableFilterComposer,
    $$MeetingTypesTableOrderingComposer,
    $$MeetingTypesTableAnnotationComposer,
    $$MeetingTypesTableCreateCompanionBuilder,
    $$MeetingTypesTableUpdateCompanionBuilder,
    (MeetingType, $$MeetingTypesTableReferences),
    MeetingType,
    PrefetchHooks Function(
        {bool attendanceRecordsRefs, bool meetingRegularsRefs})>;
typedef $$AttendanceRecordsTableCreateCompanionBuilder
    = AttendanceRecordsCompanion Function({
  Value<int> id,
  required DateTime date,
  required int meetingTypeId,
  Value<String?> notes,
  Value<String?> memo,
  Value<String?> specialEventName,
  Value<int?> offeringAmount,
  Value<int> totalCount,
  Value<bool> isSummaryOnly,
  Value<int?> manualAdultCount,
  Value<int?> manualChildCount,
  Value<String?> cloudDocId,
  Value<DateTime?> lastSyncedAt,
  Value<bool> needsSync,
  Value<bool> isDeleted,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<String?> updatedBy,
});
typedef $$AttendanceRecordsTableUpdateCompanionBuilder
    = AttendanceRecordsCompanion Function({
  Value<int> id,
  Value<DateTime> date,
  Value<int> meetingTypeId,
  Value<String?> notes,
  Value<String?> memo,
  Value<String?> specialEventName,
  Value<int?> offeringAmount,
  Value<int> totalCount,
  Value<bool> isSummaryOnly,
  Value<int?> manualAdultCount,
  Value<int?> manualChildCount,
  Value<String?> cloudDocId,
  Value<DateTime?> lastSyncedAt,
  Value<bool> needsSync,
  Value<bool> isDeleted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<String?> updatedBy,
});

final class $$AttendanceRecordsTableReferences extends BaseReferences<
    _$AppDatabase, $AttendanceRecordsTable, AttendanceRecord> {
  $$AttendanceRecordsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $MeetingTypesTable _meetingTypeIdTable(_$AppDatabase db) =>
      db.meetingTypes.createAlias($_aliasNameGenerator(
          db.attendanceRecords.meetingTypeId, db.meetingTypes.id));

  $$MeetingTypesTableProcessedTableManager get meetingTypeId {
    final $_column = $_itemColumn<int>('meeting_type_id')!;

    final manager = $$MeetingTypesTableTableManager($_db, $_db.meetingTypes)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_meetingTypeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$AttendanceMembersTable, List<AttendanceMember>>
      _attendanceMembersRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.attendanceMembers,
              aliasName: $_aliasNameGenerator(
                  db.attendanceRecords.id, db.attendanceMembers.attendanceId));

  $$AttendanceMembersTableProcessedTableManager get attendanceMembersRefs {
    final manager = $$AttendanceMembersTableTableManager(
            $_db, $_db.attendanceMembers)
        .filter((f) => f.attendanceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_attendanceMembersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AttendanceGuestsTable, List<AttendanceGuest>>
      _attendanceGuestsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.attendanceGuests,
              aliasName: $_aliasNameGenerator(
                  db.attendanceRecords.id, db.attendanceGuests.attendanceId));

  $$AttendanceGuestsTableProcessedTableManager get attendanceGuestsRefs {
    final manager = $$AttendanceGuestsTableTableManager(
            $_db, $_db.attendanceGuests)
        .filter((f) => f.attendanceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_attendanceGuestsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$AttendanceRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceRecordsTable> {
  $$AttendanceRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get memo => $composableBuilder(
      column: $table.memo, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get specialEventName => $composableBuilder(
      column: $table.specialEventName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get offeringAmount => $composableBuilder(
      column: $table.offeringAmount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalCount => $composableBuilder(
      column: $table.totalCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSummaryOnly => $composableBuilder(
      column: $table.isSummaryOnly, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get manualAdultCount => $composableBuilder(
      column: $table.manualAdultCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get manualChildCount => $composableBuilder(
      column: $table.manualChildCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cloudDocId => $composableBuilder(
      column: $table.cloudDocId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get needsSync => $composableBuilder(
      column: $table.needsSync, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(
      column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  $$MeetingTypesTableFilterComposer get meetingTypeId {
    final $$MeetingTypesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.meetingTypeId,
        referencedTable: $db.meetingTypes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MeetingTypesTableFilterComposer(
              $db: $db,
              $table: $db.meetingTypes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> attendanceMembersRefs(
      Expression<bool> Function($$AttendanceMembersTableFilterComposer f) f) {
    final $$AttendanceMembersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.attendanceMembers,
        getReferencedColumn: (t) => t.attendanceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AttendanceMembersTableFilterComposer(
              $db: $db,
              $table: $db.attendanceMembers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> attendanceGuestsRefs(
      Expression<bool> Function($$AttendanceGuestsTableFilterComposer f) f) {
    final $$AttendanceGuestsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.attendanceGuests,
        getReferencedColumn: (t) => t.attendanceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AttendanceGuestsTableFilterComposer(
              $db: $db,
              $table: $db.attendanceGuests,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$AttendanceRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceRecordsTable> {
  $$AttendanceRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get memo => $composableBuilder(
      column: $table.memo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get specialEventName => $composableBuilder(
      column: $table.specialEventName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get offeringAmount => $composableBuilder(
      column: $table.offeringAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalCount => $composableBuilder(
      column: $table.totalCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSummaryOnly => $composableBuilder(
      column: $table.isSummaryOnly,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get manualAdultCount => $composableBuilder(
      column: $table.manualAdultCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get manualChildCount => $composableBuilder(
      column: $table.manualChildCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cloudDocId => $composableBuilder(
      column: $table.cloudDocId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get needsSync => $composableBuilder(
      column: $table.needsSync, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(
      column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  $$MeetingTypesTableOrderingComposer get meetingTypeId {
    final $$MeetingTypesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.meetingTypeId,
        referencedTable: $db.meetingTypes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MeetingTypesTableOrderingComposer(
              $db: $db,
              $table: $db.meetingTypes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AttendanceRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceRecordsTable> {
  $$AttendanceRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get memo =>
      $composableBuilder(column: $table.memo, builder: (column) => column);

  GeneratedColumn<String> get specialEventName => $composableBuilder(
      column: $table.specialEventName, builder: (column) => column);

  GeneratedColumn<int> get offeringAmount => $composableBuilder(
      column: $table.offeringAmount, builder: (column) => column);

  GeneratedColumn<int> get totalCount => $composableBuilder(
      column: $table.totalCount, builder: (column) => column);

  GeneratedColumn<bool> get isSummaryOnly => $composableBuilder(
      column: $table.isSummaryOnly, builder: (column) => column);

  GeneratedColumn<int> get manualAdultCount => $composableBuilder(
      column: $table.manualAdultCount, builder: (column) => column);

  GeneratedColumn<int> get manualChildCount => $composableBuilder(
      column: $table.manualChildCount, builder: (column) => column);

  GeneratedColumn<String> get cloudDocId => $composableBuilder(
      column: $table.cloudDocId, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => column);

  GeneratedColumn<bool> get needsSync =>
      $composableBuilder(column: $table.needsSync, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  $$MeetingTypesTableAnnotationComposer get meetingTypeId {
    final $$MeetingTypesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.meetingTypeId,
        referencedTable: $db.meetingTypes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MeetingTypesTableAnnotationComposer(
              $db: $db,
              $table: $db.meetingTypes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> attendanceMembersRefs<T extends Object>(
      Expression<T> Function($$AttendanceMembersTableAnnotationComposer a) f) {
    final $$AttendanceMembersTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.attendanceMembers,
            getReferencedColumn: (t) => t.attendanceId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$AttendanceMembersTableAnnotationComposer(
                  $db: $db,
                  $table: $db.attendanceMembers,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> attendanceGuestsRefs<T extends Object>(
      Expression<T> Function($$AttendanceGuestsTableAnnotationComposer a) f) {
    final $$AttendanceGuestsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.attendanceGuests,
        getReferencedColumn: (t) => t.attendanceId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AttendanceGuestsTableAnnotationComposer(
              $db: $db,
              $table: $db.attendanceGuests,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$AttendanceRecordsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AttendanceRecordsTable,
    AttendanceRecord,
    $$AttendanceRecordsTableFilterComposer,
    $$AttendanceRecordsTableOrderingComposer,
    $$AttendanceRecordsTableAnnotationComposer,
    $$AttendanceRecordsTableCreateCompanionBuilder,
    $$AttendanceRecordsTableUpdateCompanionBuilder,
    (AttendanceRecord, $$AttendanceRecordsTableReferences),
    AttendanceRecord,
    PrefetchHooks Function(
        {bool meetingTypeId,
        bool attendanceMembersRefs,
        bool attendanceGuestsRefs})> {
  $$AttendanceRecordsTableTableManager(
      _$AppDatabase db, $AttendanceRecordsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendanceRecordsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<int> meetingTypeId = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String?> memo = const Value.absent(),
            Value<String?> specialEventName = const Value.absent(),
            Value<int?> offeringAmount = const Value.absent(),
            Value<int> totalCount = const Value.absent(),
            Value<bool> isSummaryOnly = const Value.absent(),
            Value<int?> manualAdultCount = const Value.absent(),
            Value<int?> manualChildCount = const Value.absent(),
            Value<String?> cloudDocId = const Value.absent(),
            Value<DateTime?> lastSyncedAt = const Value.absent(),
            Value<bool> needsSync = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<String?> updatedBy = const Value.absent(),
          }) =>
              AttendanceRecordsCompanion(
            id: id,
            date: date,
            meetingTypeId: meetingTypeId,
            notes: notes,
            memo: memo,
            specialEventName: specialEventName,
            offeringAmount: offeringAmount,
            totalCount: totalCount,
            isSummaryOnly: isSummaryOnly,
            manualAdultCount: manualAdultCount,
            manualChildCount: manualChildCount,
            cloudDocId: cloudDocId,
            lastSyncedAt: lastSyncedAt,
            needsSync: needsSync,
            isDeleted: isDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
            updatedBy: updatedBy,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime date,
            required int meetingTypeId,
            Value<String?> notes = const Value.absent(),
            Value<String?> memo = const Value.absent(),
            Value<String?> specialEventName = const Value.absent(),
            Value<int?> offeringAmount = const Value.absent(),
            Value<int> totalCount = const Value.absent(),
            Value<bool> isSummaryOnly = const Value.absent(),
            Value<int?> manualAdultCount = const Value.absent(),
            Value<int?> manualChildCount = const Value.absent(),
            Value<String?> cloudDocId = const Value.absent(),
            Value<DateTime?> lastSyncedAt = const Value.absent(),
            Value<bool> needsSync = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<String?> updatedBy = const Value.absent(),
          }) =>
              AttendanceRecordsCompanion.insert(
            id: id,
            date: date,
            meetingTypeId: meetingTypeId,
            notes: notes,
            memo: memo,
            specialEventName: specialEventName,
            offeringAmount: offeringAmount,
            totalCount: totalCount,
            isSummaryOnly: isSummaryOnly,
            manualAdultCount: manualAdultCount,
            manualChildCount: manualChildCount,
            cloudDocId: cloudDocId,
            lastSyncedAt: lastSyncedAt,
            needsSync: needsSync,
            isDeleted: isDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
            updatedBy: updatedBy,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$AttendanceRecordsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {meetingTypeId = false,
              attendanceMembersRefs = false,
              attendanceGuestsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (attendanceMembersRefs) db.attendanceMembers,
                if (attendanceGuestsRefs) db.attendanceGuests
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (meetingTypeId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.meetingTypeId,
                    referencedTable: $$AttendanceRecordsTableReferences
                        ._meetingTypeIdTable(db),
                    referencedColumn: $$AttendanceRecordsTableReferences
                        ._meetingTypeIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (attendanceMembersRefs)
                    await $_getPrefetchedData<AttendanceRecord,
                            $AttendanceRecordsTable, AttendanceMember>(
                        currentTable: table,
                        referencedTable: $$AttendanceRecordsTableReferences
                            ._attendanceMembersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$AttendanceRecordsTableReferences(db, table, p0)
                                .attendanceMembersRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.attendanceId == item.id),
                        typedResults: items),
                  if (attendanceGuestsRefs)
                    await $_getPrefetchedData<AttendanceRecord,
                            $AttendanceRecordsTable, AttendanceGuest>(
                        currentTable: table,
                        referencedTable: $$AttendanceRecordsTableReferences
                            ._attendanceGuestsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$AttendanceRecordsTableReferences(db, table, p0)
                                .attendanceGuestsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.attendanceId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$AttendanceRecordsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AttendanceRecordsTable,
    AttendanceRecord,
    $$AttendanceRecordsTableFilterComposer,
    $$AttendanceRecordsTableOrderingComposer,
    $$AttendanceRecordsTableAnnotationComposer,
    $$AttendanceRecordsTableCreateCompanionBuilder,
    $$AttendanceRecordsTableUpdateCompanionBuilder,
    (AttendanceRecord, $$AttendanceRecordsTableReferences),
    AttendanceRecord,
    PrefetchHooks Function(
        {bool meetingTypeId,
        bool attendanceMembersRefs,
        bool attendanceGuestsRefs})>;
typedef $$AttendanceMembersTableCreateCompanionBuilder
    = AttendanceMembersCompanion Function({
  required int attendanceId,
  required int memberId,
  required DateTime checkedAt,
  Value<AttendanceMethod?> method,
  Value<String?> memo,
  Value<bool> isDeleted,
  Value<DateTime?> updatedAt,
  Value<int> rowid,
});
typedef $$AttendanceMembersTableUpdateCompanionBuilder
    = AttendanceMembersCompanion Function({
  Value<int> attendanceId,
  Value<int> memberId,
  Value<DateTime> checkedAt,
  Value<AttendanceMethod?> method,
  Value<String?> memo,
  Value<bool> isDeleted,
  Value<DateTime?> updatedAt,
  Value<int> rowid,
});

final class $$AttendanceMembersTableReferences extends BaseReferences<
    _$AppDatabase, $AttendanceMembersTable, AttendanceMember> {
  $$AttendanceMembersTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $AttendanceRecordsTable _attendanceIdTable(_$AppDatabase db) =>
      db.attendanceRecords.createAlias($_aliasNameGenerator(
          db.attendanceMembers.attendanceId, db.attendanceRecords.id));

  $$AttendanceRecordsTableProcessedTableManager get attendanceId {
    final $_column = $_itemColumn<int>('attendance_id')!;

    final manager =
        $$AttendanceRecordsTableTableManager($_db, $_db.attendanceRecords)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_attendanceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $MembersTable _memberIdTable(_$AppDatabase db) =>
      db.members.createAlias(
          $_aliasNameGenerator(db.attendanceMembers.memberId, db.members.id));

  $$MembersTableProcessedTableManager get memberId {
    final $_column = $_itemColumn<int>('member_id')!;

    final manager = $$MembersTableTableManager($_db, $_db.members)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_memberIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$AttendanceMembersTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceMembersTable> {
  $$AttendanceMembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get checkedAt => $composableBuilder(
      column: $table.checkedAt, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<AttendanceMethod?, AttendanceMethod, int>
      get method => $composableBuilder(
          column: $table.method,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get memo => $composableBuilder(
      column: $table.memo, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$AttendanceRecordsTableFilterComposer get attendanceId {
    final $$AttendanceRecordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.attendanceId,
        referencedTable: $db.attendanceRecords,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AttendanceRecordsTableFilterComposer(
              $db: $db,
              $table: $db.attendanceRecords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MembersTableFilterComposer get memberId {
    final $$MembersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableFilterComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AttendanceMembersTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceMembersTable> {
  $$AttendanceMembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get checkedAt => $composableBuilder(
      column: $table.checkedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get method => $composableBuilder(
      column: $table.method, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get memo => $composableBuilder(
      column: $table.memo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$AttendanceRecordsTableOrderingComposer get attendanceId {
    final $$AttendanceRecordsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.attendanceId,
        referencedTable: $db.attendanceRecords,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AttendanceRecordsTableOrderingComposer(
              $db: $db,
              $table: $db.attendanceRecords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MembersTableOrderingComposer get memberId {
    final $$MembersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableOrderingComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AttendanceMembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceMembersTable> {
  $$AttendanceMembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AttendanceMethod?, int> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get memo =>
      $composableBuilder(column: $table.memo, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$AttendanceRecordsTableAnnotationComposer get attendanceId {
    final $$AttendanceRecordsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.attendanceId,
            referencedTable: $db.attendanceRecords,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$AttendanceRecordsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.attendanceRecords,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }

  $$MembersTableAnnotationComposer get memberId {
    final $$MembersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableAnnotationComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AttendanceMembersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AttendanceMembersTable,
    AttendanceMember,
    $$AttendanceMembersTableFilterComposer,
    $$AttendanceMembersTableOrderingComposer,
    $$AttendanceMembersTableAnnotationComposer,
    $$AttendanceMembersTableCreateCompanionBuilder,
    $$AttendanceMembersTableUpdateCompanionBuilder,
    (AttendanceMember, $$AttendanceMembersTableReferences),
    AttendanceMember,
    PrefetchHooks Function({bool attendanceId, bool memberId})> {
  $$AttendanceMembersTableTableManager(
      _$AppDatabase db, $AttendanceMembersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceMembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceMembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendanceMembersTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> attendanceId = const Value.absent(),
            Value<int> memberId = const Value.absent(),
            Value<DateTime> checkedAt = const Value.absent(),
            Value<AttendanceMethod?> method = const Value.absent(),
            Value<String?> memo = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AttendanceMembersCompanion(
            attendanceId: attendanceId,
            memberId: memberId,
            checkedAt: checkedAt,
            method: method,
            memo: memo,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int attendanceId,
            required int memberId,
            required DateTime checkedAt,
            Value<AttendanceMethod?> method = const Value.absent(),
            Value<String?> memo = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AttendanceMembersCompanion.insert(
            attendanceId: attendanceId,
            memberId: memberId,
            checkedAt: checkedAt,
            method: method,
            memo: memo,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$AttendanceMembersTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({attendanceId = false, memberId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (attendanceId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.attendanceId,
                    referencedTable: $$AttendanceMembersTableReferences
                        ._attendanceIdTable(db),
                    referencedColumn: $$AttendanceMembersTableReferences
                        ._attendanceIdTable(db)
                        .id,
                  ) as T;
                }
                if (memberId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.memberId,
                    referencedTable:
                        $$AttendanceMembersTableReferences._memberIdTable(db),
                    referencedColumn: $$AttendanceMembersTableReferences
                        ._memberIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$AttendanceMembersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AttendanceMembersTable,
    AttendanceMember,
    $$AttendanceMembersTableFilterComposer,
    $$AttendanceMembersTableOrderingComposer,
    $$AttendanceMembersTableAnnotationComposer,
    $$AttendanceMembersTableCreateCompanionBuilder,
    $$AttendanceMembersTableUpdateCompanionBuilder,
    (AttendanceMember, $$AttendanceMembersTableReferences),
    AttendanceMember,
    PrefetchHooks Function({bool attendanceId, bool memberId})>;
typedef $$MeetingRegularsTableCreateCompanionBuilder = MeetingRegularsCompanion
    Function({
  required int meetingTypeId,
  required int memberId,
  required DateTime createdAt,
  Value<bool> isDeleted,
  Value<DateTime?> updatedAt,
  Value<int> rowid,
});
typedef $$MeetingRegularsTableUpdateCompanionBuilder = MeetingRegularsCompanion
    Function({
  Value<int> meetingTypeId,
  Value<int> memberId,
  Value<DateTime> createdAt,
  Value<bool> isDeleted,
  Value<DateTime?> updatedAt,
  Value<int> rowid,
});

final class $$MeetingRegularsTableReferences extends BaseReferences<
    _$AppDatabase, $MeetingRegularsTable, MeetingRegular> {
  $$MeetingRegularsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $MeetingTypesTable _meetingTypeIdTable(_$AppDatabase db) =>
      db.meetingTypes.createAlias($_aliasNameGenerator(
          db.meetingRegulars.meetingTypeId, db.meetingTypes.id));

  $$MeetingTypesTableProcessedTableManager get meetingTypeId {
    final $_column = $_itemColumn<int>('meeting_type_id')!;

    final manager = $$MeetingTypesTableTableManager($_db, $_db.meetingTypes)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_meetingTypeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $MembersTable _memberIdTable(_$AppDatabase db) =>
      db.members.createAlias(
          $_aliasNameGenerator(db.meetingRegulars.memberId, db.members.id));

  $$MembersTableProcessedTableManager get memberId {
    final $_column = $_itemColumn<int>('member_id')!;

    final manager = $$MembersTableTableManager($_db, $_db.members)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_memberIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MeetingRegularsTableFilterComposer
    extends Composer<_$AppDatabase, $MeetingRegularsTable> {
  $$MeetingRegularsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$MeetingTypesTableFilterComposer get meetingTypeId {
    final $$MeetingTypesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.meetingTypeId,
        referencedTable: $db.meetingTypes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MeetingTypesTableFilterComposer(
              $db: $db,
              $table: $db.meetingTypes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MembersTableFilterComposer get memberId {
    final $$MembersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableFilterComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MeetingRegularsTableOrderingComposer
    extends Composer<_$AppDatabase, $MeetingRegularsTable> {
  $$MeetingRegularsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$MeetingTypesTableOrderingComposer get meetingTypeId {
    final $$MeetingTypesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.meetingTypeId,
        referencedTable: $db.meetingTypes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MeetingTypesTableOrderingComposer(
              $db: $db,
              $table: $db.meetingTypes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MembersTableOrderingComposer get memberId {
    final $$MembersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableOrderingComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MeetingRegularsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MeetingRegularsTable> {
  $$MeetingRegularsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MeetingTypesTableAnnotationComposer get meetingTypeId {
    final $$MeetingTypesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.meetingTypeId,
        referencedTable: $db.meetingTypes,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MeetingTypesTableAnnotationComposer(
              $db: $db,
              $table: $db.meetingTypes,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MembersTableAnnotationComposer get memberId {
    final $$MembersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableAnnotationComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MeetingRegularsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MeetingRegularsTable,
    MeetingRegular,
    $$MeetingRegularsTableFilterComposer,
    $$MeetingRegularsTableOrderingComposer,
    $$MeetingRegularsTableAnnotationComposer,
    $$MeetingRegularsTableCreateCompanionBuilder,
    $$MeetingRegularsTableUpdateCompanionBuilder,
    (MeetingRegular, $$MeetingRegularsTableReferences),
    MeetingRegular,
    PrefetchHooks Function({bool meetingTypeId, bool memberId})> {
  $$MeetingRegularsTableTableManager(
      _$AppDatabase db, $MeetingRegularsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeetingRegularsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeetingRegularsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MeetingRegularsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> meetingTypeId = const Value.absent(),
            Value<int> memberId = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MeetingRegularsCompanion(
            meetingTypeId: meetingTypeId,
            memberId: memberId,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int meetingTypeId,
            required int memberId,
            required DateTime createdAt,
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime?> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MeetingRegularsCompanion.insert(
            meetingTypeId: meetingTypeId,
            memberId: memberId,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$MeetingRegularsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({meetingTypeId = false, memberId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (meetingTypeId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.meetingTypeId,
                    referencedTable: $$MeetingRegularsTableReferences
                        ._meetingTypeIdTable(db),
                    referencedColumn: $$MeetingRegularsTableReferences
                        ._meetingTypeIdTable(db)
                        .id,
                  ) as T;
                }
                if (memberId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.memberId,
                    referencedTable:
                        $$MeetingRegularsTableReferences._memberIdTable(db),
                    referencedColumn:
                        $$MeetingRegularsTableReferences._memberIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$MeetingRegularsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MeetingRegularsTable,
    MeetingRegular,
    $$MeetingRegularsTableFilterComposer,
    $$MeetingRegularsTableOrderingComposer,
    $$MeetingRegularsTableAnnotationComposer,
    $$MeetingRegularsTableCreateCompanionBuilder,
    $$MeetingRegularsTableUpdateCompanionBuilder,
    (MeetingRegular, $$MeetingRegularsTableReferences),
    MeetingRegular,
    PrefetchHooks Function({bool meetingTypeId, bool memberId})>;
typedef $$MemberMilestonesTableCreateCompanionBuilder
    = MemberMilestonesCompanion Function({
  Value<int> id,
  required int memberId,
  required DateTime date,
  required String title,
  Value<String?> description,
  required DateTime createdAt,
  Value<bool> isDeleted,
  required DateTime updatedAt,
});
typedef $$MemberMilestonesTableUpdateCompanionBuilder
    = MemberMilestonesCompanion Function({
  Value<int> id,
  Value<int> memberId,
  Value<DateTime> date,
  Value<String> title,
  Value<String?> description,
  Value<DateTime> createdAt,
  Value<bool> isDeleted,
  Value<DateTime> updatedAt,
});

final class $$MemberMilestonesTableReferences extends BaseReferences<
    _$AppDatabase, $MemberMilestonesTable, MemberMilestone> {
  $$MemberMilestonesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $MembersTable _memberIdTable(_$AppDatabase db) =>
      db.members.createAlias(
          $_aliasNameGenerator(db.memberMilestones.memberId, db.members.id));

  $$MembersTableProcessedTableManager get memberId {
    final $_column = $_itemColumn<int>('member_id')!;

    final manager = $$MembersTableTableManager($_db, $_db.members)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_memberIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MemberMilestonesTableFilterComposer
    extends Composer<_$AppDatabase, $MemberMilestonesTable> {
  $$MemberMilestonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$MembersTableFilterComposer get memberId {
    final $$MembersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableFilterComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MemberMilestonesTableOrderingComposer
    extends Composer<_$AppDatabase, $MemberMilestonesTable> {
  $$MemberMilestonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$MembersTableOrderingComposer get memberId {
    final $$MembersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableOrderingComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MemberMilestonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemberMilestonesTable> {
  $$MemberMilestonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MembersTableAnnotationComposer get memberId {
    final $$MembersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableAnnotationComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MemberMilestonesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MemberMilestonesTable,
    MemberMilestone,
    $$MemberMilestonesTableFilterComposer,
    $$MemberMilestonesTableOrderingComposer,
    $$MemberMilestonesTableAnnotationComposer,
    $$MemberMilestonesTableCreateCompanionBuilder,
    $$MemberMilestonesTableUpdateCompanionBuilder,
    (MemberMilestone, $$MemberMilestonesTableReferences),
    MemberMilestone,
    PrefetchHooks Function({bool memberId})> {
  $$MemberMilestonesTableTableManager(
      _$AppDatabase db, $MemberMilestonesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemberMilestonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemberMilestonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemberMilestonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> memberId = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String?> description = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              MemberMilestonesCompanion(
            id: id,
            memberId: memberId,
            date: date,
            title: title,
            description: description,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int memberId,
            required DateTime date,
            required String title,
            Value<String?> description = const Value.absent(),
            required DateTime createdAt,
            Value<bool> isDeleted = const Value.absent(),
            required DateTime updatedAt,
          }) =>
              MemberMilestonesCompanion.insert(
            id: id,
            memberId: memberId,
            date: date,
            title: title,
            description: description,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$MemberMilestonesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({memberId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (memberId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.memberId,
                    referencedTable:
                        $$MemberMilestonesTableReferences._memberIdTable(db),
                    referencedColumn:
                        $$MemberMilestonesTableReferences._memberIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$MemberMilestonesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MemberMilestonesTable,
    MemberMilestone,
    $$MemberMilestonesTableFilterComposer,
    $$MemberMilestonesTableOrderingComposer,
    $$MemberMilestonesTableAnnotationComposer,
    $$MemberMilestonesTableCreateCompanionBuilder,
    $$MemberMilestonesTableUpdateCompanionBuilder,
    (MemberMilestone, $$MemberMilestonesTableReferences),
    MemberMilestone,
    PrefetchHooks Function({bool memberId})>;
typedef $$MinistryRolesTableCreateCompanionBuilder = MinistryRolesCompanion
    Function({
  Value<int> id,
  required int memberId,
  required String role,
  required DateTime startDate,
  Value<DateTime?> endDate,
  required DateTime createdAt,
  Value<bool> isDeleted,
  required DateTime updatedAt,
});
typedef $$MinistryRolesTableUpdateCompanionBuilder = MinistryRolesCompanion
    Function({
  Value<int> id,
  Value<int> memberId,
  Value<String> role,
  Value<DateTime> startDate,
  Value<DateTime?> endDate,
  Value<DateTime> createdAt,
  Value<bool> isDeleted,
  Value<DateTime> updatedAt,
});

final class $$MinistryRolesTableReferences
    extends BaseReferences<_$AppDatabase, $MinistryRolesTable, MinistryRole> {
  $$MinistryRolesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $MembersTable _memberIdTable(_$AppDatabase db) =>
      db.members.createAlias(
          $_aliasNameGenerator(db.ministryRoles.memberId, db.members.id));

  $$MembersTableProcessedTableManager get memberId {
    final $_column = $_itemColumn<int>('member_id')!;

    final manager = $$MembersTableTableManager($_db, $_db.members)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_memberIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$MinistryRolesTableFilterComposer
    extends Composer<_$AppDatabase, $MinistryRolesTable> {
  $$MinistryRolesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$MembersTableFilterComposer get memberId {
    final $$MembersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableFilterComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MinistryRolesTableOrderingComposer
    extends Composer<_$AppDatabase, $MinistryRolesTable> {
  $$MinistryRolesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$MembersTableOrderingComposer get memberId {
    final $$MembersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableOrderingComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MinistryRolesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MinistryRolesTable> {
  $$MinistryRolesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MembersTableAnnotationComposer get memberId {
    final $$MembersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableAnnotationComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MinistryRolesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MinistryRolesTable,
    MinistryRole,
    $$MinistryRolesTableFilterComposer,
    $$MinistryRolesTableOrderingComposer,
    $$MinistryRolesTableAnnotationComposer,
    $$MinistryRolesTableCreateCompanionBuilder,
    $$MinistryRolesTableUpdateCompanionBuilder,
    (MinistryRole, $$MinistryRolesTableReferences),
    MinistryRole,
    PrefetchHooks Function({bool memberId})> {
  $$MinistryRolesTableTableManager(_$AppDatabase db, $MinistryRolesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MinistryRolesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MinistryRolesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MinistryRolesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> memberId = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<DateTime> startDate = const Value.absent(),
            Value<DateTime?> endDate = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              MinistryRolesCompanion(
            id: id,
            memberId: memberId,
            role: role,
            startDate: startDate,
            endDate: endDate,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int memberId,
            required String role,
            required DateTime startDate,
            Value<DateTime?> endDate = const Value.absent(),
            required DateTime createdAt,
            Value<bool> isDeleted = const Value.absent(),
            required DateTime updatedAt,
          }) =>
              MinistryRolesCompanion.insert(
            id: id,
            memberId: memberId,
            role: role,
            startDate: startDate,
            endDate: endDate,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$MinistryRolesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({memberId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (memberId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.memberId,
                    referencedTable:
                        $$MinistryRolesTableReferences._memberIdTable(db),
                    referencedColumn:
                        $$MinistryRolesTableReferences._memberIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$MinistryRolesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MinistryRolesTable,
    MinistryRole,
    $$MinistryRolesTableFilterComposer,
    $$MinistryRolesTableOrderingComposer,
    $$MinistryRolesTableAnnotationComposer,
    $$MinistryRolesTableCreateCompanionBuilder,
    $$MinistryRolesTableUpdateCompanionBuilder,
    (MinistryRole, $$MinistryRolesTableReferences),
    MinistryRole,
    PrefetchHooks Function({bool memberId})>;
typedef $$FamilyRelationshipsTableCreateCompanionBuilder
    = FamilyRelationshipsCompanion Function({
  Value<int> id,
  required int fromMemberId,
  required int toMemberId,
  required String relationship,
  required DateTime createdAt,
  Value<bool> isDeleted,
  required DateTime updatedAt,
});
typedef $$FamilyRelationshipsTableUpdateCompanionBuilder
    = FamilyRelationshipsCompanion Function({
  Value<int> id,
  Value<int> fromMemberId,
  Value<int> toMemberId,
  Value<String> relationship,
  Value<DateTime> createdAt,
  Value<bool> isDeleted,
  Value<DateTime> updatedAt,
});

final class $$FamilyRelationshipsTableReferences extends BaseReferences<
    _$AppDatabase, $FamilyRelationshipsTable, FamilyRelationship> {
  $$FamilyRelationshipsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $MembersTable _fromMemberIdTable(_$AppDatabase db) =>
      db.members.createAlias($_aliasNameGenerator(
          db.familyRelationships.fromMemberId, db.members.id));

  $$MembersTableProcessedTableManager get fromMemberId {
    final $_column = $_itemColumn<int>('from_member_id')!;

    final manager = $$MembersTableTableManager($_db, $_db.members)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fromMemberIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $MembersTable _toMemberIdTable(_$AppDatabase db) =>
      db.members.createAlias($_aliasNameGenerator(
          db.familyRelationships.toMemberId, db.members.id));

  $$MembersTableProcessedTableManager get toMemberId {
    final $_column = $_itemColumn<int>('to_member_id')!;

    final manager = $$MembersTableTableManager($_db, $_db.members)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_toMemberIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$FamilyRelationshipsTableFilterComposer
    extends Composer<_$AppDatabase, $FamilyRelationshipsTable> {
  $$FamilyRelationshipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get relationship => $composableBuilder(
      column: $table.relationship, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$MembersTableFilterComposer get fromMemberId {
    final $$MembersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fromMemberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableFilterComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MembersTableFilterComposer get toMemberId {
    final $$MembersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.toMemberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableFilterComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FamilyRelationshipsTableOrderingComposer
    extends Composer<_$AppDatabase, $FamilyRelationshipsTable> {
  $$FamilyRelationshipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get relationship => $composableBuilder(
      column: $table.relationship,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$MembersTableOrderingComposer get fromMemberId {
    final $$MembersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fromMemberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableOrderingComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MembersTableOrderingComposer get toMemberId {
    final $$MembersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.toMemberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableOrderingComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FamilyRelationshipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FamilyRelationshipsTable> {
  $$FamilyRelationshipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get relationship => $composableBuilder(
      column: $table.relationship, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MembersTableAnnotationComposer get fromMemberId {
    final $$MembersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.fromMemberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableAnnotationComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$MembersTableAnnotationComposer get toMemberId {
    final $$MembersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.toMemberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableAnnotationComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FamilyRelationshipsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FamilyRelationshipsTable,
    FamilyRelationship,
    $$FamilyRelationshipsTableFilterComposer,
    $$FamilyRelationshipsTableOrderingComposer,
    $$FamilyRelationshipsTableAnnotationComposer,
    $$FamilyRelationshipsTableCreateCompanionBuilder,
    $$FamilyRelationshipsTableUpdateCompanionBuilder,
    (FamilyRelationship, $$FamilyRelationshipsTableReferences),
    FamilyRelationship,
    PrefetchHooks Function({bool fromMemberId, bool toMemberId})> {
  $$FamilyRelationshipsTableTableManager(
      _$AppDatabase db, $FamilyRelationshipsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FamilyRelationshipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FamilyRelationshipsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FamilyRelationshipsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> fromMemberId = const Value.absent(),
            Value<int> toMemberId = const Value.absent(),
            Value<String> relationship = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              FamilyRelationshipsCompanion(
            id: id,
            fromMemberId: fromMemberId,
            toMemberId: toMemberId,
            relationship: relationship,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int fromMemberId,
            required int toMemberId,
            required String relationship,
            required DateTime createdAt,
            Value<bool> isDeleted = const Value.absent(),
            required DateTime updatedAt,
          }) =>
              FamilyRelationshipsCompanion.insert(
            id: id,
            fromMemberId: fromMemberId,
            toMemberId: toMemberId,
            relationship: relationship,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$FamilyRelationshipsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({fromMemberId = false, toMemberId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (fromMemberId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.fromMemberId,
                    referencedTable: $$FamilyRelationshipsTableReferences
                        ._fromMemberIdTable(db),
                    referencedColumn: $$FamilyRelationshipsTableReferences
                        ._fromMemberIdTable(db)
                        .id,
                  ) as T;
                }
                if (toMemberId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.toMemberId,
                    referencedTable: $$FamilyRelationshipsTableReferences
                        ._toMemberIdTable(db),
                    referencedColumn: $$FamilyRelationshipsTableReferences
                        ._toMemberIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$FamilyRelationshipsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FamilyRelationshipsTable,
    FamilyRelationship,
    $$FamilyRelationshipsTableFilterComposer,
    $$FamilyRelationshipsTableOrderingComposer,
    $$FamilyRelationshipsTableAnnotationComposer,
    $$FamilyRelationshipsTableCreateCompanionBuilder,
    $$FamilyRelationshipsTableUpdateCompanionBuilder,
    (FamilyRelationship, $$FamilyRelationshipsTableReferences),
    FamilyRelationship,
    PrefetchHooks Function({bool fromMemberId, bool toMemberId})>;
typedef $$PastoralLogsTableCreateCompanionBuilder = PastoralLogsCompanion
    Function({
  Value<int> id,
  required int memberId,
  required DateTime recordedAt,
  required String content,
  required DateTime createdAt,
  Value<bool> isDeleted,
  required DateTime updatedAt,
});
typedef $$PastoralLogsTableUpdateCompanionBuilder = PastoralLogsCompanion
    Function({
  Value<int> id,
  Value<int> memberId,
  Value<DateTime> recordedAt,
  Value<String> content,
  Value<DateTime> createdAt,
  Value<bool> isDeleted,
  Value<DateTime> updatedAt,
});

final class $$PastoralLogsTableReferences
    extends BaseReferences<_$AppDatabase, $PastoralLogsTable, PastoralLog> {
  $$PastoralLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MembersTable _memberIdTable(_$AppDatabase db) =>
      db.members.createAlias(
          $_aliasNameGenerator(db.pastoralLogs.memberId, db.members.id));

  $$MembersTableProcessedTableManager get memberId {
    final $_column = $_itemColumn<int>('member_id')!;

    final manager = $$MembersTableTableManager($_db, $_db.members)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_memberIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$PastoralLogsTableFilterComposer
    extends Composer<_$AppDatabase, $PastoralLogsTable> {
  $$PastoralLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get recordedAt => $composableBuilder(
      column: $table.recordedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$MembersTableFilterComposer get memberId {
    final $$MembersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableFilterComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PastoralLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $PastoralLogsTable> {
  $$PastoralLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get recordedAt => $composableBuilder(
      column: $table.recordedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get content => $composableBuilder(
      column: $table.content, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$MembersTableOrderingComposer get memberId {
    final $$MembersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableOrderingComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PastoralLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PastoralLogsTable> {
  $$PastoralLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get recordedAt => $composableBuilder(
      column: $table.recordedAt, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$MembersTableAnnotationComposer get memberId {
    final $$MembersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.memberId,
        referencedTable: $db.members,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MembersTableAnnotationComposer(
              $db: $db,
              $table: $db.members,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PastoralLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PastoralLogsTable,
    PastoralLog,
    $$PastoralLogsTableFilterComposer,
    $$PastoralLogsTableOrderingComposer,
    $$PastoralLogsTableAnnotationComposer,
    $$PastoralLogsTableCreateCompanionBuilder,
    $$PastoralLogsTableUpdateCompanionBuilder,
    (PastoralLog, $$PastoralLogsTableReferences),
    PastoralLog,
    PrefetchHooks Function({bool memberId})> {
  $$PastoralLogsTableTableManager(_$AppDatabase db, $PastoralLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PastoralLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PastoralLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PastoralLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> memberId = const Value.absent(),
            Value<DateTime> recordedAt = const Value.absent(),
            Value<String> content = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              PastoralLogsCompanion(
            id: id,
            memberId: memberId,
            recordedAt: recordedAt,
            content: content,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int memberId,
            required DateTime recordedAt,
            required String content,
            required DateTime createdAt,
            Value<bool> isDeleted = const Value.absent(),
            required DateTime updatedAt,
          }) =>
              PastoralLogsCompanion.insert(
            id: id,
            memberId: memberId,
            recordedAt: recordedAt,
            content: content,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$PastoralLogsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({memberId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (memberId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.memberId,
                    referencedTable:
                        $$PastoralLogsTableReferences._memberIdTable(db),
                    referencedColumn:
                        $$PastoralLogsTableReferences._memberIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$PastoralLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PastoralLogsTable,
    PastoralLog,
    $$PastoralLogsTableFilterComposer,
    $$PastoralLogsTableOrderingComposer,
    $$PastoralLogsTableAnnotationComposer,
    $$PastoralLogsTableCreateCompanionBuilder,
    $$PastoralLogsTableUpdateCompanionBuilder,
    (PastoralLog, $$PastoralLogsTableReferences),
    PastoralLog,
    PrefetchHooks Function({bool memberId})>;
typedef $$CustomCategoriesTableCreateCompanionBuilder
    = CustomCategoriesCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> color,
  Value<int> displayOrder,
  Value<bool> isActive,
  required DateTime createdAt,
  Value<bool> isDeleted,
  required DateTime updatedAt,
});
typedef $$CustomCategoriesTableUpdateCompanionBuilder
    = CustomCategoriesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> color,
  Value<int> displayOrder,
  Value<bool> isActive,
  Value<DateTime> createdAt,
  Value<bool> isDeleted,
  Value<DateTime> updatedAt,
});

class $$CustomCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CustomCategoriesTable> {
  $$CustomCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get displayOrder => $composableBuilder(
      column: $table.displayOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$CustomCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomCategoriesTable> {
  $$CustomCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get displayOrder => $composableBuilder(
      column: $table.displayOrder,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$CustomCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomCategoriesTable> {
  $$CustomCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
      column: $table.displayOrder, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CustomCategoriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CustomCategoriesTable,
    CustomCategory,
    $$CustomCategoriesTableFilterComposer,
    $$CustomCategoriesTableOrderingComposer,
    $$CustomCategoriesTableAnnotationComposer,
    $$CustomCategoriesTableCreateCompanionBuilder,
    $$CustomCategoriesTableUpdateCompanionBuilder,
    (
      CustomCategory,
      BaseReferences<_$AppDatabase, $CustomCategoriesTable, CustomCategory>
    ),
    CustomCategory,
    PrefetchHooks Function()> {
  $$CustomCategoriesTableTableManager(
      _$AppDatabase db, $CustomCategoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> color = const Value.absent(),
            Value<int> displayOrder = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              CustomCategoriesCompanion(
            id: id,
            name: name,
            color: color,
            displayOrder: displayOrder,
            isActive: isActive,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String?> color = const Value.absent(),
            Value<int> displayOrder = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            required DateTime createdAt,
            Value<bool> isDeleted = const Value.absent(),
            required DateTime updatedAt,
          }) =>
              CustomCategoriesCompanion.insert(
            id: id,
            name: name,
            color: color,
            displayOrder: displayOrder,
            isActive: isActive,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CustomCategoriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CustomCategoriesTable,
    CustomCategory,
    $$CustomCategoriesTableFilterComposer,
    $$CustomCategoriesTableOrderingComposer,
    $$CustomCategoriesTableAnnotationComposer,
    $$CustomCategoriesTableCreateCompanionBuilder,
    $$CustomCategoriesTableUpdateCompanionBuilder,
    (
      CustomCategory,
      BaseReferences<_$AppDatabase, $CustomCategoriesTable, CustomCategory>
    ),
    CustomCategory,
    PrefetchHooks Function()>;
typedef $$CustomMinistryGroupsTableCreateCompanionBuilder
    = CustomMinistryGroupsCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> color,
  Value<int> displayOrder,
  Value<bool> isActive,
  required DateTime createdAt,
  Value<bool> isDeleted,
  required DateTime updatedAt,
});
typedef $$CustomMinistryGroupsTableUpdateCompanionBuilder
    = CustomMinistryGroupsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> color,
  Value<int> displayOrder,
  Value<bool> isActive,
  Value<DateTime> createdAt,
  Value<bool> isDeleted,
  Value<DateTime> updatedAt,
});

class $$CustomMinistryGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $CustomMinistryGroupsTable> {
  $$CustomMinistryGroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get displayOrder => $composableBuilder(
      column: $table.displayOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$CustomMinistryGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomMinistryGroupsTable> {
  $$CustomMinistryGroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get color => $composableBuilder(
      column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get displayOrder => $composableBuilder(
      column: $table.displayOrder,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$CustomMinistryGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomMinistryGroupsTable> {
  $$CustomMinistryGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get displayOrder => $composableBuilder(
      column: $table.displayOrder, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CustomMinistryGroupsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CustomMinistryGroupsTable,
    CustomMinistryGroup,
    $$CustomMinistryGroupsTableFilterComposer,
    $$CustomMinistryGroupsTableOrderingComposer,
    $$CustomMinistryGroupsTableAnnotationComposer,
    $$CustomMinistryGroupsTableCreateCompanionBuilder,
    $$CustomMinistryGroupsTableUpdateCompanionBuilder,
    (
      CustomMinistryGroup,
      BaseReferences<_$AppDatabase, $CustomMinistryGroupsTable,
          CustomMinistryGroup>
    ),
    CustomMinistryGroup,
    PrefetchHooks Function()> {
  $$CustomMinistryGroupsTableTableManager(
      _$AppDatabase db, $CustomMinistryGroupsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomMinistryGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomMinistryGroupsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomMinistryGroupsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> color = const Value.absent(),
            Value<int> displayOrder = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              CustomMinistryGroupsCompanion(
            id: id,
            name: name,
            color: color,
            displayOrder: displayOrder,
            isActive: isActive,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String?> color = const Value.absent(),
            Value<int> displayOrder = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
            required DateTime createdAt,
            Value<bool> isDeleted = const Value.absent(),
            required DateTime updatedAt,
          }) =>
              CustomMinistryGroupsCompanion.insert(
            id: id,
            name: name,
            color: color,
            displayOrder: displayOrder,
            isActive: isActive,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CustomMinistryGroupsTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $CustomMinistryGroupsTable,
        CustomMinistryGroup,
        $$CustomMinistryGroupsTableFilterComposer,
        $$CustomMinistryGroupsTableOrderingComposer,
        $$CustomMinistryGroupsTableAnnotationComposer,
        $$CustomMinistryGroupsTableCreateCompanionBuilder,
        $$CustomMinistryGroupsTableUpdateCompanionBuilder,
        (
          CustomMinistryGroup,
          BaseReferences<_$AppDatabase, $CustomMinistryGroupsTable,
              CustomMinistryGroup>
        ),
        CustomMinistryGroup,
        PrefetchHooks Function()>;
typedef $$AttendanceGuestsTableCreateCompanionBuilder
    = AttendanceGuestsCompanion Function({
  Value<int> id,
  required int attendanceId,
  required String guestName,
  Value<int> adultMaleCount,
  Value<int> adultFemaleCount,
  Value<int> childMaleCount,
  Value<int> childFemaleCount,
  required DateTime createdAt,
  Value<bool> isDeleted,
  required DateTime updatedAt,
});
typedef $$AttendanceGuestsTableUpdateCompanionBuilder
    = AttendanceGuestsCompanion Function({
  Value<int> id,
  Value<int> attendanceId,
  Value<String> guestName,
  Value<int> adultMaleCount,
  Value<int> adultFemaleCount,
  Value<int> childMaleCount,
  Value<int> childFemaleCount,
  Value<DateTime> createdAt,
  Value<bool> isDeleted,
  Value<DateTime> updatedAt,
});

final class $$AttendanceGuestsTableReferences extends BaseReferences<
    _$AppDatabase, $AttendanceGuestsTable, AttendanceGuest> {
  $$AttendanceGuestsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $AttendanceRecordsTable _attendanceIdTable(_$AppDatabase db) =>
      db.attendanceRecords.createAlias($_aliasNameGenerator(
          db.attendanceGuests.attendanceId, db.attendanceRecords.id));

  $$AttendanceRecordsTableProcessedTableManager get attendanceId {
    final $_column = $_itemColumn<int>('attendance_id')!;

    final manager =
        $$AttendanceRecordsTableTableManager($_db, $_db.attendanceRecords)
            .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_attendanceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$AttendanceGuestsTableFilterComposer
    extends Composer<_$AppDatabase, $AttendanceGuestsTable> {
  $$AttendanceGuestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get guestName => $composableBuilder(
      column: $table.guestName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get adultMaleCount => $composableBuilder(
      column: $table.adultMaleCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get adultFemaleCount => $composableBuilder(
      column: $table.adultFemaleCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get childMaleCount => $composableBuilder(
      column: $table.childMaleCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get childFemaleCount => $composableBuilder(
      column: $table.childFemaleCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$AttendanceRecordsTableFilterComposer get attendanceId {
    final $$AttendanceRecordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.attendanceId,
        referencedTable: $db.attendanceRecords,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AttendanceRecordsTableFilterComposer(
              $db: $db,
              $table: $db.attendanceRecords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AttendanceGuestsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttendanceGuestsTable> {
  $$AttendanceGuestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get guestName => $composableBuilder(
      column: $table.guestName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get adultMaleCount => $composableBuilder(
      column: $table.adultMaleCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get adultFemaleCount => $composableBuilder(
      column: $table.adultFemaleCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get childMaleCount => $composableBuilder(
      column: $table.childMaleCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get childFemaleCount => $composableBuilder(
      column: $table.childFemaleCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$AttendanceRecordsTableOrderingComposer get attendanceId {
    final $$AttendanceRecordsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.attendanceId,
        referencedTable: $db.attendanceRecords,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AttendanceRecordsTableOrderingComposer(
              $db: $db,
              $table: $db.attendanceRecords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AttendanceGuestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttendanceGuestsTable> {
  $$AttendanceGuestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get guestName =>
      $composableBuilder(column: $table.guestName, builder: (column) => column);

  GeneratedColumn<int> get adultMaleCount => $composableBuilder(
      column: $table.adultMaleCount, builder: (column) => column);

  GeneratedColumn<int> get adultFemaleCount => $composableBuilder(
      column: $table.adultFemaleCount, builder: (column) => column);

  GeneratedColumn<int> get childMaleCount => $composableBuilder(
      column: $table.childMaleCount, builder: (column) => column);

  GeneratedColumn<int> get childFemaleCount => $composableBuilder(
      column: $table.childFemaleCount, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$AttendanceRecordsTableAnnotationComposer get attendanceId {
    final $$AttendanceRecordsTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.attendanceId,
            referencedTable: $db.attendanceRecords,
            getReferencedColumn: (t) => t.id,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$AttendanceRecordsTableAnnotationComposer(
                  $db: $db,
                  $table: $db.attendanceRecords,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return composer;
  }
}

class $$AttendanceGuestsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AttendanceGuestsTable,
    AttendanceGuest,
    $$AttendanceGuestsTableFilterComposer,
    $$AttendanceGuestsTableOrderingComposer,
    $$AttendanceGuestsTableAnnotationComposer,
    $$AttendanceGuestsTableCreateCompanionBuilder,
    $$AttendanceGuestsTableUpdateCompanionBuilder,
    (AttendanceGuest, $$AttendanceGuestsTableReferences),
    AttendanceGuest,
    PrefetchHooks Function({bool attendanceId})> {
  $$AttendanceGuestsTableTableManager(
      _$AppDatabase db, $AttendanceGuestsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttendanceGuestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttendanceGuestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttendanceGuestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> attendanceId = const Value.absent(),
            Value<String> guestName = const Value.absent(),
            Value<int> adultMaleCount = const Value.absent(),
            Value<int> adultFemaleCount = const Value.absent(),
            Value<int> childMaleCount = const Value.absent(),
            Value<int> childFemaleCount = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              AttendanceGuestsCompanion(
            id: id,
            attendanceId: attendanceId,
            guestName: guestName,
            adultMaleCount: adultMaleCount,
            adultFemaleCount: adultFemaleCount,
            childMaleCount: childMaleCount,
            childFemaleCount: childFemaleCount,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int attendanceId,
            required String guestName,
            Value<int> adultMaleCount = const Value.absent(),
            Value<int> adultFemaleCount = const Value.absent(),
            Value<int> childMaleCount = const Value.absent(),
            Value<int> childFemaleCount = const Value.absent(),
            required DateTime createdAt,
            Value<bool> isDeleted = const Value.absent(),
            required DateTime updatedAt,
          }) =>
              AttendanceGuestsCompanion.insert(
            id: id,
            attendanceId: attendanceId,
            guestName: guestName,
            adultMaleCount: adultMaleCount,
            adultFemaleCount: adultFemaleCount,
            childMaleCount: childMaleCount,
            childFemaleCount: childFemaleCount,
            createdAt: createdAt,
            isDeleted: isDeleted,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$AttendanceGuestsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({attendanceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (attendanceId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.attendanceId,
                    referencedTable: $$AttendanceGuestsTableReferences
                        ._attendanceIdTable(db),
                    referencedColumn: $$AttendanceGuestsTableReferences
                        ._attendanceIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$AttendanceGuestsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AttendanceGuestsTable,
    AttendanceGuest,
    $$AttendanceGuestsTableFilterComposer,
    $$AttendanceGuestsTableOrderingComposer,
    $$AttendanceGuestsTableAnnotationComposer,
    $$AttendanceGuestsTableCreateCompanionBuilder,
    $$AttendanceGuestsTableUpdateCompanionBuilder,
    (AttendanceGuest, $$AttendanceGuestsTableReferences),
    AttendanceGuest,
    PrefetchHooks Function({bool attendanceId})>;
typedef $$SystemSettingsTableCreateCompanionBuilder = SystemSettingsCompanion
    Function({
  Value<int> id,
  Value<String> churchName,
  Value<bool> isSetupCompleted,
  Value<String> inPersonLabel,
  Value<String> youtubeLabel,
  Value<String> meetLabel,
  Value<bool> isYoutubeEnabled,
  Value<bool> isMeetEnabled,
  Value<bool> isDeleted,
  required DateTime createdAt,
  required DateTime updatedAt,
});
typedef $$SystemSettingsTableUpdateCompanionBuilder = SystemSettingsCompanion
    Function({
  Value<int> id,
  Value<String> churchName,
  Value<bool> isSetupCompleted,
  Value<String> inPersonLabel,
  Value<String> youtubeLabel,
  Value<String> meetLabel,
  Value<bool> isYoutubeEnabled,
  Value<bool> isMeetEnabled,
  Value<bool> isDeleted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$SystemSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SystemSettingsTable> {
  $$SystemSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get churchName => $composableBuilder(
      column: $table.churchName, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSetupCompleted => $composableBuilder(
      column: $table.isSetupCompleted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get inPersonLabel => $composableBuilder(
      column: $table.inPersonLabel, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get youtubeLabel => $composableBuilder(
      column: $table.youtubeLabel, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get meetLabel => $composableBuilder(
      column: $table.meetLabel, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isYoutubeEnabled => $composableBuilder(
      column: $table.isYoutubeEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isMeetEnabled => $composableBuilder(
      column: $table.isMeetEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$SystemSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SystemSettingsTable> {
  $$SystemSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get churchName => $composableBuilder(
      column: $table.churchName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSetupCompleted => $composableBuilder(
      column: $table.isSetupCompleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get inPersonLabel => $composableBuilder(
      column: $table.inPersonLabel,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get youtubeLabel => $composableBuilder(
      column: $table.youtubeLabel,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get meetLabel => $composableBuilder(
      column: $table.meetLabel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isYoutubeEnabled => $composableBuilder(
      column: $table.isYoutubeEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isMeetEnabled => $composableBuilder(
      column: $table.isMeetEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$SystemSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SystemSettingsTable> {
  $$SystemSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get churchName => $composableBuilder(
      column: $table.churchName, builder: (column) => column);

  GeneratedColumn<bool> get isSetupCompleted => $composableBuilder(
      column: $table.isSetupCompleted, builder: (column) => column);

  GeneratedColumn<String> get inPersonLabel => $composableBuilder(
      column: $table.inPersonLabel, builder: (column) => column);

  GeneratedColumn<String> get youtubeLabel => $composableBuilder(
      column: $table.youtubeLabel, builder: (column) => column);

  GeneratedColumn<String> get meetLabel =>
      $composableBuilder(column: $table.meetLabel, builder: (column) => column);

  GeneratedColumn<bool> get isYoutubeEnabled => $composableBuilder(
      column: $table.isYoutubeEnabled, builder: (column) => column);

  GeneratedColumn<bool> get isMeetEnabled => $composableBuilder(
      column: $table.isMeetEnabled, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SystemSettingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SystemSettingsTable,
    SystemSetting,
    $$SystemSettingsTableFilterComposer,
    $$SystemSettingsTableOrderingComposer,
    $$SystemSettingsTableAnnotationComposer,
    $$SystemSettingsTableCreateCompanionBuilder,
    $$SystemSettingsTableUpdateCompanionBuilder,
    (
      SystemSetting,
      BaseReferences<_$AppDatabase, $SystemSettingsTable, SystemSetting>
    ),
    SystemSetting,
    PrefetchHooks Function()> {
  $$SystemSettingsTableTableManager(
      _$AppDatabase db, $SystemSettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SystemSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SystemSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SystemSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> churchName = const Value.absent(),
            Value<bool> isSetupCompleted = const Value.absent(),
            Value<String> inPersonLabel = const Value.absent(),
            Value<String> youtubeLabel = const Value.absent(),
            Value<String> meetLabel = const Value.absent(),
            Value<bool> isYoutubeEnabled = const Value.absent(),
            Value<bool> isMeetEnabled = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              SystemSettingsCompanion(
            id: id,
            churchName: churchName,
            isSetupCompleted: isSetupCompleted,
            inPersonLabel: inPersonLabel,
            youtubeLabel: youtubeLabel,
            meetLabel: meetLabel,
            isYoutubeEnabled: isYoutubeEnabled,
            isMeetEnabled: isMeetEnabled,
            isDeleted: isDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> churchName = const Value.absent(),
            Value<bool> isSetupCompleted = const Value.absent(),
            Value<String> inPersonLabel = const Value.absent(),
            Value<String> youtubeLabel = const Value.absent(),
            Value<String> meetLabel = const Value.absent(),
            Value<bool> isYoutubeEnabled = const Value.absent(),
            Value<bool> isMeetEnabled = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
          }) =>
              SystemSettingsCompanion.insert(
            id: id,
            churchName: churchName,
            isSetupCompleted: isSetupCompleted,
            inPersonLabel: inPersonLabel,
            youtubeLabel: youtubeLabel,
            meetLabel: meetLabel,
            isYoutubeEnabled: isYoutubeEnabled,
            isMeetEnabled: isMeetEnabled,
            isDeleted: isDeleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SystemSettingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SystemSettingsTable,
    SystemSetting,
    $$SystemSettingsTableFilterComposer,
    $$SystemSettingsTableOrderingComposer,
    $$SystemSettingsTableAnnotationComposer,
    $$SystemSettingsTableCreateCompanionBuilder,
    $$SystemSettingsTableUpdateCompanionBuilder,
    (
      SystemSetting,
      BaseReferences<_$AppDatabase, $SystemSettingsTable, SystemSetting>
    ),
    SystemSetting,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MembersTableTableManager get members =>
      $$MembersTableTableManager(_db, _db.members);
  $$MeetingTypesTableTableManager get meetingTypes =>
      $$MeetingTypesTableTableManager(_db, _db.meetingTypes);
  $$AttendanceRecordsTableTableManager get attendanceRecords =>
      $$AttendanceRecordsTableTableManager(_db, _db.attendanceRecords);
  $$AttendanceMembersTableTableManager get attendanceMembers =>
      $$AttendanceMembersTableTableManager(_db, _db.attendanceMembers);
  $$MeetingRegularsTableTableManager get meetingRegulars =>
      $$MeetingRegularsTableTableManager(_db, _db.meetingRegulars);
  $$MemberMilestonesTableTableManager get memberMilestones =>
      $$MemberMilestonesTableTableManager(_db, _db.memberMilestones);
  $$MinistryRolesTableTableManager get ministryRoles =>
      $$MinistryRolesTableTableManager(_db, _db.ministryRoles);
  $$FamilyRelationshipsTableTableManager get familyRelationships =>
      $$FamilyRelationshipsTableTableManager(_db, _db.familyRelationships);
  $$PastoralLogsTableTableManager get pastoralLogs =>
      $$PastoralLogsTableTableManager(_db, _db.pastoralLogs);
  $$CustomCategoriesTableTableManager get customCategories =>
      $$CustomCategoriesTableTableManager(_db, _db.customCategories);
  $$CustomMinistryGroupsTableTableManager get customMinistryGroups =>
      $$CustomMinistryGroupsTableTableManager(_db, _db.customMinistryGroups);
  $$AttendanceGuestsTableTableManager get attendanceGuests =>
      $$AttendanceGuestsTableTableManager(_db, _db.attendanceGuests);
  $$SystemSettingsTableTableManager get systemSettings =>
      $$SystemSettingsTableTableManager(_db, _db.systemSettings);
}
