import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../../../config/app_config.dart';
import '../../../../services/update_service.dart';
import '../../../../theme/app_colors.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../../../repositories/auth_repository.dart';
import '../../../../repositories/local_auth_repository.dart';
import '../../../../models/auth_user.dart';
import '../../../../providers/app_mode_provider.dart';
import '../../../../providers/debug_settings_provider.dart';

class AboutAppSettings extends ConsumerStatefulWidget {
  const AboutAppSettings({super.key});

  @override
  ConsumerState<AboutAppSettings> createState() => _AboutAppSettingsState();
}

class _AboutAppSettingsState extends ConsumerState<AboutAppSettings> {
  String? _dbPath;
  int _versionTapCount = 0;
  late final TextEditingController _fakeVersionController;

  @override
  void initState() {
    super.initState();
    _loadDbPath();
    final initialFake = ref.read(fakeVersionProvider);
    _fakeVersionController = TextEditingController(text: initialFake ?? '');
  }

  @override
  void dispose() {
    _fakeVersionController.dispose();
    super.dispose();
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
          subtitle: Text('v${ref.watch(currentAppVersionProvider)} (クリックで更新確認)'),
          onTap: () {
            final isDebug = ref.read(debugModeProvider);
            if (!isDebug) {
              _versionTapCount++;
              if (_versionTapCount >= 8) {
                ref.read(debugModeProvider.notifier).setDebugMode(true);
                _versionTapCount = 0;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('デバッグモードが有効になりました')),
                );
              } else if (_versionTapCount >= 4) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('デバッグモード有効化まであと ${8 - _versionTapCount} 回...'),
                    duration: const Duration(milliseconds: 500),
                  ),
                );
              }
            }
            _checkForUpdates(context);
          },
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
        ListTile(
          leading: const Icon(Icons.history),
          title: const Text('バージョン履歴'),
          subtitle: const Text('過去のアップデート内容を確認します'),
          onTap: () => _showChangelog(context),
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
        if (ref.watch(debugModeProvider)) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: _buildDebugSection(context),
          ),
        ],
      ],
    );
  }

  Widget _buildDebugSection(BuildContext context) {
    ref.listen<String?>(fakeVersionProvider, (previous, next) {
      if (_fakeVersionController.text != (next ?? '')) {
        _fakeVersionController.text = next ?? '';
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.bug_report, size: 20, color: Colors.orange),
            const SizedBox(width: 8),
            Text(
              'デバッグ設定 (開発者向け)',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.orange.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '偽装バージョン設定:',
                style: TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 40,
                      child: TextField(
                        controller: _fakeVersionController,
                        decoration: const InputDecoration(
                          hintText: '例: 0.2.4',
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          border: OutlineInputBorder(),
                        ),
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final val = _fakeVersionController.text.trim();
                      if (val.isEmpty) {
                        await ref.read(fakeVersionProvider.notifier).setFakeVersion(null);
                      } else {
                        await ref.read(fakeVersionProvider.notifier).setFakeVersion(val);
                      }
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(val.isEmpty ? 'バージョン偽装を解除しました' : 'バージョンを $val に偽装しました')),
                        );
                      }
                    },
                    child: const Text('保存'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () async {
                      await ref.read(fakeVersionProvider.notifier).setFakeVersion('0.2.4');
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('バージョンを 0.2.4 に偽装しました')),
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.orange),
                    child: const Text('0.2.4 に偽装'),
                  ),
                  OutlinedButton(
                    onPressed: () async {
                      await ref.read(fakeVersionProvider.notifier).setFakeVersion(null);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('バージョン偽装を解除しました')),
                        );
                      }
                    },
                    child: const Text('偽装解除'),
                  ),
                  OutlinedButton(
                    onPressed: () async {
                      await ref.read(fakeVersionProvider.notifier).setFakeVersion(null);
                      await ref.read(debugModeProvider.notifier).setDebugMode(false);
                      _versionTapCount = 0;
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('デバッグモードを無効化しました')),
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('デバッグ無効化'),
                  ),
                ],
              ),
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

  Future<void> _checkForUpdates(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final updateService = ref.read(updateServiceProvider);
    final updateUrl = ref.read(updateCheckUrlProvider);
    final currentVersion = ref.read(currentAppVersionProvider);
    final checkResult = await updateService.checkUpdate(updateUrl, currentVersion: currentVersion);

    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop(); // ローディングダイアログを閉じる

    if (!checkResult.isSuccess) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('更新確認エラー'),
          content: Text(checkResult.errorMessage ?? '不明なエラーが発生しました。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('閉じる'),
            ),
          ],
        ),
      );
    } else if (checkResult.updateInfo == null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('更新プログラムの確認'),
          content: const Text('お使いのバージョンは最新です。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('閉じる'),
            ),
          ],
        ),
      );
    } else {
      final updateInfo = checkResult.updateInfo!;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('新しいバージョン (v${updateInfo.latestVersion}) が利用可能です'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('更新してアプリを再起動しますか？'),
              if (updateInfo.changelog.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('変更内容:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Container(
                  constraints: const BoxConstraints(maxHeight: 150),
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: SingleChildScrollView(
                    child: MarkdownBody(
                      data: updateInfo.changelog,
                      selectable: true,
                      styleSheet: MarkdownStyleSheet(
                        p: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('後で'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                if (Platform.isWindows) {
                  _startUpdate(context, updateInfo);
                } else if (Platform.isAndroid) {
                  try {
                    final updateService = ref.read(updateServiceProvider);
                    final previewUrl = updateService.convertToPreviewLink(updateInfo.downloadUrl);
                    final uri = Uri.parse(previewUrl);
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('ダウンロードページを開けませんでした: $e')),
                      );
                    }
                  }
                }
              },
              child: const Text('今すぐ更新'),
            ),
          ],
        ),
      );
    }
  }

  void _startUpdate(BuildContext context, UpdateInfo info) {
    final progressNotifier = ValueNotifier<double>(0.0);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('アップデートのダウンロード中'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder<double>(
              valueListenable: progressNotifier,
              builder: (context, val, child) {
                final isIndeterminate = val < 0;
                return Column(
                  children: [
                    LinearProgressIndicator(value: isIndeterminate ? null : val),
                    const SizedBox(height: 16),
                    Text(
                      isIndeterminate
                          ? 'ダウンロード中...'
                          : '${(val * 100).toStringAsFixed(0)}% ダウンロード完了',
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );

    final updateService = ref.read(updateServiceProvider);
    
    Future<void> doUpdate() async {
      try {
        await updateService.executeUpdate(info, (p) {
          progressNotifier.value = p;
        });
      } catch (e, stack) {
        debugPrint('Update error: $e\n$stack');
        if (mounted) {
          try {
            Navigator.of(context, rootNavigator: true).pop(); // ダウンロードダイアログを閉じる
          } catch (popError) {
            debugPrint('Failed to pop update dialog: $popError');
          }
          
          showDialog(
            context: context,
            builder: (errContext) => AlertDialog(
              title: const Text('アップデートエラー'),
              content: SingleChildScrollView(
                child: Text('アップデートの適用中にエラーが発生しました。\n\n詳細:\n$e'),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(errContext),
                  child: const Text('閉じる'),
                ),
              ],
            ),
          );
        }
      }
    }

    doUpdate();
  }

  Future<void> _showChangelog(BuildContext context) async {
    try {
      final changelog = await rootBundle.loadString('CHANGELOG.md');
      if (!context.mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('バージョン履歴 (CHANGELOG)'),
          content: SizedBox(
            width: 600,
            height: 500,
            child: Markdown(
              data: changelog,
              selectable: true,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('閉じる'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('履歴の読み込みに失敗しました: $e')),
        );
      }
    }
  }


}
