import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../theme/app_colors.dart';
import '../../../../models/attendance_method.dart';
import '../../../../providers/attendance_provider.dart';
import '../../../../providers/member_provider.dart';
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
                      Text(
                        meetingName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        DateFormat('yyyy年M月d日（E）', 'ja').format(date),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                if (appRole.canEditAttendance)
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
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // 出席者リスト
          Expanded(
            child: attendeesAsync.when(
              data: (attendees) {
                if (attendees.isEmpty) {
                  return const Center(child: Text('出席者がいません'));
                }
                
                return membersAsync.when(
                  data: (members) {
                    final memberMap = {for (var m in members) m.id: m};
                    
                    return ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: attendees.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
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
                          subtitle: Text(method?.label ?? '出席'),
                        );
                      },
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
