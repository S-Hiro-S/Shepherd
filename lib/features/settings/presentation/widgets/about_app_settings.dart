import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';
import '../../../../theme/app_colors.dart';

class AboutAppSettings extends StatefulWidget {
  const AboutAppSettings({super.key});

  @override
  State<AboutAppSettings> createState() => _AboutAppSettingsState();
}

class _AboutAppSettingsState extends State<AboutAppSettings> {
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
      
      // drift_flutter on Windows defaults to Documents/
      if (await File(docsPath).exists()) {
        setState(() => _dbPath = docsPath);
      } else if (await File(supportPath).exists()) {
        setState(() => _dbPath = supportPath);
      } else {
        // もしどちらにもなければ、デフォルトのDocumentsを表示
        setState(() => _dbPath = docsPath);
      }
    } catch (e) {
      final dir = await getApplicationDocumentsDirectory();
      setState(() => _dbPath = p.join(dir.path, 'shepherd_db.sqlite'));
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
    return Column(
      children: [
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('バージョン'),
          subtitle: Text('1.0.0'),
        ),
        const Divider(height: 1),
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
                '※ OneDrive（クラウド保存）を使用している場合、ドキュメントフォルダ内にファイルが見つかります。',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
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
            ],
          ),
        ),
      ],
    );
  }
}
