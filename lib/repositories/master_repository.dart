import '../database/app_database.dart';

abstract class MasterRepository {
  // Meeting Types
  Stream<List<MeetingType>> watchActiveMeetingTypes();
  Stream<List<MeetingType>> watchInactiveMeetingTypes();
  Future<List<MeetingType>> getAllActiveMeetingTypes();
  Future<MeetingType?> findInactiveMeetingTypeByName(String name);
  Future<int> insertMeetingType(MeetingTypesCompanion meetingType);
  Future<bool> updateMeetingType(MeetingType meetingType);
  Future<void> updateMeetingTypeOrders(List<MeetingType> types);
  Future<bool> deactivateMeetingType(int id);
  Future<bool> reactivateMeetingType(int id);
  Future<void> deleteMeetingTypePermanently(int id);

  // Categories
  Stream<List<CustomCategory>> watchActiveCategories();
  Stream<List<CustomCategory>> watchInactiveCategories();
  Future<List<CustomCategory>> getActiveCategories();
  Future<CustomCategory?> findInactiveCategoryByName(String name);
  Future<int> insertCategory(CustomCategoriesCompanion category);
  Future<bool> updateCategory(CustomCategory category);
  Future<bool> deactivateCategory(int id);
  Future<bool> reactivateCategory(int id);

  // Ministry Groups
  Stream<List<CustomMinistryGroup>> watchActiveMinistryGroups();
  Stream<List<CustomMinistryGroup>> watchInactiveMinistryGroups();
  Future<List<CustomMinistryGroup>> getActiveMinistryGroups();
  Future<CustomMinistryGroup?> findInactiveMinistryGroupByName(String name);
  Future<int> insertMinistryGroup(CustomMinistryGroupsCompanion group);
  Future<bool> updateMinistryGroup(CustomMinistryGroup group);
  Future<bool> deactivateMinistryGroup(int id);
  Future<bool> reactivateMinistryGroup(int id);
}

class LocalMasterRepository implements MasterRepository {
  final AppDatabase _db;
  LocalMasterRepository(this._db);

  @override
  Stream<List<MeetingType>> watchActiveMeetingTypes() => _db.watchAllActiveMeetingTypes();

  @override
  Stream<List<MeetingType>> watchInactiveMeetingTypes() => _db.watchInactiveMeetingTypes();

  @override
  Future<List<MeetingType>> getAllActiveMeetingTypes() => _db.getAllActiveMeetingTypes();

  @override
  Future<MeetingType?> findInactiveMeetingTypeByName(String name) => _db.findInactiveMeetingTypeByName(name);

  @override
  Future<int> insertMeetingType(MeetingTypesCompanion meetingType) => _db.insertMeetingType(meetingType);

  @override
  Future<bool> updateMeetingType(MeetingType meetingType) => _db.updateMeetingType(meetingType);

  @override
  Future<void> updateMeetingTypeOrders(List<MeetingType> types) => _db.updateMeetingTypeOrders(types);

  @override
  Future<bool> deactivateMeetingType(int id) => _db.deactivateMeetingType(id);

  @override
  Future<bool> reactivateMeetingType(int id) => _db.reactivateMeetingType(id);

  @override
  Future<void> deleteMeetingTypePermanently(int id) => _db.deleteMeetingTypePermanently(id);

  @override
  Stream<List<CustomCategory>> watchActiveCategories() => _db.watchActiveCategories();

  @override
  Stream<List<CustomCategory>> watchInactiveCategories() => _db.watchInactiveCategories();

  @override
  Future<List<CustomCategory>> getActiveCategories() => _db.getActiveCategories();

  @override
  Future<CustomCategory?> findInactiveCategoryByName(String name) => _db.findInactiveCategoryByName(name);

  @override
  Future<int> insertCategory(CustomCategoriesCompanion category) => _db.insertCategory(category);

  @override
  Future<bool> updateCategory(CustomCategory category) => _db.updateCategory(category);

  @override
  Future<bool> deactivateCategory(int id) => _db.deactivateCategory(id);

  @override
  Future<bool> reactivateCategory(int id) => _db.reactivateCategory(id);

  @override
  Stream<List<CustomMinistryGroup>> watchActiveMinistryGroups() => _db.watchActiveMinistryGroups();

  @override
  Stream<List<CustomMinistryGroup>> watchInactiveMinistryGroups() => _db.watchInactiveMinistryGroups();

  @override
  Future<List<CustomMinistryGroup>> getActiveMinistryGroups() => _db.getActiveMinistryGroups();

  @override
  Future<CustomMinistryGroup?> findInactiveMinistryGroupByName(String name) => _db.findInactiveMinistryGroupByName(name);

  @override
  Future<int> insertMinistryGroup(CustomMinistryGroupsCompanion group) => _db.insertMinistryGroup(group);

  @override
  Future<bool> updateMinistryGroup(CustomMinistryGroup group) => _db.updateMinistryGroup(group);

  @override
  Future<bool> deactivateMinistryGroup(int id) => _db.deactivateMinistryGroup(id);

  @override
  Future<bool> reactivateMinistryGroup(int id) => _db.reactivateMinistryGroup(id);
}
