import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;
import '../database/app_database.dart';
import '../models/member_category.dart';
import '../models/ministry_group.dart';
import '../models/gender.dart';

/// データベースプロバイダー
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// 全アクティブメンバーをストリームで提供
final allMembersProvider = StreamProvider<List<Member>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchAllActiveMembers();
});

/// メンバー検索クエリ
final memberSearchQueryProvider = StateProvider<String>((ref) => '');

/// フィルタリングされたメンバーリスト
final filteredMembersProvider = FutureProvider<List<Member>>((ref) async {
  final db = ref.watch(databaseProvider);
  final query = ref.watch(memberSearchQueryProvider);
  
  if (query.isEmpty) {
    return db.getAllActiveMembers();
  }
  return db.searchMembers(query);
});

/// メンバー操作用Notifier
class MemberNotifier extends StateNotifier<AsyncValue<void>> {
  final AppDatabase _db;
  
  MemberNotifier(this._db) : super(const AsyncValue.data(null));
  
  /// メンバーを追加
  Future<int> addMember({
    required String name,
    String? furigana,
    String? phoneNumber,
    String? email,
    String? address,
    String? photoUrl,
    DateTime? birthDate,
    bool isBirthYearUnknown = false,
    DateTime? baptismDate,
    bool isBaptismYearUnknown = false,
    MemberCategory? category,
    MinistryGroup? ministryGroup,
    String? favoriteHymn,
    DateTime? deathDate,
    String? notes,
    Gender? gender,
    DateTime? joinedAt,
  }) async {
    state = const AsyncValue.loading();
    try {
      final now = DateTime.now();
      final id = await _db.insertMember(
        MembersCompanion.insert(
          name: name,
          furigana: Value(furigana),
          phoneNumber: Value(phoneNumber),
          email: Value(email),
          address: Value(address),
          photoUrl: Value(photoUrl),
          joinDate: now,
          birthDate: Value(birthDate),
          isBirthYearUnknown: Value(isBirthYearUnknown),
          baptismDate: Value(baptismDate),
          isBaptismYearUnknown: Value(isBaptismYearUnknown),
          category: Value(category),
          ministryGroup: Value(ministryGroup),
          favoriteHymn: Value(favoriteHymn),
          deathDate: Value(deathDate),
          notes: Value(notes),
          gender: Value(gender),
          joinedAt: Value(joinedAt),
          createdAt: now,
          updatedAt: now,
        ),
      );
      state = const AsyncValue.data(null);
      return id;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
  
  /// メンバーを更新
  Future<void> updateMember(Member member) async {
    state = const AsyncValue.loading();
    try {
      await _db.updateMember(member);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
  
  /// メンバーを論理削除
  Future<void> deactivateMember(int id) async {
    state = const AsyncValue.loading();
    try {
      await _db.deactivateMember(id);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

/// メンバー操作プロバイダー
final memberNotifierProvider =
    StateNotifierProvider<MemberNotifier, AsyncValue<void>>((ref) {
  final db = ref.watch(databaseProvider);
  return MemberNotifier(db);
});
