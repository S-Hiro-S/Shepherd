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
import '../../../../models/app_role.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../features/auth/providers/auth_provider.dart' as feature_auth;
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
            child: Column(
              children: [
                Consumer(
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
                const Divider(height: 1),
                Consumer(
                  builder: (context, ref, child) {
                    final settings = ref.watch(systemSettingsProvider).value;
                    final inPerson = settings?.inPersonLabel ?? '会堂';
                    final youtube = (settings?.isYoutubeEnabled ?? true) ? (settings?.youtubeLabel ?? 'YouTube') : '無効';
                    final meet = (settings?.isMeetEnabled ?? true) ? (settings?.meetLabel ?? 'Meet') : '無効';
                    return ListTile(
                      leading: const Icon(Icons.settings_input_component),
                      title: const Text('出席方法のカスタマイズ'),
                      subtitle: Text('会堂: $inPerson | 配信: $youtube | 会議: $meet'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _showAttendanceMethodsDialog(context, ref),
                    );
                  },
                ),
              ],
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
            child: Consumer(
              builder: (context, ref, child) {
                final role = ref.watch(authProvider);
                final appUser = ref.watch(feature_auth.currentUserProvider);
                
                return Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                        child: Icon(
                          role == AppRole.admin ? Icons.admin_panel_settings : Icons.person,
                          color: AppColors.primary,
                        ),
                      ),
                      title: Text(appUser?.nickname ?? '現在の役割'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (appUser != null)
                             Text(appUser.email, style: const TextStyle(fontSize: 12)),
                          Text(
                            role == AppRole.admin ? '管理者 (フルアクセス)' : 
                            role == AppRole.staff ? '通常作業 (登録・編集可能)' : 
                            role == AppRole.viewer ? '閲覧専用' : '未設定',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          role.name.toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Consumer(
                      builder: (context, ref, child) {
                        final autoLoginAsync = ref.watch(autoLoginSettingProvider);
                        return autoLoginAsync.when(
                          data: (enabled) => SwitchListTile(
                            secondary: const Icon(Icons.auto_awesome),
                            title: Text(
                              role == AppRole.admin
                                  ? '管理者として自動ログイン'
                                  : role == AppRole.staff
                                      ? 'スタッフとして自動ログイン'
                                      : '閲覧専用として自動ログイン',
                            ),
                            subtitle: const Text('起動時にログイン画面をスキップします'),
                            value: enabled,
                            onChanged: (value) async {
                              if (value && role == AppRole.admin) {
                                // 管理者ロールの場合のみ、有効にする際はパスワードを確認
                                if (!context.mounted) return;
                                final controller = TextEditingController();
                                bool isObscured = true;
                                
                                final password = await showDialog<String>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('管理者認証'),
                                    content: StatefulBuilder(
                                      builder: (context, setState) => TextField(
                                        controller: controller,
                                        obscureText: isObscured,
                                        decoration: InputDecoration(
                                          labelText: 'パスワード',
                                          hintText: '管理者パスワードを入力',
                                          suffixIcon: IconButton(
                                            icon: Icon(isObscured ? Icons.visibility : Icons.visibility_off),
                                            onPressed: () => setState(() => isObscured = !isObscured),
                                          ),
                                        ),
                                        onSubmitted: (value) => Navigator.of(context).pop(value),
                                        autofocus: true,
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          controller.dispose();
                                          Navigator.of(context).pop();
                                        },
                                        child: const Text('キャンセル'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          final text = controller.text;
                                          controller.dispose();
                                          Navigator.of(context).pop(text);
                                        },
                                        child: const Text('確認'),
                                      ),
                                    ],
                                  ),
                                );
                                
                                if (password == null) return;
                                
                                final success = await ref.read(authProvider.notifier).loginAsAdmin(password);
                                if (!success) {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('パスワードが正しくありません')),
                                  );
                                  return;
                                }
                              }
                              
                              await ref.read(authProvider.notifier).setAutoLogin(value);
                              ref.invalidate(autoLoginSettingProvider);
                            },
                          ),
                          loading: () => const ListTile(trailing: CircularProgressIndicator()),
                          error: (_, __) => const SizedBox.shrink(),
                        );
                      },
                    ),
                     const Divider(height: 1),
                     if (role == AppRole.admin) ...[
                       ListTile(
                         leading: const Icon(Icons.lock_open),
                         title: const Text('管理者パスワードの変更'),
                         subtitle: const Text('管理者権限ログイン用のパスワードを変更します'),
                         onTap: () => _showChangePasswordDialog(context, ref),
                       ),
                       const Divider(height: 1),
                     ],
                     ListTile(
                       leading: const Icon(Icons.logout, color: Colors.redAccent),
                       title: const Text('役割を切り替える', style: TextStyle(color: Colors.redAccent)),
                       subtitle: const Text('現在のセッションを終了して役割選択画面に戻ります'),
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
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final currentPasswordController = TextEditingController();
        final newPasswordController = TextEditingController();
        final confirmPasswordController = TextEditingController();
        
        bool isCurrentObscured = true;
        bool isNewObscured = true;
        bool isConfirmObscured = true;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('管理者パスワードの変更'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: currentPasswordController,
                      obscureText: isCurrentObscured,
                      decoration: InputDecoration(
                        labelText: '現在のパスワード',
                        suffixIcon: IconButton(
                          icon: Icon(isCurrentObscured ? Icons.visibility : Icons.visibility_off),
                          onPressed: () => setState(() => isCurrentObscured = !isCurrentObscured),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: newPasswordController,
                      obscureText: isNewObscured,
                      decoration: InputDecoration(
                        labelText: '新しいパスワード',
                        suffixIcon: IconButton(
                          icon: Icon(isNewObscured ? Icons.visibility : Icons.visibility_off),
                          onPressed: () => setState(() => isNewObscured = !isNewObscured),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: confirmPasswordController,
                      obscureText: isConfirmObscured,
                      decoration: InputDecoration(
                        labelText: '新しいパスワード（確認）',
                        suffixIcon: IconButton(
                          icon: Icon(isConfirmObscured ? Icons.visibility : Icons.visibility_off),
                          onPressed: () => setState(() => isConfirmObscured = !isConfirmObscured),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    currentPasswordController.dispose();
                    newPasswordController.dispose();
                    confirmPasswordController.dispose();
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('キャンセル'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final current = currentPasswordController.text;
                    final newPass = newPasswordController.text;
                    final confirm = confirmPasswordController.text;

                    if (current.isEmpty || newPass.isEmpty || confirm.isEmpty) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(content: Text('すべてのフィールドを入力してください')),
                      );
                      return;
                    }

                    if (newPass != confirm) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(content: Text('新しいパスワードが一致しません')),
                      );
                      return;
                    }
                    
                    if (newPass.length < 4) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(content: Text('新しいパスワードは4文字以上で入力してください')),
                      );
                      return;
                    }

                    // 現在のパスワード確認（マスターパスワードも許容）
                    final isCurrentValid = await ref.read(authProvider.notifier).loginAsAdmin(current);
                    if (!isCurrentValid) {
                      if (dialogContext.mounted) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          const SnackBar(content: Text('現在のパスワードが正しくありません')),
                        );
                      }
                      return;
                    }

                    // 変更実行
                    try {
                      await ref.read(authProvider.notifier).changeAdminPassword(newPass);
                      currentPasswordController.dispose();
                      newPasswordController.dispose();
                      confirmPasswordController.dispose();
                      
                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          const SnackBar(content: Text('管理者パスワードを変更しました')),
                        );
                      }
                    } catch (e) {
                      if (dialogContext.mounted) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          SnackBar(content: Text('エラー: $e')),
                        );
                      }
                    }
                  },
                  child: const Text('変更'),
                ),
              ],
            );
          },
        );
      },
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

  void _showAttendanceMethodsDialog(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.read(systemSettingsProvider);
    final settings = settingsAsync.value;
    
    final inPersonController = TextEditingController(text: settings?.inPersonLabel ?? '会堂');
    final youtubeController = TextEditingController(text: settings?.youtubeLabel ?? 'YouTube');
    final meetController = TextEditingController(text: settings?.meetLabel ?? 'Meet');
    
    bool isYoutubeEnabled = settings?.isYoutubeEnabled ?? true;
    bool isMeetEnabled = settings?.isMeetEnabled ?? true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('出席方法のカスタマイズ'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: inPersonController,
                      decoration: const InputDecoration(
                        labelText: '会堂（対面）の表示名',
                        hintText: '例：会堂、礼拝堂、対面',
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      title: const Text('YouTube等 (オンライン配信)'),
                      subtitle: const Text('出席方法にオンライン配信を含める'),
                      value: isYoutubeEnabled,
                      onChanged: (val) => setState(() => isYoutubeEnabled = val),
                      contentPadding: EdgeInsets.zero,
                    ),
                    if (isYoutubeEnabled)
                      TextField(
                        controller: youtubeController,
                        decoration: const InputDecoration(
                          labelText: 'オンライン配信の表示名',
                          hintText: '例：YouTube、Zoom(配信)、LINE(配信)',
                        ),
                      ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      title: const Text('Google Meet等 (双方向会議)'),
                      subtitle: const Text('出席方法に双方向オンライン会議を含める'),
                      value: isMeetEnabled,
                      onChanged: (val) => setState(() => isMeetEnabled = val),
                      contentPadding: EdgeInsets.zero,
                    ),
                    if (isMeetEnabled)
                      TextField(
                        controller: meetController,
                        decoration: const InputDecoration(
                          labelText: '双方向会議の表示名',
                          hintText: '例：Google Meet、Zoom(会議)、LINE通話',
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('キャンセル'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await ref.read(systemSettingsProvider.notifier).updateAttendanceMethodSettings(
                      inPersonLabel: inPersonController.text.trim().isEmpty ? '会堂' : inPersonController.text.trim(),
                      youtubeLabel: youtubeController.text.trim().isEmpty ? 'YouTube' : youtubeController.text.trim(),
                      meetLabel: meetController.text.trim().isEmpty ? 'Meet' : meetController.text.trim(),
                      isYoutubeEnabled: isYoutubeEnabled,
                      isMeetEnabled: isMeetEnabled,
                    );
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('出席方法の設定を更新しました')),
                      );
                    }
                  },
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
