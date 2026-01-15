import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../../../providers/meeting_type_provider.dart';
import '../../../../theme/app_colors.dart';
import 'package:drift/drift.dart' hide Column;

class MeetingTypeSettings extends ConsumerWidget {
  const MeetingTypeSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meetingTypesAsync = ref.watch(activeMeetingTypesProvider);
    final inactiveTypesAsync = ref.watch(inactiveMeetingTypesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Active Meeting Types
        meetingTypesAsync.when(
          data: (types) => Column(
            children: [
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: types.length,
                onReorder: (oldIndex, newIndex) async {
                  if (newIndex > oldIndex) {
                    newIndex -= 1;
                  }
                  final items = List<MeetingType>.from(types);
                  final item = items.removeAt(oldIndex);
                  items.insert(newIndex, item);
                  
                  final repository = ref.read(masterRepositoryProvider);
                  await repository.updateMeetingTypeOrders(items);
                },
                itemBuilder: (context, index) {
                  final type = types[index];
                  return ListTile(
                    key: ValueKey(type.id),
                    leading: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.drag_indicator, size: 20, color: AppColors.textSecondary),
                        const SizedBox(width: 8),
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _parseColor(type.color),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                    title: Row(
                      children: [
                        Text(type.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                        if (type.dayOfWeek != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _getDayLabel(type.dayOfWeek),
                              style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => _showEditDialog(context, ref, type),
                        ),
                        IconButton(
                          icon: const Icon(Icons.visibility_off_outlined, size: 20, color: Colors.orange),
                          tooltip: '非表示にする',
                          onPressed: () => _showDeactivateConfirm(context, ref, type),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.add, color: AppColors.primary),
                title: const Text('新しい集会を追加', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                onTap: () => _showAddDialog(context, ref, types.length),
              ),
            ],
          ),
          loading: () => const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => ListTile(title: Text('エラー: $e')),
        ),

        // Inactive Meeting Types Section
        inactiveTypesAsync.when(
          data: (inactiveTypes) {
            if (inactiveTypes.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '非表示の集会',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ...inactiveTypes.map((type) => ListTile(
                  leading: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _parseColor(type.color).withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                  ),
                  title: Text(type.name, style: const TextStyle(color: AppColors.textSecondary)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.visibility, size: 18),
                        label: const Text('復活'),
                        onPressed: () => _reactivateMeetingType(context, ref, type),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_forever, size: 20, color: Colors.red),
                        tooltip: '完全削除',
                        onPressed: () => _showPermanentDeleteConfirm(context, ref, type),
                      ),
                    ],
                  ),
                )),
              ],
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ],
    );
  }

  String _getDayLabel(int? day) {
    switch (day) {
      case 1: return '月曜';
      case 2: return '火曜';
      case 3: return '水曜';
      case 4: return '木曜';
      case 5: return '金曜';
      case 6: return '土曜';
      case 7: return '日曜';
      default: return 'なし';
    }
  }

  Color _parseColor(String? colorStr) {
    if (colorStr == null || !colorStr.startsWith('#')) return AppColors.primary;
    try {
      return Color(int.parse(colorStr.substring(1), radix: 16) + 0xFF000000);
    } catch (_) {
      return AppColors.primary;
    }
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref, int currentCount) async {
    final nameController = TextEditingController();
    int? selectedDay;
    
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('集会の追加'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: '集会名', hintText: '例: 祈祷会、聖書勉強会など'),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int?>(
                value: selectedDay,
                decoration: const InputDecoration(labelText: '開催曜日'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('指定なし')),
                  const DropdownMenuItem(value: 7, child: Text('日曜日')),
                  const DropdownMenuItem(value: 1, child: Text('月曜日')),
                  const DropdownMenuItem(value: 2, child: Text('火曜日')),
                  const DropdownMenuItem(value: 3, child: Text('水曜日')),
                  const DropdownMenuItem(value: 4, child: Text('木曜日')),
                  const DropdownMenuItem(value: 5, child: Text('金曜日')),
                  const DropdownMenuItem(value: 6, child: Text('土曜日')),
                ],
                onChanged: (val) {
                  setState(() => selectedDay = val);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty) {
                  final repository = ref.read(masterRepositoryProvider);
                  final name = nameController.text.trim();
                  
                  final existing = await repository.findInactiveMeetingTypeByName(name);
                  if (existing != null && context.mounted) {
                    Navigator.pop(context);
                    _showReactivateSuggestion(context, ref, existing);
                    return;
                  }

                  final now = DateTime.now();
                  await repository.insertMeetingType(MeetingTypesCompanion.insert(
                    name: name,
                    dayOfWeek: Value(selectedDay),
                    displayOrder: Value(currentCount),
                    color: const Value('#6366F1'),
                    createdAt: now,
                    updatedAt: now,
                  ));
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('追加'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showReactivateSuggestion(BuildContext context, WidgetRef ref, MeetingType existing) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('既存の集会を復活'),
        content: Text('「${existing.name}」は以前削除されていますが、過去の出席記録が残っています。\n\n既存の集会を復活しますか？それとも同名の新しい集会を作成しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('新規作成'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('復活する'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final repository = ref.read(masterRepositoryProvider);
      await repository.reactivateMeetingType(existing.id);
    } else if (confirmed == false && context.mounted) {
      final repository = ref.read(masterRepositoryProvider);
      final types = await repository.getAllActiveMeetingTypes();
      final now = DateTime.now();
      await repository.insertMeetingType(MeetingTypesCompanion.insert(
        name: existing.name,
        displayOrder: Value(types.length),
        color: const Value('#6366F1'),
        createdAt: now,
        updatedAt: now,
      ));
    }
  }

  Future<void> _showEditDialog(BuildContext context, WidgetRef ref, MeetingType type) async {
    final nameController = TextEditingController(text: type.name);
    int? selectedDay = type.dayOfWeek;
    
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('集会の編集'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: '集会名'),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int?>(
                value: selectedDay,
                decoration: const InputDecoration(labelText: '開催曜日'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('指定なし')),
                  const DropdownMenuItem(value: 7, child: Text('日曜日')),
                  const DropdownMenuItem(value: 1, child: Text('月曜日')),
                  const DropdownMenuItem(value: 2, child: Text('火曜日')),
                  const DropdownMenuItem(value: 3, child: Text('水曜日')),
                  const DropdownMenuItem(value: 4, child: Text('木曜日')),
                  const DropdownMenuItem(value: 5, child: Text('金曜日')),
                  const DropdownMenuItem(value: 6, child: Text('土曜日')),
                ],
                onChanged: (val) {
                  setState(() => selectedDay = val);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isNotEmpty) {
                  final repository = ref.read(masterRepositoryProvider);
                  await repository.updateMeetingType(type.copyWith(
                    name: nameController.text.trim(),
                    dayOfWeek: Value(selectedDay),
                    updatedAt: DateTime.now(),
                  ));
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeactivateConfirm(BuildContext context, WidgetRef ref, MeetingType type) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('非表示にする'),
        content: Text('「${type.name}」を非表示にしますか？\n\n過去の出席記録は保持され、後から復活することもできます。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('非表示にする', style: TextStyle(color: Colors.orange)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final repository = ref.read(masterRepositoryProvider);
      await repository.deactivateMeetingType(type.id);
    }
  }

  Future<void> _reactivateMeetingType(BuildContext context, WidgetRef ref, MeetingType type) async {
    final repository = ref.read(masterRepositoryProvider);
    await repository.reactivateMeetingType(type.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('「${type.name}」を復活しました')),
      );
    }
  }

  Future<void> _showPermanentDeleteConfirm(BuildContext context, WidgetRef ref, MeetingType type) async {
    final firstConfirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('完全削除'),
        content: Text('「${type.name}」を完全に削除しますか？\n\n⚠️ この集会に関連する全ての出席記録も削除されます。この操作は取り消せません。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('削除する', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (firstConfirm != true || !context.mounted) return;

    final secondConfirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('最終確認', style: TextStyle(color: Colors.red)),
        content: Text('本当に「${type.name}」を完全に削除しますか？\n\nこの操作は元に戻せません。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('やめる')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('完全に削除'),
          ),
        ],
      ),
    );

    if (secondConfirm == true) {
      final repository = ref.read(masterRepositoryProvider);
      await repository.deleteMeetingTypePermanently(type.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('「${type.name}」を完全に削除しました')),
        );
      }
    }
  }
}
