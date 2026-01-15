import '../database/app_database.dart';

abstract class MemberDetailRepository {
  // Milestones
  Stream<List<MemberMilestone>> watchMilestonesForMember(int memberId);
  Future<int> insertMilestone(MemberMilestonesCompanion milestone);
  Future<void> deleteMilestone(int id);

  // Ministry Roles
  Stream<List<MinistryRole>> watchRolesForMember(int memberId);
  Future<int> insertRole(MinistryRolesCompanion role);
  Future<void> deleteRole(int id);

  // Family Relationships
  Stream<List<FamilyRelationship>> watchFamilyForMember(int memberId);
  Future<int> insertFamily(FamilyRelationshipsCompanion family);
  Future<void> deleteFamily(int id);

  // Pastoral Logs
  Stream<List<PastoralLog>> watchLogsForMember(int memberId);
  Future<int> insertLog(PastoralLogsCompanion log);
  Future<void> deleteLog(int id);
}

class LocalMemberDetailRepository implements MemberDetailRepository {
  final AppDatabase _db;
  LocalMemberDetailRepository(this._db);

  @override
  Stream<List<MemberMilestone>> watchMilestonesForMember(int memberId) =>
      _db.watchMilestonesForMember(memberId);

  @override
  Future<int> insertMilestone(MemberMilestonesCompanion milestone) =>
      _db.insertMilestone(milestone);

  @override
  Future<void> deleteMilestone(int id) => _db.deleteMilestone(id);

  @override
  Stream<List<MinistryRole>> watchRolesForMember(int memberId) =>
      _db.watchRolesForMember(memberId);

  @override
  Future<int> insertRole(MinistryRolesCompanion role) => _db.insertRole(role);

  @override
  Future<void> deleteRole(int id) => _db.deleteRole(id);

  @override
  Stream<List<FamilyRelationship>> watchFamilyForMember(int memberId) =>
      _db.watchFamilyForMember(memberId);

  @override
  Future<int> insertFamily(FamilyRelationshipsCompanion family) =>
      _db.insertFamily(family);

  @override
  Future<void> deleteFamily(int id) => _db.deleteFamily(id);

  @override
  Stream<List<PastoralLog>> watchLogsForMember(int memberId) =>
      _db.watchLogsForMember(memberId);

  @override
  Future<int> insertLog(PastoralLogsCompanion log) => _db.insertLog(log);

  @override
  Future<void> deleteLog(int id) => _db.deleteLog(id);
}
