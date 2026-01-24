import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../theme/app_colors.dart';
import '../../../providers/app_mode_provider.dart';
import '../../../providers/sync_provider.dart';
import '../../../services/sync/powersync/powersync_service.dart';
import '../../../models/app_mode.dart';

class WelcomeSyncScreen extends ConsumerStatefulWidget {
  const WelcomeSyncScreen({super.key});

  @override
  ConsumerState<WelcomeSyncScreen> createState() => _WelcomeSyncScreenState();
}

class _WelcomeSyncScreenState extends ConsumerState<WelcomeSyncScreen> {
  bool _isLoading = false;

  Future<void> _handleModeSelection(AppMode mode) async {
    if (mode == AppMode.googleDriveSync) {
      await _handleGoogleDriveSignIn();
    } else if (mode == AppMode.cloudSync) {
      await _handleCloudSync();
    } else {
      await ref.read(appModeProvider.notifier).setMode(mode);
      // Router will redirect to initial-setup
    }
  }

  Future<void> _handleCloudSync() async {
    setState(() => _isLoading = true);
    try {
      // 1. PowerSync/Supabase初期化
      await PowerSyncService().initialize();
      
      // 2. モード設定
      await ref.read(appModeProvider.notifier).setMode(AppMode.cloudSync);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('クラウド同期モード(試験版)を有効にしました')),
        );
      }
    } catch (e) {
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('初期化エラー: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleGoogleDriveSignIn() async {
    setState(() => _isLoading = true);
    try {
      // 1. まずモードを設定
      await ref.read(appModeProvider.notifier).setMode(AppMode.googleDriveSync);
      
      if (!mounted) return;

      // 2. ログイン実行
      await ref.read(syncNotifierProvider.notifier).signIn();
      
      if (mounted) {
        final syncState = ref.read(syncNotifierProvider);
        if (syncState.isAuthenticated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Googleアカウントに接続し、データを同期しました')),
          );
        }
      }
    } catch (e) {
      final errorMsg = e.toString();
      // 他の端末でロックされている場合（サービス側で"他の端末"という文字列を含めている）
      if (errorMsg.contains('他の端末') && mounted) {
        final result = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('編集ロックの衝突'),
            content: Text('$e\n\n強制的にロックを解除して同期を続行しますか？\n（他の端末で未保存のデータがある場合、失われる可能性があります）'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('キャンセル'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                child: const Text('強制解除して同期'),
              ),
            ],
          ),
        );

        if (result == true && mounted) {
          // 強制解除を実行
          final success = await ref.read(syncNotifierProvider.notifier).forceReleaseLock();
          if (success && mounted) {
            // 再試行
            await _handleGoogleDriveSignIn();
            return;
          }
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラーが発生しました: $e')),
        );
        // 失敗した場合は未設定に戻す（ロック衝突でキャンセルした場合も含む）
        await ref.read(appModeProvider.notifier).setMode(AppMode.unconfigured);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Card(
              elevation: 12,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
              child: Padding(
                padding: const EdgeInsets.all(40.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.sync, size: 72, color: Color(0xFF2E7D32)),
                    const SizedBox(height: 24),
                    Text(
                      'Shepherdへようこそ',
                      style: GoogleFonts.notoSansJp(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'データの保存・同期方法を選択してください',
                      style: GoogleFonts.notoSansJp(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 48),
                    _buildOptionCard(
                      context,
                      title: 'Google Driveで同期',
                      description: '複数のデバイスでデータを共有・バックアップします。Googleログインが必要です。',
                      icon: Icons.cloud_sync,
                      onTap: _isLoading ? null : () => _handleModeSelection(AppMode.googleDriveSync),
                      isPrimary: true,
                    ),
                    const SizedBox(height: 16),
                    _buildOptionCard(
                      context,
                      title: 'クラウド同期 (試験版)',
                      description: 'Supabase + PowerSyncを使用したリアルタイム同期モードです。',
                      icon: Icons.bolt,
                      onTap: _isLoading ? null : () => _handleModeSelection(AppMode.cloudSync),
                    ),
                    const SizedBox(height: 16),
                    _buildOptionCard(
                      context,
                      title: 'このデバイスのみで使用',
                      description: 'データは外部には保存されません。オフラインで利用可能です。',
                      icon: Icons.phonelink_lock,
                      onTap: _isLoading ? null : () => _handleModeSelection(AppMode.standaloneLocal),
                    ),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 24),
                        child: CircularProgressIndicator(),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback? onTap,
    bool isPrimary = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isPrimary ? const Color(0xFF2E7D32) : Colors.grey.shade300,
            width: isPrimary ? 2 : 1,
          ),
          color: isPrimary ? const Color(0xFF2E7D32).withOpacity(0.05) : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 40, color: isPrimary ? const Color(0xFF2E7D32) : Colors.grey.shade600),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.notoSansJp(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isPrimary ? const Color(0xFF2E7D32) : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.notoSansJp(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
