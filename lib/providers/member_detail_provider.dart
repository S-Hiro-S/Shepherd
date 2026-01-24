import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import '../repositories/member_detail_repository.dart';
import '../models/app_mode.dart';
import 'app_mode_provider.dart';
import 'member_provider.dart';

/// リポジトリプロバイダー
final memberDetailRepositoryProvider = Provider<MemberDetailRepository>((ref) {
  final mode = ref.watch(appModeProvider);
  final db = ref.watch(databaseProvider);

  switch (mode) {
    case AppMode.unconfigured:
    case AppMode.standaloneLocal:
    case AppMode.googleDriveSync:
      return LocalMemberDetailRepository(db);
    case AppMode.cloudSync:
      return LocalMemberDetailRepository(db);
  }
});

// --- Milestones ---
final memberMilestonesProvider = StreamProvider.family<List<MemberMilestone>, int>((ref, memberId) {
  final repository = ref.watch(memberDetailRepositoryProvider);
  return repository.watchMilestonesForMember(memberId);
});

// --- Ministry Roles ---
final ministryRolesProvider = StreamProvider.family<List<MinistryRole>, int>((ref, memberId) {
  final repository = ref.watch(memberDetailRepositoryProvider);
  return repository.watchRolesForMember(memberId);
});

// --- Family ---
final familyRelationshipsProvider = StreamProvider.family<List<FamilyRelationship>, int>((ref, memberId) {
  final repository = ref.watch(memberDetailRepositoryProvider);
  return repository.watchFamilyForMember(memberId);
});

// --- Pastoral Logs ---
final pastoralLogsProvider = StreamProvider.family<List<PastoralLog>, int>((ref, memberId) {
  final repository = ref.watch(memberDetailRepositoryProvider);
  return repository.watchLogsForMember(memberId);
});
