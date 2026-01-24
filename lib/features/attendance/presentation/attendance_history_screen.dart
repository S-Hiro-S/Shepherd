import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../providers/member_provider.dart';
import '../../../../providers/meeting_type_provider.dart';
import '../../../../providers/attendance_provider.dart';
import '../../../../theme/app_colors.dart';
import '../../../../models/attendance_method.dart';
import '../../../../models/ministry_group.dart';
import '../../../../providers/auth_provider.dart';

/// 過去の集会出席者を確認する画面
class AttendanceHistoryScreen extends ConsumerStatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  ConsumerState<AttendanceHistoryScreen> createState() => _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends ConsumerState<AttendanceHistoryScreen> {
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(attendanceRecordsForMonthProvider(_selectedMonth));
    final meetingTypesAsync = ref.watch(activeMeetingTypesProvider);
    final membersAsync = ref.watch(allMembersProvider);
    final appRole = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('出席履歴'),
        actions: [
          if (appRole.canEditAttendance)
            TextButton.icon(
              onPressed: _showQuickAddDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('記録のみ追加'),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
            ),
        ],
      ),
      body: Column(
        children: [
          // 月選択
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).cardColor,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    setState(() {
                      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
                    });
                  },
                ),
                Text(
                  DateFormat('yyyy年M月').format(_selectedMonth),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    final now = DateTime.now();
                    if (_selectedMonth.year < now.year || 
                        (_selectedMonth.year == now.year && _selectedMonth.month < now.month)) {
                      setState(() {
                        _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          
          // 出席記録リスト
          Expanded(
            child: recordsAsync.when(
              data: (records) {
                if (records.isEmpty) {
                  return const Center(
                    child: Text('この月の出席記録はありません'),
                  );
                }
                
                return meetingTypesAsync.when(
                  data: (meetingTypes) {
                    final meetingTypeMap = {for (var mt in meetingTypes) mt.id: mt};
                    
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: records.length,
                      itemBuilder: (context, index) {
                        final record = records[index];
                        final meetingType = meetingTypeMap[record.meetingTypeId];
                        final dateStr = DateFormat('yyyy-MM-dd').format(record.date);
                        
                        // 大人・子どもの内訳を計算
                        return membersAsync.when(
                          data: (members) {
                            if (record.isSummaryOnly) {
                              // 簡易入力モードは保存された数値をそのまま使用（即時反映のため）
                              return _buildRecordCard(
                                context: context,
                                record: record,
                                meetingType: meetingType,
                                dateStr: dateStr,
                                adultCount: record.manualAdultCount ?? record.totalCount,
                                childCount: record.manualChildCount ?? 0,
                              );
                            }

                            return Consumer(
                              builder: (context, ref, _) {
                                final attendeesAsync = ref.watch(attendeesForRecordProvider(record.id));
                                final guestsAsync = ref.watch(attendanceGuestsProvider(record.id));

                                return attendeesAsync.when(
                                  data: (attendees) {
                                    return guestsAsync.when(
                                      data: (guests) {
                                        final memberMap = {for (var m in members) m.id: m};
                                        int adultCount = 0;
                                        int childCount = 0;
                                        
                                        // メンバー分
                                        for (final attendee in attendees) {
                                          final member = memberMap[attendee.memberId];
                                          if (member?.ministryGroup == MinistryGroup.kodomo) {
                                            childCount++;
                                          } else {
                                            adultCount++;
                                          }
                                        }
                                        
                                        // ゲスト分を合算
                                        for (final g in guests) {
                                          adultCount += (g.adultMaleCount + g.adultFemaleCount);
                                          childCount += (g.childMaleCount + g.childFemaleCount);
                                        }
                                        
                                        return _buildRecordCard(
                                          context: context,
                                          record: record,
                                          meetingType: meetingType,
                                          dateStr: dateStr,
                                          adultCount: adultCount,
                                          childCount: childCount,
                                        );
                                      },
                                      loading: () => _buildRecordCard(
                                        context: context,
                                        record: record,
                                        meetingType: meetingType,
                                        dateStr: dateStr,
                                        adultCount: null,
                                        childCount: null,
                                      ),
                                      error: (_, __) => _buildRecordCard(
                                        context: context,
                                        record: record,
                                        meetingType: meetingType,
                                        dateStr: dateStr,
                                        adultCount: null,
                                        childCount: null,
                                      ),
                                    );
                                  },
                                  loading: () => _buildRecordCard(
                                    context: context,
                                    record: record,
                                    meetingType: meetingType,
                                    dateStr: dateStr,
                                    adultCount: null,
                                    childCount: null,
                                  ),
                                  error: (_, __) => _buildRecordCard(
                                    context: context,
                                    record: record,
                                    meetingType: meetingType,
                                    dateStr: dateStr,
                                    adultCount: null,
                                    childCount: null,
                                  ),
                                );
                              },
                            );
                          },
                          loading: () => _buildRecordCard(
                            context: context,
                            record: record,
                            meetingType: meetingType,
                            dateStr: dateStr,
                            adultCount: null,
                            childCount: null,
                          ),
                          error: (_, __) => _buildRecordCard(
                            context: context,
                            record: record,
                            meetingType: meetingType,
                            dateStr: dateStr,
                            adultCount: null,
                            childCount: null,
                          ),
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

  Widget _buildRecordCard({
    required BuildContext context,
    required dynamic record,
    required dynamic meetingType,
    required String dateStr,
    required int? adultCount,
    required int? childCount,
  }) {
    final totalCount = record.totalCount;
    String subtitleText = '${DateFormat('M月d日（E）', 'ja').format(record.date)} - $totalCount名';
    if (adultCount != null && childCount != null && totalCount > 0) {
      subtitleText = '${DateFormat('M月d日（E）', 'ja').format(record.date)} - $totalCount名（大人$adultCount・子ども$childCount）';
    }
    
    // 特別集会の場合は「特別集会：○○」と表示
    final isSpecialEvent = record.specialEventName != null && record.specialEventName!.isNotEmpty;
    final displayTitle = isSpecialEvent 
        ? '特別集会：${record.specialEventName}' 
        : (meetingType?.name ?? '集会');
    
    // 献金額があれば表示
    if (record.offeringAmount != null) {
      subtitleText += '\n献金: ${NumberFormat("#,###", "en_US").format(record.offeringAmount)}円';
    }

    final appRole = ref.watch(authProvider);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isSpecialEvent ? Colors.orange : (totalCount > 0 ? AppColors.primary : Colors.grey),
          child: isSpecialEvent 
              ? const Icon(Icons.celebration, color: Colors.white, size: 20)
              : Text(
                  DateFormat('d').format(record.date),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
        ),
        title: Text(
          displayTitle,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitleText),
            if (record.isSummaryOnly)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
                ),
                child: const Text(
                  '簡易入力（人数固定）',
                  style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
        isThreeLine: record.offeringAmount != null || record.isSummaryOnly,
        trailing: appRole.canEditAttendance ? Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              tooltip: '編集',
              onPressed: () => _showSimpleEditDialog(
                context, 
                record, 
                displayTitle, 
                dateStr,
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, size: 20),
              onSelected: (value) async {
                if (value == 'delete') {
                  await _confirmDelete(record.id, meetingType?.name ?? '集会', record.date);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading: Icon(Icons.delete, color: Colors.red),
                    title: Text('削除', style: TextStyle(color: Colors.red)),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ],
        ) : const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
        onTap: () => _showAttendanceDetail(
          context, 
          record.id, 
          meetingType?.name ?? '集会', 
          record.date,
          record.meetingTypeId,
          record.specialEventName,
        ),
      ),
    );
  }

  Future<void> _showSimpleEditDialog(
    BuildContext context, 
    dynamic record, 
    String title, 
    String dateStr,
  ) async {
    final noteController = TextEditingController(text: record.memo);
    final offeringController = TextEditingController(
      text: record.offeringAmount?.toString() ?? '',
    );
    
    int adultCount = record.isSummaryOnly ? (record.manualAdultCount ?? record.totalCount) : 0;
    int childCount = record.isSummaryOnly ? (record.manualChildCount ?? 0) : 0;

    // Dialogを表示
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 4),
                Text(
                  DateFormat('yyyy年M月d日（E）', 'ja').format(record.date),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (record.isSummaryOnly) ...[
                    const Text('簡易入力モード（人数固定）', style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _buildManualCounter('大人', adultCount, (v) => setDialogState(() => adultCount = v)),
                    const SizedBox(height: 8),
                    _buildManualCounter('子供', childCount, (v) => setDialogState(() => childCount = v)),
                    const Divider(height: 24),
                  ],
                  // 献金入力
                  TextField(
                    controller: offeringController,
                    decoration: const InputDecoration(
                      labelText: '献金',
                      suffixText: '円',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  // メモ入力
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(
                      labelText: 'メモ',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            actions: [
              // 詳細編集へのリンク（簡易入力モードでなければ表示）
              if (!record.isSummaryOnly)
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context); // ダイアログを閉じる
                    
                    // 従来の編集画面へ遷移
                    final specialEventName = record.specialEventName;
                      final uri = Uri(
                        path: '/history/checkin/${record.meetingTypeId}/$dateStr',
                        queryParameters: specialEventName != null && specialEventName.isNotEmpty 
                            ? {'specialEventName': specialEventName} 
                            : null,
                      );
                    context.push(uri.toString());
                  },
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('詳細編集'),
                ),
              if (record.isSummaryOnly)
                TextButton(
                  onPressed: () async {
                    try {
                      await ref.read(attendanceNotifierProvider.notifier).saveAttendance(
                        date: record.date,
                        meetingTypeId: record.meetingTypeId,
                        attendanceMap: const {},
                        specialEventName: record.specialEventName,
                        updateAttendanceMembers: false,
                        isSummaryOnly: false,
                      );
                      
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('通常モードに戻しました')),
                        );
                        ref.invalidate(attendanceRecordsForMonthProvider(_selectedMonth));
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('解除エラー: $e')),
                        );
                      }
                    }
                  },
                  child: const Text('通常入力に戻す', style: TextStyle(color: Colors.red)),
                ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('キャンセル', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    final memo = noteController.text.trim();
                    final offeringText = offeringController.text.trim();
                    final offeringAmount = offeringText.isNotEmpty ? int.tryParse(offeringText) : null;
                    
                    await ref.read(attendanceNotifierProvider.notifier).saveAttendance(
                      date: record.date, 
                      meetingTypeId: record.meetingTypeId, 
                      attendanceMap: const {}, 
                      memo: memo.isNotEmpty ? memo : null,
                      specialEventName: record.specialEventName,
                      offeringAmount: offeringAmount,
                      updateAttendanceMembers: false, // メンバーリストを上書きしない
                      isSummaryOnly: record.isSummaryOnly,
                      manualTotalCount: record.isSummaryOnly ? (adultCount + childCount) : null,
                      manualAdultCount: record.isSummaryOnly ? adultCount : null,
                      manualChildCount: record.isSummaryOnly ? childCount : null,
                    );

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('保存しました')));
                      ref.invalidate(attendanceRecordsForMonthProvider(_selectedMonth));
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('エラー: $e')));
                    }
                  }
                },
                child: const Text('保存'),
              ),
            ],
            actionsAlignment: MainAxisAlignment.spaceBetween,
          );
        },
      ),
    );
  }

  void _showQuickAddDialog() {
    DateTime selectedDate = DateTime.now();
    int? selectedMeetingTypeId;
    int adultCount = 0;
    int childCount = 0;
    final offeringController = TextEditingController();
    final memoController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final meetingTypes = ref.watch(activeMeetingTypesProvider).value ?? [];

          return AlertDialog(
            title: const Text('記録のみ追加（簡易入力）'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 日付選択
                  ListTile(
                    title: const Text('日付'),
                    subtitle: Text(DateFormat('yyyy年M月d日（E）', 'ja').format(selectedDate)),
                    trailing: const Icon(Icons.calendar_today, size: 20),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setDialogState(() => selectedDate = picked);
                      }
                    },
                  ),
                  // 集会種別
                  DropdownButtonFormField<int>(
                    value: selectedMeetingTypeId,
                    decoration: const InputDecoration(labelText: '集会種別', border: OutlineInputBorder()),
                    items: meetingTypes.map((mt) => DropdownMenuItem(value: mt.id, child: Text(mt.name))).toList(),
                    onChanged: (v) => setDialogState(() => selectedMeetingTypeId = v),
                  ),
                  const SizedBox(height: 16),
                  _buildManualCounter('大人', adultCount, (v) => setDialogState(() => adultCount = v)),
                  const SizedBox(height: 8),
                  _buildManualCounter('子供', childCount, (v) => setDialogState(() => childCount = v)),
                  const Divider(height: 24),
                  TextField(
                    controller: offeringController,
                    decoration: const InputDecoration(labelText: '献金額', prefixText: '¥ ', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: memoController,
                    decoration: const InputDecoration(labelText: 'メモ', border: OutlineInputBorder()),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
              ElevatedButton(
                onPressed: selectedMeetingTypeId == null ? null : () async {
                  try {
                    final offeringText = offeringController.text.trim();
                    await ref.read(attendanceNotifierProvider.notifier).saveAttendance(
                      date: selectedDate,
                      meetingTypeId: selectedMeetingTypeId!,
                      attendanceMap: const {},
                      memo: memoController.text.trim().isNotEmpty ? memoController.text.trim() : null,
                      offeringAmount: offeringText.isNotEmpty ? int.tryParse(offeringText) : null,
                      updateAttendanceMembers: false,
                      isSummaryOnly: true,
                      manualTotalCount: adultCount + childCount,
                      manualAdultCount: adultCount,
                      manualChildCount: childCount,
                    );
                    if (context.mounted) {
                      Navigator.pop(context);
                      ref.invalidate(attendanceRecordsForMonthProvider(_selectedMonth));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('記録を追加しました')));
                    }
                  } catch (e) {
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('エラー: $e')));
                  }
                },
                child: const Text('追加'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildManualCounter(String label, int value, Function(int) onChanged) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton(
          onPressed: value > 0 ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline, size: 22),
        ),
        SizedBox(
          width: 30,
          child: Text('$value', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        IconButton(
          onPressed: () => onChanged(value + 1),
          icon: const Icon(Icons.add_circle_outline, size: 22),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(int recordId, String meetingName, DateTime date) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('出席記録を削除'),
        content: Text('$meetingName（${DateFormat('M月d日', 'ja').format(date)}）の出席記録を削除しますか？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('削除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final db = ref.read(databaseProvider);
      // 関連する出席メンバーも削除
      await (db.delete(db.attendanceMembers)..where((m) => m.attendanceId.equals(recordId))).go();
      await (db.delete(db.attendanceRecords)..where((r) => r.id.equals(recordId))).go();
      
      ref.invalidate(attendanceRecordsForMonthProvider(_selectedMonth));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('出席記録を削除しました')),
        );
      }
    }
  }

  void _showAttendanceDetail(BuildContext context, int attendanceId, String meetingName, DateTime date, int meetingTypeId, String? specialEventName) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => _AttendanceDetailSheet(
          attendanceId: attendanceId,
          meetingName: meetingName,
          date: date,
          meetingTypeId: meetingTypeId,
          specialEventName: specialEventName,
          scrollController: scrollController,
        ),
      ),
    );
  }
}

class _AttendanceDetailSheet extends ConsumerWidget {
  final int attendanceId;
  final String meetingName;
  final DateTime date;
  final int meetingTypeId;
  final String? specialEventName;
  final ScrollController scrollController;

  const _AttendanceDetailSheet({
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
