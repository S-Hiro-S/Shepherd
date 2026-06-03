import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/app_role.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/sync_provider.dart';

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  final _passwordController = TextEditingController();
  bool _isObscured = true;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSyncTrigger() async {
    // ログイン時に同期接続を試みる（または認証状態を確認）
    await ref.read(syncNotifierProvider.notifier).checkAuth();
    
    if (!mounted) return;

    // ロールに基づいた最適なロック確保と同期（自動ワークフロー）を実行
    // UIをブロックしないように await しない（Routerが遷移を管理するため）
    final syncState = ref.read(syncNotifierProvider);
    if (syncState.isAuthenticated) {
      ref.read(syncNotifierProvider.notifier).autoSync();
    }
  }

  Future<void> _handleAdminLogin() async {
    setState(() {
      _errorMessage = null;
    });

    final password = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('管理者認証'),
        content: StatefulBuilder(
          builder: (context, setState) => TextField(
            controller: _passwordController,
            obscureText: _isObscured,
            decoration: InputDecoration(
              labelText: 'パスワード',
              hintText: '管理者パスワードを入力',
              suffixIcon: IconButton(
                icon: Icon(_isObscured ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _isObscured = !_isObscured),
              ),
            ),
            onSubmitted: (value) => Navigator.of(context).pop(value),
            autofocus: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('キャンセル'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(_passwordController.text),
            child: const Text('ログイン'),
          ),
        ],
      ),
    );

    if (password != null && password.isNotEmpty) {
      final success = await ref.read(authProvider.notifier).loginAsAdmin(password);
      if (!success) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('パスワードが正しくありません')),
        );
      } else {
        await _handleSyncTrigger();
      }
      _passwordController.clear();
    }
  }

  Future<void> _handleViewerRole() async {
    // 閲覧専用の場合は最新データをダウンロード
    await ref.read(authProvider.notifier).selectRole(AppRole.viewer);
    await _handleSyncTrigger();
    await ref.read(syncNotifierProvider.notifier).sync();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.church, size: 80, color: Colors.blue),
              const SizedBox(height: 24),
              Text(
                'Shepherd',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
              ),
              const SizedBox(height: 8),
              const Text('出席管理システムへようこそ'),
              const SizedBox(height: 48),
              Text(
                'ご利用の役割を選択してください',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 32),
              _buildRoleCard(
                context,
                title: '管理者 (Administrator)',
                description: '全ての機能・名簿・牧会ノートの管理',
                icon: Icons.admin_panel_settings,
                onTap: _handleAdminLogin,
                color: Colors.red.shade700,
              ),
              const SizedBox(height: 16),
              _buildRoleCard(
                context,
                title: '通常作業 (Staff)',
                description: '出席入力・ゲスト登録・名簿参照',
                icon: Icons.edit_note,
                onTap: () async {
                  await ref.read(authProvider.notifier).selectRole(AppRole.staff);
                  await _handleSyncTrigger();
                },
                color: Colors.blue.shade700,
              ),
              const SizedBox(height: 16),
              _buildRoleCard(
                context,
                title: '閲覧専用 (Viewer)',
                description: '出席履歴と統計の参照のみ',
                icon: Icons.visibility,
                onTap: _handleViewerRole,
                color: Colors.green.shade700,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(horizontal: 32),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
