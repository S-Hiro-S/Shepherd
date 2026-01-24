import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' show Value;
import '../database/app_database.dart';
import '../repositories/member_repository.dart';
import '../models/member_category.dart';
import '../models/ministry_group.dart';
import '../models/gender.dart';
import '../models/app_mode.dart';
import 'app_mode_provider.dart';

import 'database_provider.dart';

export 'database_provider.dart'; // 他のファイルへの影響を最小限にするためエクスポート

/// リポジトリプロバイダー
/// 現在のモードに応じて最適なリポジトリの実装を返します。
final memberRepositoryProvider = Provider<MemberRepository>((ref) {
  final mode = ref.watch(appModeProvider);
  final db = ref.watch(databaseProvider);
  
  switch (mode) {
    case AppMode.unconfigured:
    case AppMode.standaloneLocal:
    case AppMode.googleDriveSync:
      return LocalMemberRepository(db);
    case AppMode.cloudSync:
      return LocalMemberRepository(db);
  }
});

/// 全アクティブメンバーをストリームで提供
final allMembersProvider = StreamProvider<List<Member>>((ref) {
  final repository = ref.watch(memberRepositoryProvider);
  return repository.watchAllActiveMembers();
});

/// メンバー検索クエリ
final memberSearchQueryProvider = StateProvider<String>((ref) => '');

/// フィルタリングされたメンバーリスト
final filteredMembersProvider = FutureProvider<List<Member>>((ref) async {
  final repository = ref.watch(memberRepositoryProvider);
  final query = ref.watch(memberSearchQueryProvider);
  
  if (query.isEmpty) {
    return repository.getAllActiveMembers();
  }
  
  // searchMembers が Stream を返すようにリポジトリを定義したので
  // ここでは一度だけ取得するために first を使用するか、リポジトリ側を調整する。
  // 今回はリポジトリの searchMembers を Future 版に合わせて修正するか、
  // Stream.first を使う。
  return repository.searchMembers(query).first;
});

/// メンバー操作用Notifier
class MemberNotifier extends StateNotifier<AsyncValue<void>> {
  final MemberRepository _repository;
  
  MemberNotifier(this._repository) : super(const AsyncValue.data(null));
  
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
    bool isInSeparateList = false,
  }) async {
    state = const AsyncValue.loading();
    try {
      final now = DateTime.now();
      final id = await _repository.addMember(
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
          isInSeparateList: Value(isInSeparateList),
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
      await _repository.updateMember(member);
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
      await _repository.deactivateMember(id);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  /// メンバーの写真URLのみを更新
  Future<void> updateMemberPhotoUrl(int memberId, String photoUrl) async {
    try {
      await _repository.updateMemberPhotoUrl(memberId, photoUrl);
    } catch (e) {
      rethrow;
    }
  }
}

/// メンバー操作プロバイダー
final memberNotifierProvider =
    StateNotifierProvider<MemberNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(memberRepositoryProvider);
  return MemberNotifier(repository);
});
