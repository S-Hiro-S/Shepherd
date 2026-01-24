import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../theme/app_colors.dart';
import './widgets/meeting_type_settings.dart';
import './widgets/category_settings.dart';
import './widgets/ministry_group_settings.dart';
import './widgets/about_app_settings.dart';
import './widgets/sync_settings.dart';
import './widgets/theme_settings.dart';
import './widgets/member_import_export_settings.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('設定'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader(context, '一般設定'),
          Card(
            child: Consumer(
              builder: (context, ref, child) {
                final churchName = ref.watch(churchNameProvider);
                return ListTile(
                  leading: const Icon(Icons.church),
                  title: const Text('教会名'),
                  subtitle: Text(churchName),
                  trailing: const Icon(Icons.edit, size: 20),
                  onTap: () => _showChurchNameDialog(context, ref, churchName),
                );
              },
            ),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader(context, '外観'),
          const Card(
            child: ThemeSettings(),
          ),
          // ... (existing code follows)
          const SizedBox(height: 32),
          _buildSectionHeader(context, 'データ同期設定'),
          const Card(
            child: SyncSettings(),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader(context, 'メンバーデータ'),
          const Card(
            child: MemberImportExportSettings(),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader(context, '集会管理'),
          const Card(
            child: MeetingTypeSettings(),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader(context, 'メンバー種別'),
          const Card(
            child: CategorySettings(),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader(context, '区分'),
          const Card(
            child: MinistryGroupSettings(),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader(context, 'アプリについて'),
          const Card(
            child: AboutAppSettings(),
          ),
          const SizedBox(height: 32),
          _buildSectionHeader(context, 'アカウント'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.blue),
              title: const Text('役割の切り替え', style: TextStyle(color: Colors.blue)),
              subtitle: const Text('現在の役割を終了し、役割選択画面に戻ります'),
              onTap: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('確認'),
                    content: const Text('現在の役割を終了し、役割選択画面に戻りますか？'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('切り替える'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  ref.read(authProvider.notifier).logout();
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  void _showChurchNameDialog(BuildContext context, WidgetRef ref, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('教会名の変更'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: '教会名'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                await ref.read(systemSettingsProvider.notifier).updateChurchName(controller.text.trim());
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }
}
