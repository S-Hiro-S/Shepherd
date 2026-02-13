import 'package:drift/drift.dart' as drift;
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
  Future<void> updateFamilyRelationship(int id, String relationship);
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
  Future<int> insertFamily(FamilyRelationshipsCompanion family) async {
    final id = await _db.insertFamily(family);
    
    // 同期処理
    final fromId = family.fromMemberId.value;
    final toId = family.toMemberId.value;
    final rel = family.relationship.value;
    
    if (rel == '子') {
      await _syncChildWithSpouses(fromId, toId);
    } else if (rel == '配偶者') {
      await _syncAllChildrenBetweenSpouses(fromId, toId);
    }
    
    return id;
  }

  Future<void> _syncChildWithSpouses(int parentId, int childId) async {
    final now = DateTime.now();
    // 親の配偶者を探す
    final spouses = await (_db.select(_db.familyRelationships)
      ..where((t) => (t.fromMemberId.equals(parentId) | t.toMemberId.equals(parentId)) & 
                     t.relationship.equals('配偶者') & 
                     t.isDeleted.equals(false))).get();
    
    for (final s in spouses) {
      final spouseId = s.fromMemberId == parentId ? s.toMemberId : s.fromMemberId;
      // すでに登録済みかチェック
      final existing = await (_db.select(_db.familyRelationships)
        ..where((t) => (t.fromMemberId.equals(spouseId) | t.toMemberId.equals(spouseId)) & 
                       (t.fromMemberId.equals(childId) | t.toMemberId.equals(childId)) & 
                       t.relationship.equals('子') & 
                       t.isDeleted.equals(false))).get();
      
      if (existing.isEmpty) {
        await _db.insertFamily(FamilyRelationshipsCompanion.insert(
          fromMemberId: spouseId,
          toMemberId: childId,
          relationship: '子',
          createdAt: now,
          updatedAt: now,
        ));
      }
    }
  }

  Future<void> _syncAllChildrenBetweenSpouses(int spouseA, int spouseB) async {
    final now = DateTime.now();
    // Aの子供たちを取得
    final childrenA = await (_db.select(_db.familyRelationships)
      ..where((t) => (t.fromMemberId.equals(spouseA) | t.toMemberId.equals(spouseA)) & 
                     t.relationship.equals('子') & 
                     t.isDeleted.equals(false))).get();
    
    for (final cRel in childrenA) {
      final childId = cRel.fromMemberId == spouseA ? cRel.toMemberId : cRel.fromMemberId;
      // Bにも登録されているかチェック
      final existing = await (_db.select(_db.familyRelationships)
        ..where((t) => (t.fromMemberId.equals(spouseB) | t.toMemberId.equals(spouseB)) & 
                       (t.fromMemberId.equals(childId) | t.toMemberId.equals(childId)) & 
                       t.relationship.equals('子') & 
                       t.isDeleted.equals(false))).get();
      if (existing.isEmpty) {
        await _db.insertFamily(FamilyRelationshipsCompanion.insert(
          fromMemberId: spouseB,
          toMemberId: childId,
          relationship: '子',
          createdAt: now,
          updatedAt: now,
        ));
      }
    }

    // Bの子供たちをAに同期（双方向）
    final childrenB = await (_db.select(_db.familyRelationships)
      ..where((t) => (t.fromMemberId.equals(spouseB) | t.toMemberId.equals(spouseB)) & 
                     t.relationship.equals('子') & 
                     t.isDeleted.equals(false))).get();
    
    for (final cRel in childrenB) {
      final childId = cRel.fromMemberId == spouseB ? cRel.toMemberId : cRel.fromMemberId;
      final existing = await (_db.select(_db.familyRelationships)
        ..where((t) => (t.fromMemberId.equals(spouseA) | t.toMemberId.equals(spouseA)) & 
                       (t.fromMemberId.equals(childId) | t.toMemberId.equals(childId)) & 
                       t.relationship.equals('子') & 
                       t.isDeleted.equals(false))).get();
      if (existing.isEmpty) {
        await _db.insertFamily(FamilyRelationshipsCompanion.insert(
          fromMemberId: spouseA,
          toMemberId: childId,
          relationship: '子',
          createdAt: now,
          updatedAt: now,
        ));
      }
    }
  }

  @override
  Future<void> updateFamilyRelationship(int id, String relationship) async {
    // 現在のレコードを取得して、同期が必要か判断する
    final current = await (_db.select(_db.familyRelationships)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (current == null) return;

    await (_db.update(_db.familyRelationships)..where((t) => t.id.equals(id))).write(
      FamilyRelationshipsCompanion(relationship: drift.Value(relationship), updatedAt: drift.Value(DateTime.now()))
    );

    // 同期処理
    if (relationship == '子') {
      await _syncChildWithSpouses(current.fromMemberId, current.toMemberId);
    } else if (relationship == '配偶者') {
      await _syncAllChildrenBetweenSpouses(current.fromMemberId, current.toMemberId);
    }
  }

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
