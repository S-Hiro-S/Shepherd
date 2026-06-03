import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../providers/meeting_type_provider.dart';
import '../../../../database/app_database.dart';
import '../../../../providers/attendance_provider.dart';
import '../../../../theme/app_colors.dart';
import '../../../../widgets/custom_date_picker_field.dart';

class MeetingSelectionScreen extends ConsumerWidget {
  const MeetingSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final meetingTypesAsync = ref.watch(activeMeetingTypesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('出席管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: '出席履歴',
            onPressed: () => context.push('/attendance/history'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 日付選択
            Row(
              children: [
                const Text('日付:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomDatePickerField(
                    labelText: '',
                    initialDate: selectedDate,
                    onDateChanged: (date) {
                      if (date != null) {
                        ref.read(selectedDateProvider.notifier).state = date;
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('集会を選択', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            
            // 集会リスト
            Expanded(
              child: meetingTypesAsync.when(
                data: (types) {
                  final currentDay = selectedDate.weekday;
                  
                  // 選択された曜日に一致する集会を優先し、それ以外はdisplayOrder順にする
                  final sortedTypes = List<MeetingType>.from(types);
                  sortedTypes.sort((a, b) {
                    final aMatch = a.dayOfWeek == currentDay ? 0 : 1;
                    final bMatch = b.dayOfWeek == currentDay ? 0 : 1;
                    
                    if (aMatch != bMatch) {
                      return aMatch.compareTo(bMatch);
                    }
                    return a.displayOrder.compareTo(b.displayOrder);
                  });

                  if (sortedTypes.isEmpty) {
                    return const Center(child: Text('集会が登録されていません'));
                  }

                  return ListView.separated(
                    itemCount: sortedTypes.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final type = sortedTypes[index];
                      final isMatch = type.dayOfWeek == currentDay;
                      final dayLabel = type.dayOfWeek != null 
                          ? _getDayLabel(type.dayOfWeek!) 
                          : '曜日未設定';

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isMatch ? AppColors.primary : AppColors.outline,
                          child: Icon(
                            Icons.event,
                            color: isMatch ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                        title: Text(
                          type.name,
                          style: TextStyle(
                            fontWeight: isMatch ? FontWeight.bold : FontWeight.normal,
                            color: isMatch ? AppColors.primary : null,
                          ),
                        ),
                        subtitle: Text(dayLabel),
                        trailing: isMatch 
                            ? const Chip(label: Text('本日', style: TextStyle(fontSize: 12)), backgroundColor: AppColors.primaryLight)
                            : const Icon(Icons.chevron_right),
                        onTap: () {
                          if (type.id == 7 || type.name == '特別集会') {
                            _showSpecialEventDialog(context, ref, selectedDate);
                            return;
                          }
                          // 通常集会の場合は特別集会名をクリア
                          ref.read(specialEventNameProvider.notifier).state = null;
                          ref.read(selectedMeetingTypeIdProvider.notifier).state = type.id;
                          final dateStr = DateFormat('yyyy-MM-dd').format(selectedDate);
                          context.push('/attendance/checkin/${type.id}/$dateStr');
                        },
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('エラー: $e')),
              ),
            ),
            
            // 特別集会ボタン
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showSpecialEventDialog(context, ref, selectedDate),
                icon: const Icon(Icons.celebration),
                label: const Text('特別集会を記録'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: Colors.orange.shade400),
                  foregroundColor: Colors.orange.shade700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showSpecialEventDialog(BuildContext context, WidgetRef ref, DateTime selectedDate) async {
    final eventNameController = TextEditingController();
    DateTime eventDate = selectedDate;
    
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('特別集会を記録'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: eventNameController,
                decoration: const InputDecoration(
                  labelText: '集会名',
                  hintText: '例：元旦礼拝',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('日付'),
                subtitle: Text(DateFormat('yyyy年M月d日（E）', 'ja').format(eventDate)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: eventDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) {
                    setState(() => eventDate = picked);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル'),
            ),
            ElevatedButton(
              onPressed: () {
                if (eventNameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('集会名を入力してください')),
                  );
                  return;
                }
                Navigator.pop(context, {
                  'name': eventNameController.text.trim(),
                  'date': eventDate,
                });
              },
              child: const Text('出席を記録'),
            ),
          ],
        ),
      ),
    );
    
    if (result != null && context.mounted) {
      final meetingTypes = ref.read(activeMeetingTypesProvider).value ?? [];
      if (meetingTypes.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('先に設定画面で集会種別を登録してください')),
        );
        return;
      }
      
      // 特別集会用のパラメータを設定
      ref.read(specialEventNameProvider.notifier).state = result['name'] as String;
      ref.read(selectedDateProvider.notifier).state = result['date'] as DateTime;
      
      final dateStr = DateFormat('yyyy-MM-dd').format(result['date'] as DateTime);
      // 最初の集会種別IDを使用（特別集会でもmeetingTypeIdは必要なため）
      context.push('/attendance/checkin/${meetingTypes.first.id}/$dateStr');
    }
  }

  String _getDayLabel(int dayOfWeek) {
    const days = ['', '月曜日', '火曜日', '水曜日', '木曜日', '金曜日', '土曜日', '日曜日'];
    return days[dayOfWeek];
  }
}
