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
import '../../auth/providers/auth_provider.dart';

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
          _buildSectionHeader(context, '外観'),
          const Card(
            child: ThemeSettings(),
          ),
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
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('ログアウト', style: TextStyle(color: Colors.red)),
              onTap: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('確認'),
                    content: const Text('ログアウトしますか？'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('ログアウト', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await ref.read(authNotifierProvider.notifier).signOut();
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
}
