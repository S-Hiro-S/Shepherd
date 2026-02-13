import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../providers/app_mode_provider.dart';
import '../../../../providers/sync_provider.dart';
import '../../../../models/app_mode.dart';
import '../../../../models/sync_status.dart';
import '../../../../models/lock_mode.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_colors.dart';
import '../../../../providers/database_provider.dart';

class SyncSettings extends ConsumerWidget {
  const SyncSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMode = ref.watch(appModeProvider);
    final syncState = ref.watch(syncNotifierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // モード選択
        ...AppMode.values.map((mode) {
          return RadioListTile<AppMode>(
            title: Text(mode.label, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(mode.description),
            value: mode,
            groupValue: currentMode,
            activeColor: AppColors.primary,
            onChanged: (value) => _handleModeChange(context, ref, value),
          );
        }),
        
        // Google Drive同期の詳細設定（Google Driveモードの場合のみ表示）
        if (currentMode == AppMode.googleDriveSync) ...[
          const Divider(height: 32),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Google Drive同期', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const SizedBox(height: 8),
          
          // 認証状態
          ListTile(
            leading: Icon(
              syncState.isAuthenticated ? Icons.cloud_done : Icons.cloud_off,
              color: syncState.isAuthenticated ? Colors.green : Colors.grey,
            ),
            title: Text(syncState.isAuthenticated ? '同期用アカウント連携済み' : '同期用アカウント未連携'),
            subtitle: syncState.isAuthenticated 
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (syncState.userEmail != null)
                        Text('Google: ${syncState.userEmail!}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                      Text('同期ステータス: ${syncState.status.label}'),
                    ],
                  )
                : const Text('Google Drive同期にはログインが必要です'),
            trailing: syncState.isLoading
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : OutlinedButton(
                    onPressed: () => syncState.isAuthenticated
                        ? _handleSignOut(context, ref)
                        : _handleSignIn(context, ref),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: syncState.isAuthenticated ? Colors.red : AppColors.primary,
                      side: BorderSide(color: syncState.isAuthenticated ? Colors.red : AppColors.primary),
                    ),
                    child: Text(syncState.isAuthenticated ? 'ログアウト' : 'ログイン'),
                  ),
          ),
          
          // 同期アクション（認証済みの場合のみ）
          if (syncState.isAuthenticated) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.sync),
              title: const Text('今すぐ同期'),
              subtitle: syncState.lastSyncTime != null
                  ? Text('最終同期: ${_formatDateTime(syncState.lastSyncTime!)}')
                  : const Text('まだ同期されていません'),
              trailing: syncState.isLoading
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                  : IconButton(
                      icon: const Icon(Icons.sync),
                      onPressed: () => _handleSync(context, ref),
                    ),
            ),
            
            // ロック状態
            ListTile(
              leading: Icon(
                syncState.currentLockMode == LockMode.edit ? Icons.edit : Icons.visibility,
                color: syncState.currentLockMode == LockMode.edit ? Colors.orange : Colors.blue,
              ),
              title: Text(syncState.currentLockMode?.label ?? '未接続'),
              subtitle: Text(syncState.currentLockMode?.description ?? 'ロックを取得してください'),
              trailing: PopupMenuButton<LockMode>(
                onSelected: (mode) => _handleAcquireLock(context, ref, mode),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: LockMode.edit,
                    child: ListTile(
                      leading: Icon(Icons.edit, color: Colors.orange),
                      title: Text('編集モード'),
                      subtitle: Text('他のデバイスは閲覧のみ'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: LockMode.view,
                    child: ListTile(
                      leading: Icon(Icons.visibility, color: Colors.blue),
                      title: Text('閲覧モード'),
                      subtitle: Text('データの閲覧のみ'),
                    ),
                  ),
                ],
                child: const Chip(label: Text('モード変更')),
              ),
            ),
            
            // エラー表示
            if (syncState.error != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(child: Text(syncState.error!, style: const TextStyle(color: Colors.red))),
                    ],
                  ),
                  ),
                ),
          ],
        ],


        
        // メンテナンス（不具合修復用）
        const Divider(height: 32),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text('データ管理・修復', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        const SizedBox(height: 8),
        ListTile(
          leading: const Icon(Icons.build_circle_outlined, color: Colors.orange),
          title: const Text('データの修復'),
          subtitle: const Text('重複した集会名やメンバー種別などを統合します'),
          trailing: OutlinedButton(
            onPressed: () => _handleDataCleanup(context, ref),
            child: const Text('実行'),
          ),
        ),
      ],
    );
  }

  Future<void> _handleDataCleanup(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('データの修復を実行しますか？'),
        content: const Text('同じ名前の集会やメンバー種別が複数ある場合、それらを一つに統合します。この操作は取り消せません。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('実行する'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final db = ref.read(appDatabaseProvider);
        await db.cleanupDuplicatedMasterData();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('データの修復が完了しました')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('修復エラー: $e')),
          );
        }
      }
    }
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.year}/${dt.month}/${dt.day} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _handleModeChange(BuildContext context, WidgetRef ref, AppMode? newMode) async {
    if (newMode == null) return;
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('モード切替の確認'),
        content: Text('動作モードを「${newMode.label}」に切り替えますか？\nアプリの再起動が必要になる場合があります。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('切り替える'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(appModeProvider.notifier).setMode(newMode);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('モードを「${newMode.label}」に切り替えました')),
        );
      }
    }
  }

  Future<void> _handleSignIn(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(syncNotifierProvider.notifier).signIn();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Googleアカウントに接続しました')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ログインエラー: $e')),
        );
      }
    }
  }

  Future<void> _handleSignOut(BuildContext context, WidgetRef ref) async {
    const accountType = 'Google';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ログアウトの確認'),
        content: Text('$accountTypeアカウントからログアウトしますか？\n同期機能が無効になります。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ログアウト'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(syncNotifierProvider.notifier).signOut();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ログアウトしました')),
        );
      }
    }
  }

  Future<void> _handleSync(BuildContext context, WidgetRef ref) async {
    final result = await ref.read(syncNotifierProvider.notifier).sync();
    if (context.mounted) {
      if (result.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('同期が完了しました')),
        );
      } else if (result.isConflict) {
        _showConflictDialog(context, ref);
      } else if (result.isError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('同期エラー: ${result.errorMessage}')),
        );
      }
    }
  }

  Future<void> _handleAcquireLock(BuildContext context, WidgetRef ref, LockMode mode) async {
    final success = await ref.read(syncNotifierProvider.notifier).acquireLock(mode);
    if (context.mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${mode.label}に切り替えました')),
        );
      } else {
        final syncState = ref.read(syncNotifierProvider);
        final error = syncState.error;
        
        // 他の端末がロックを持っている場合、強制解除のダイアログを表示
        if (error != null && error.contains('他の端末') && error.contains('編集中')) {
          final forceRelease = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('ロックの強制解除'),
              content: Text('$error\n\nもし該当の端末でアプリをすでに終了している場合は、ロックを強制的に解除して編集を開始できます。強制解除しますか？'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('キャンセル'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                  child: const Text('強制解除して開始'),
                ),
              ],
            ),
          );

          if (forceRelease == true && context.mounted) {
            final released = await ref.read(syncNotifierProvider.notifier).forceReleaseLock();
            if (released && context.mounted) {
              // 強制解除後に再度ロック取得を試みる
              await _handleAcquireLock(context, ref, mode);
            }
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('ロック取得エラー: $error')),
          );
        }
      }
    }
  }

  void _showConflictDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final syncState = ref.watch(syncNotifierProvider);
          return AlertDialog(
            title: const Text('コンフリクトが発生しました'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ローカルとリモートの両方にデータの変更があります。\nどちらを優先しますか？'),
                const SizedBox(height: 16),
                if (syncState.differences.isNotEmpty) ...[
                  const Text('データ差異の概要:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    width: 400,
                    constraints: const BoxConstraints(maxHeight: 300),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.withAlpha(100)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (int i = 0; i < syncState.differences.length; i++) ...[
                            Builder(
                              builder: (context) {
                                final diff = syncState.differences[i];
                                return ListTile(
                                  dense: true,
                                  title: Text(diff.tableName),
                                  subtitle: Text('ローカル: ${diff.localCount}件 / リモート: ${diff.remoteCount}件'),
                                  trailing: diff.hasDifference 
                                      ? const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 16)
                                      : const Icon(Icons.check, color: Colors.green, size: 16),
                                );
                              },
                            ),
                            if (i < syncState.differences.length - 1) const Divider(height: 1),
                          ],
                        ],
                      ),
                    ),
                  ),
                ] else if (syncState.isLoading) ...[
                  const Center(child: CircularProgressIndicator()),
                  const SizedBox(height: 8),
                  const Text('リモートデータを取得中...', textAlign: TextAlign.center),
                ] else ...[
                  ElevatedButton.icon(
                    onPressed: () => ref.read(syncNotifierProvider.notifier).compareWithRemote(),
                    icon: const Icon(Icons.compare_arrows),
                    label: const Text('データの差異を確認する'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 36),
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await ref.read(syncNotifierProvider.notifier).createBackup();
                  await ref.read(syncNotifierProvider.notifier).forceDownload();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('リモートのデータを適用しました（ローカルはバックアップ済み）')),
                    );
                  }
                },
                child: const Text('リモートを優先'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await ref.read(syncNotifierProvider.notifier).forceUpload();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('ローカルのデータをアップロードしました')),
                    );
                  }
                },
                child: const Text('ローカルを優先'),
              ),
            ],
          );
        },
      ),
    );
  }
}
