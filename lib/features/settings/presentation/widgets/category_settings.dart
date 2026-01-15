import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../database/app_database.dart';
import '../../../../providers/category_group_provider.dart';
import '../../../../providers/meeting_type_provider.dart'; // for masterRepositoryProvider
import '../../../../theme/app_colors.dart';
import 'package:drift/drift.dart' hide Column;

class CategorySettings extends ConsumerWidget {
  const CategorySettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(activeCategoriesProvider);
    final inactiveCategoriesAsync = ref.watch(inactiveCategoriesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        categoriesAsync.when(
          data: (categories) => Column(
            children: [
              ...categories.map((cat) => ListTile(
                leading: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _parseColor(cat.color),
                    shape: BoxShape.circle,
                  ),
                ),
                title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 20),
                      onPressed: () => _showEditDialog(context, ref, cat),
                    ),
                    IconButton(
                      icon: const Icon(Icons.visibility_off_outlined, size: 20, color: Colors.orange),
                      tooltip: '非表示にする',
                      onPressed: () => _showDeactivateConfirm(context, ref, cat),
                    ),
                  ],
                ),
              )),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.add, color: AppColors.primary),
                title: const Text('新しい種別を追加', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                onTap: () => _showAddDialog(context, ref, categories.length),
              ),
            ],
          ),
          loading: () => const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
          error: (e, _) => ListTile(title: Text('エラー: $e')),
        ),

        inactiveCategoriesAsync.when(
          data: (inactive) {
            if (inactive.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('非表示の種別', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary, fontSize: 12)),
                ),
                ...inactive.map((cat) => ListTile(
                  leading: Container(width: 12, height: 12, decoration: BoxDecoration(color: _parseColor(cat.color).withAlpha(128), shape: BoxShape.circle)),
                  title: Text(cat.name, style: const TextStyle(color: AppColors.textSecondary)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton.icon(icon: const Icon(Icons.visibility, size: 18), label: const Text('復活'), onPressed: () => _reactivate(context, ref, cat)),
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

  Color _parseColor(String? colorStr) {
    if (colorStr == null || !colorStr.startsWith('#')) return AppColors.primary;
    try { return Color(int.parse(colorStr.substring(1), radix: 16) + 0xFF000000); } catch (_) { return AppColors.primary; }
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref, int count) async {
    final nameController = TextEditingController();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('種別の追加'),
        content: TextField(controller: nameController, decoration: const InputDecoration(labelText: '種別名'), autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final repository = ref.read(masterRepositoryProvider);
                final name = nameController.text.trim();
                final existing = await repository.findInactiveCategoryByName(name);
                if (existing != null && context.mounted) {
                  Navigator.pop(context);
                  _showReactivateSuggestion(context, ref, existing);
                  return;
                }
                final now = DateTime.now();
                await repository.insertCategory(CustomCategoriesCompanion.insert(name: name, displayOrder: Value(count), createdAt: now, updatedAt: now));
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('追加'),
          ),
        ],
      ),
    );
  }

  Future<void> _showReactivateSuggestion(BuildContext context, WidgetRef ref, CustomCategory existing) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('既存の種別を復活'),
        content: Text('「${existing.name}」は以前削除されています。復活しますか？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('新規作成')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('復活する')),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(masterRepositoryProvider).reactivateCategory(existing.id);
    } else if (confirmed == false && context.mounted) {
      final repository = ref.read(masterRepositoryProvider);
      final cats = await repository.getActiveCategories();
      final now = DateTime.now();
      await repository.insertCategory(CustomCategoriesCompanion.insert(name: existing.name, displayOrder: Value(cats.length), createdAt: now, updatedAt: now));
    }
  }

  Future<void> _showEditDialog(BuildContext context, WidgetRef ref, CustomCategory cat) async {
    final nameController = TextEditingController(text: cat.name);
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('種別の編集'),
        content: TextField(controller: nameController, decoration: const InputDecoration(labelText: '種別名'), autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                await ref.read(masterRepositoryProvider).updateCategory(cat.copyWith(name: nameController.text.trim(), updatedAt: DateTime.now()));
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeactivateConfirm(BuildContext context, WidgetRef ref, CustomCategory cat) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('非表示にする'),
        content: Text('「${cat.name}」を非表示にしますか？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('非表示にする', style: TextStyle(color: Colors.orange))),
        ],
      ),
    );
    if (confirmed == true) await ref.read(masterRepositoryProvider).deactivateCategory(cat.id);
  }

  Future<void> _reactivate(BuildContext context, WidgetRef ref, CustomCategory cat) async {
    await ref.read(masterRepositoryProvider).reactivateCategory(cat.id);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('「${cat.name}」を復活しました')));
  }
}
