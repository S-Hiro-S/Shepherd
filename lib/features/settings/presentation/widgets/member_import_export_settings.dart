import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../services/member_csv_service.dart';
import '../../../../providers/member_provider.dart';
import '../../../../providers/attendance_provider.dart';
import '../../../../theme/app_colors.dart';
import '../../../../models/auth_user.dart';
import '../../../auth/providers/auth_provider.dart';

class MemberImportExportSettings extends ConsumerStatefulWidget {
  const MemberImportExportSettings({super.key});

  @override
  ConsumerState<MemberImportExportSettings> createState() => _MemberImportExportSettingsState();
}

class _MemberImportExportSettingsState extends ConsumerState<MemberImportExportSettings> {
  final _csvService = MemberCsvService();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final userRole = ref.watch(userRoleProvider);
    final isAdmin = userRole == UserRole.admin;
    
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const Icon(Icons.description, color: AppColors.primary),
            title: const Text('テンプレートダウンロード'),
            subtitle: const Text('CSVのひな形をダウンロード'),
            trailing: const Icon(Icons.download),
            onTap: _isLoading ? null : _downloadTemplate,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.upload, color: Colors.green),
            title: const Text('エクスポート'),
            subtitle: const Text('全メンバーをCSVに出力'),
            trailing: const Icon(Icons.file_upload),
            onTap: _isLoading ? null : _exportMembers,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.download, color: Colors.orange),
            title: const Text('インポート'),
            subtitle: const Text('CSVからメンバーを一括登録'),
            trailing: const Icon(Icons.file_download),
            onTap: _isLoading ? null : _importMembers,
          ),
          if (isAdmin) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text('全メンバー削除', style: TextStyle(color: Colors.red)),
              subtitle: const Text('すべてのメンバーデータを削除（管理者のみ）'),
              trailing: const Icon(Icons.warning, color: Colors.red),
              onTap: _isLoading ? null : _deleteAllMembers,
            ),
          ],
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Future<void> _downloadTemplate() async {
    setState(() => _isLoading = true);
    try {
      final csv = _csvService.generateTemplate();
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'テンプレートを保存',
        fileName: 'member_template.csv',
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null) {
        final file = File(result);
        // UTF-8 BOMを追加して日本語文字化けを防止
        final bytes = utf8.encode(csv);
        await file.writeAsBytes([0xEF, 0xBB, 0xBF, ...bytes]);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('テンプレートを保存しました')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _exportMembers() async {
    setState(() => _isLoading = true);
    try {
      final members = await ref.read(allMembersProvider.future);
      final csv = _csvService.exportMembers(members);
      
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').substring(0, 19);
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'メンバーデータを保存',
        fileName: 'members_$timestamp.csv',
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null) {
        final file = File(result);
        final bytes = utf8.encode(csv);
        await file.writeAsBytes([0xEF, 0xBB, 0xBF, ...bytes]);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${members.length}件のメンバーをエクスポートしました')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _importMembers() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('インポート確認'),
        content: const Text('CSVファイルからメンバーを一括登録します。\n\n・1行目: ヘッダー\n・2行目: サンプル（無視されます）\n・3行目以降: データ'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('ファイルを選択')),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final bytes = await file.readAsBytes();
        
        // UTF-8 BOMを除去してデコード
        String csvContent;
        List<int> contentBytes = bytes.toList();
        
        // UTF-8 BOMがあれば除去
        if (contentBytes.length >= 3 && contentBytes[0] == 0xEF && contentBytes[1] == 0xBB && contentBytes[2] == 0xBF) {
          contentBytes = contentBytes.sublist(3);
        }
        
        // UTF-8としてデコード（不正なバイトは置換）
        csvContent = utf8.decode(contentBytes, allowMalformed: true);

        final members = _csvService.parseMembers(csvContent);

        if (members.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('インポート可能なデータがありませんでした')),
            );
          }
          return;
        }

        // 既存メンバーの名前リストを取得
        final existingMembers = await ref.read(allMembersProvider.future);
        final existingNames = existingMembers.map((m) => m.name.trim()).toSet();

        // データベースに登録（重複スキップ）
        final db = ref.read(databaseProvider);
        int successCount = 0;
        int skipCount = 0;
        
        for (final companion in members) {
          final name = companion.name.value?.trim() ?? '';
          
          // 同名のメンバーが既に存在する場合はスキップ
          if (existingNames.contains(name)) {
            skipCount++;
            continue;
          }
          
          try {
            await db.into(db.members).insert(companion);
            successCount++;
            existingNames.add(name); // 追加した名前も記録
          } catch (e) {
            // その他のエラーは無視して続行
          }
        }

        // プロバイダーを更新
        ref.invalidate(allMembersProvider);
        ref.invalidate(totalMemberCountProvider);

        if (mounted) {
          String message = '$successCount件をインポートしました';
          if (skipCount > 0) {
            message += '（$skipCount件は既存のためスキップ）';
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteAllMembers() async {
    // 一度目の確認
    final firstConfirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ 全メンバー削除'),
        content: const Text('すべてのメンバーデータを削除します。\n\nこの操作は取り消せません。\n本当に削除しますか？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('削除する', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (firstConfirm != true) return;

    // 二度目の確認（最終確認）
    final secondConfirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🚨 最終確認', style: TextStyle(color: Colors.red)),
        content: const Text('本当にすべてのメンバーを削除しますか？\n\n出席データも関連して削除されます。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('やめる')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('完全に削除する'),
          ),
        ],
      ),
    );

    if (secondConfirm != true) return;

    setState(() => _isLoading = true);
    try {
      final db = ref.read(databaseProvider);
      
      // 関連データも削除
      await db.delete(db.attendanceMembers).go();
      await db.delete(db.pastoralLogs).go();
      await db.delete(db.familyRelationships).go();
      await db.delete(db.ministryRoles).go();
      await db.delete(db.memberMilestones).go();
      await db.delete(db.meetingRegulars).go();
      await db.delete(db.members).go();

      ref.invalidate(allMembersProvider);
      ref.invalidate(totalMemberCountProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('すべてのメンバーを削除しました')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
