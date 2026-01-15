import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/app_mode_provider.dart';
import '../../../../models/app_mode.dart';
import '../../../../theme/app_colors.dart';

class SyncSettings extends ConsumerWidget {
  const SyncSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMode = ref.watch(appModeProvider);

    return Column(
      children: AppMode.values.map((mode) {
        return RadioListTile<AppMode>(
          title: Text(mode.label, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(mode.description),
          value: mode,
          groupValue: currentMode,
          activeColor: AppColors.primary,
          onChanged: (value) => _handleModeChange(context, ref, value),
        );
      }).toList(),
    );
  }

  Future<void> _handleModeChange(BuildContext context, WidgetRef ref, AppMode? newMode) async {
    if (newMode == null) return;
    
    // 実際にはクラウド同期モードへの切り替え時にSupabaseログイン状況を確認したり、
    // 同期設定チュートリアルを出す必要がありますが、Phase 1では切り替えのみ。
    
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
}
