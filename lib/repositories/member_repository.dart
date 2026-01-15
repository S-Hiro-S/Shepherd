import '../database/app_database.dart';

abstract class MemberRepository {
  Stream<List<Member>> watchAllActiveMembers();
  Future<List<Member>> getAllActiveMembers();
  Stream<List<Member>> searchMembers(String query);
  Future<int> addMember(MembersCompanion member);
  Future<bool> updateMember(Member member);
  Future<void> deactivateMember(int id);
  Future<Member?> getMemberById(int id);
  Future<int> getTotalMemberCount();
  Future<void> updateMemberPhotoUrl(int memberId, String photoUrl);
}

class LocalMemberRepository implements MemberRepository {
  final AppDatabase _db;
  LocalMemberRepository(this._db);

  @override
  Stream<List<Member>> watchAllActiveMembers() => _db.watchAllActiveMembers();

  @override
  Future<List<Member>> getAllActiveMembers() => _db.getAllActiveMembers();

  @override
  Stream<List<Member>> searchMembers(String query) => _db.searchMembers(query).asStream();

  @override
  Future<int> addMember(MembersCompanion member) => _db.insertMember(member);

  @override
  Future<bool> updateMember(Member member) => _db.updateMember(member);

  @override
  Future<void> deactivateMember(int id) => _db.deactivateMember(id);

  @override
  Future<Member?> getMemberById(int id) => _db.getMemberById(id);

  @override
  Future<int> getTotalMemberCount() => _db.getTotalMemberCount();

  @override
  Future<void> updateMemberPhotoUrl(int memberId, String photoUrl) =>
      _db.updateMemberPhotoUrl(memberId, photoUrl);
}
