import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../theme/app_colors.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../../../repositories/auth_repository.dart';
import '../../../../repositories/local_auth_repository.dart';
import '../../../../models/auth_user.dart';

class AboutAppSettings extends ConsumerStatefulWidget {
  const AboutAppSettings({super.key});

  @override
  ConsumerState<AboutAppSettings> createState() => _AboutAppSettingsState();
}

class _AboutAppSettingsState extends ConsumerState<AboutAppSettings> {
  String? _dbPath;

  @override
  void initState() {
    super.initState();
    _loadDbPath();
  }

  Future<void> _loadDbPath() async {
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final supportDir = await getApplicationSupportDirectory();
      
      final docsPath = p.join(docsDir.path, 'shepherd_db.sqlite');
      final supportPath = p.join(supportDir.path, 'shepherd_db.sqlite');
      
      if (!mounted) return;
      
      // drift_flutter on Windows defaults to Documents/
      if (await File(docsPath).exists()) {
        if (mounted) setState(() => _dbPath = docsPath);
      } else if (await File(supportPath).exists()) {
        if (mounted) setState(() => _dbPath = supportPath);
      } else {
        // もしどちらにもなければ、デフォルトのDocumentsを表示
        if (mounted) setState(() => _dbPath = docsPath);
      }
    } catch (e) {
      final dir = await getApplicationDocumentsDirectory();
      if (mounted) setState(() => _dbPath = p.join(dir.path, 'shepherd_db.sqlite'));
    }
  }

  Future<void> _openFolder() async {
    if (_dbPath == null) return;
    final folder = p.dirname(_dbPath!);
    final uri = Uri.file(folder);
    
    try {
      if (Platform.isWindows) {
        // Windowsでは explorer /select を使うとファイルまでハイライトできるが、
        // 単純にフォルダを開くだけなら launchUrl で十分
        await launchUrl(uri);
      } else {
        await launchUrl(uri);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('フォルダを開けませんでした: $e')),
        );
      }
    }
  }

  Future<void> _copyPath() async {
    if (_dbPath == null) return;
    final folder = p.dirname(_dbPath!);
    await Clipboard.setData(ClipboardData(text: folder));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('フォルダのパスをコピーしました')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userRole = ref.watch(userRoleProvider);
    final isAdmin = userRole == UserRole.admin;
    final authRepo = ref.watch(authRepositoryProvider);
    
    String? trialInfo;
    if (authRepo is LocalAuthRepository) {
      final isExpired = authRepo.isTrialExpired();
      trialInfo = isExpired ? '試用期間終了 (機能制限中)' : '試用期間中 (30日間)';
    }

    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('バージョン'),
          subtitle: const Text('1.0.0'),
          trailing: trialInfo != null ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: trialInfo.contains('終了') ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              trialInfo,
              style: TextStyle(
                fontSize: 10,
                color: trialInfo.contains('終了') ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ) : null,
        ),
        const Divider(height: 1),
        if (isAdmin)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.storage, size: 20, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text(
                      'データベースの保存場所',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '保存先フォルダ:',
                            style: TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                          ),
                          InkWell(
                            onTap: _loadDbPath,
                            child: const Icon(Icons.refresh, size: 14, color: AppColors.primary),
                          ),
                        ],
                       ),
                      const SizedBox(height: 4),
                      SelectableText(
                        _dbPath != null ? p.dirname(_dbPath!) : '読み込み中...',
                        style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(),
                      ),
                      const Text(
                        'データベースファイル名:',
                        style: TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _dbPath != null ? p.basename(_dbPath!) : '---',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '※ PCの交換時には、上記のフォルダにあるファイルをすべてバックアップ（コピー）し、新しいPCの同様の場所に配置してください。',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _openFolder,
                        icon: const Icon(Icons.folder_open),
                        label: const Text('フォルダを開く'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _copyPath,
                        icon: const Icon(Icons.copy),
                        label: const Text('フォルダパスをコピー'),
                      ),
                    ),
                  ],
                ),
                if (trialInfo != null) ...[
                   const SizedBox(height: 32),
                   const Divider(),
                   const SizedBox(height: 16),
                   Text(
                     'ライセンス認証',
                     style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                   ),
                   const SizedBox(height: 8),
                   const Text(
                     'スタンドアロン版をご利用の場合は、ライセンスキーを入力して制限を解除できます。',
                     style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                   ),
                   const SizedBox(height: 12),
                   SizedBox(
                     width: double.infinity,
                     child: ElevatedButton(
                       onPressed: () => _showLicenseDialog(context),
                       child: const Text('ライセンスキーを入力'),
                     ),
                   ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  void _showLicenseDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ライセンス認証'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'ライセンスキー',
            hintText: 'SHEPHERD-XXXX-XXXX',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
          ElevatedButton(
            onPressed: () async {
              try {
                final authRepo = ref.read(authRepositoryProvider);
                if (authRepo is LocalAuthRepository) {
                  await authRepo.activateLicense(controller.text.trim());
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('ライセンスを認証しました。アプリを再起動してください。')),
                    );
                  }
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('エラー: $e')),
                  );
                }
              }
            },
            child: const Text('認証'),
          ),
        ],
      ),
    );
  }
}
