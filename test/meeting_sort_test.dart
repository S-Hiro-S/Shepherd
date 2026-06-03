import 'package:flutter_test/flutter_test.dart';
import 'package:shepherd/database/app_database.dart';

void main() {
  test('Meeting sorting logic test', () {
    final now = DateTime.now();
    final types = [
      MeetingType(id: 1, name: '主日礼拝', dayOfWeek: 7, color: '#6366F1', displayOrder: 0, createdAt: now, updatedAt: now, isActive: true, isDeleted: false),
      MeetingType(id: 2, name: '祈祷会', dayOfWeek: 4, color: '#3B82F6', displayOrder: 1, createdAt: now, updatedAt: now, isActive: true, isDeleted: false),
      MeetingType(id: 3, name: '教会学校', dayOfWeek: 7, color: '#10B981', displayOrder: 2, createdAt: now, updatedAt: now, isActive: true, isDeleted: false),
      MeetingType(id: 4, name: '家庭集会', dayOfWeek: null, color: '#F59E0B', displayOrder: 3, createdAt: now, updatedAt: now, isActive: true, isDeleted: false),
    ];

    // 木曜日 (currentDay = 4) を選択した場合
    const currentDay = 4;
    final sortedTypes = List<MeetingType>.from(types);
    sortedTypes.sort((a, b) {
      final aMatch = a.dayOfWeek == currentDay ? 0 : 1;
      final bMatch = b.dayOfWeek == currentDay ? 0 : 1;
      
      if (aMatch != bMatch) {
        return aMatch.compareTo(bMatch);
      }
      return a.displayOrder.compareTo(b.displayOrder);
    });

    // 祈祷会 (id: 2) が最上部にくるはず
    expect(sortedTypes[0].id, 2);
    // それ以外は displayOrder 順であるはず (1 -> 3 -> 4)
    expect(sortedTypes[1].id, 1);
    expect(sortedTypes[2].id, 3);
    expect(sortedTypes[3].id, 4);
  });
}
