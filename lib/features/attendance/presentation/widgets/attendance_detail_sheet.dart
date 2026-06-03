import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../theme/app_colors.dart';
import '../../../../models/attendance_method.dart';
import '../../../../providers/attendance_provider.dart';
import '../../../../providers/member_provider.dart';
import '../../../../providers/settings_provider.dart';
import '../../../../providers/auth_provider.dart';

class AttendanceDetailSheet extends ConsumerWidget {
  final int attendanceId;
  final String meetingName;
  final DateTime date;
  final int meetingTypeId;
  final String? specialEventName;
  final ScrollController scrollController;

  const AttendanceDetailSheet({
    super.key,
    required this.attendanceId,
    required this.meetingName,
    required this.date,
    required this.meetingTypeId,
    this.specialEventName,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendeesAsync = ref.watch(attendeesForRecordProvider(attendanceId));
    final membersAsync = ref.watch(allMembersProvider);
    final appRole = ref.watch(authProvider);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        children: [
          // ハンドル
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // ヘッダー
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              meetingName,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          if (appRole.canEditAttendance && (specialEventName != null && specialEventName!.isNotEmpty))
                            IconButton(
                              icon: const Icon(Icons.edit, size: 16),
                              padding: const EdgeInsets.only(left: 8.0),
                              constraints: const BoxConstraints(),
                              onPressed: () async {
                                final newName = await showDialog<String>(
                                  context: context,
                                  builder: (context) {
                                    final controller = TextEditingController(text: specialEventName ?? '');
                                    return AlertDialog(
                                      title: const Text('特別集会名の変更'),
                                      content: TextField(
                                        controller: controller,
                                        decoration: const InputDecoration(labelText: '集会名', border: OutlineInputBorder()),
                                        autofocus: true,
                                      ),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
                                        ElevatedButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('変更')),
                                      ],
                                    );
                                  },
                                );
                                if (newName != null && context.mounted) {
                                  await ref.read(attendanceNotifierProvider.notifier).updateMeetingMeta(attendanceId, meetingTypeId, newName);
                                  Navigator.pop(context); // シートを閉じて再描画を促す
                                }
                              },
                            ),
                        ],
                      ),
                      Text(
                        DateFormat('yyyy年M月d日（E）', 'ja').format(date),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                if (appRole.canEditAttendance) ...[
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: '出席記録を削除',
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('出席記録の削除'),
                          content: const Text('この日の出席記録を削除しますか？\nこの操作は取り消せません。'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('キャンセル'),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('削除'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true && context.mounted) {
                        try {
                          await ref.read(attendanceNotifierProvider.notifier).deleteAttendanceRecord(attendanceId);
                          if (context.mounted) {
                            Navigator.pop(context); // シートを閉じる
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('出席記録を削除しました')),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('削除エラー: $e')),
                            );
                          }
                        }
                      }
                    },
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context); // シートを閉じる
                      
                      final dateStr = DateFormat('yyyy-MM-dd').format(date);
                      final uri = Uri(
                        path: '/history/checkin/$meetingTypeId/$dateStr',
                        queryParameters: specialEventName != null && specialEventName!.isNotEmpty 
                            ? {'specialEventName': specialEventName} 
                            : null,
                      );
                      context.push(uri.toString());
                    },
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('詳細編集'),
                  ),
                ],
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          // 出席者リスト（メンバー＋ゲスト）
          Expanded(
            child: attendeesAsync.when(
              data: (attendees) {
                final guestsAsync = ref.watch(attendanceGuestsProvider(attendanceId));
                
                return membersAsync.when(
                  data: (members) {
                    final memberMap = {for (var m in members) m.id: m};
                    
                    return guestsAsync.when(
                      data: (guests) {
                        final hasMembers = attendees.isNotEmpty;
                        final hasGuests = guests.isNotEmpty;
                        
                        if (!hasMembers && !hasGuests) {
                          return const Center(child: Text('出席者がいません'));
                        }
                        
                        // メンバー + ゲスト情報を1つのリストとして表示
                        final totalItems = attendees.length + (hasGuests ? guests.length + 1 : 0); // +1 for header
                        
                        return ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: totalItems,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            if (index < attendees.length) {
                              // メンバー
                              final attendee = attendees[index];
                              final member = memberMap[attendee.memberId];
                              final method = attendee.method;
                              
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: method?.color ?? AppColors.success,
                                  child: Icon(
                                    method?.icon ?? Icons.check,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                title: Text(member?.name ?? '不明なメンバー'),
                                subtitle: Text(ref.watch(attendanceMethodLabelProvider(method))),
                              );
                            } else if (index == attendees.length && hasGuests) {
                              // ゲストセクションヘッダー
                              return const Padding(
                                padding: EdgeInsets.only(top: 12, bottom: 4),
                                child: Text(
                                  'ゲスト',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.orange,
                                  ),
                                ),
                              );
                            } else {
                              // ゲスト行
                              final guestIndex = index - attendees.length - 1;
                              final guest = guests[guestIndex];
                              final guestTotal = guest.adultMaleCount + guest.adultFemaleCount + guest.childMaleCount + guest.childFemaleCount;
                              final adultTotal = guest.adultMaleCount + guest.adultFemaleCount;
                              final childTotal = guest.childMaleCount + guest.childFemaleCount;
                              
                              return ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: Colors.orange,
                                  child: Icon(Icons.group, color: Colors.white, size: 20),
                                ),
                                title: Text(guest.guestName),
                                subtitle: Text('大人$adultTotal名 / 子供$childTotal名 (計$guestTotal名)'),
                              );
                            }
                          },
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(child: Text('ゲスト読込エラー: $e')),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('エラー: $e')),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('エラー: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
