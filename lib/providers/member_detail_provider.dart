import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import 'member_provider.dart';

// --- Milestones ---
final memberMilestonesProvider = StreamProvider.family<List<MemberMilestone>, int>((ref, memberId) {
  final db = ref.watch(databaseProvider);
  return db.watchMemberMilestones(memberId);
});

// --- Ministry Roles ---
final ministryRolesProvider = StreamProvider.family<List<MinistryRole>, int>((ref, memberId) {
  final db = ref.watch(databaseProvider);
  return db.watchMinistryRoles(memberId);
});

// --- Family ---
final familyRelationshipsProvider = StreamProvider.family<List<FamilyRelationship>, int>((ref, memberId) {
  final db = ref.watch(databaseProvider);
  return db.watchFamilyRelationships(memberId);
});

// --- Pastoral Logs ---
final pastoralLogsProvider = StreamProvider.family<List<PastoralLog>, int>((ref, memberId) {
  final db = ref.watch(databaseProvider);
  return db.watchPastoralLogs(memberId);
});
