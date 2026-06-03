import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../database/app_database.dart';
import '../../../providers/meeting_type_provider.dart';
import '../../../providers/attendance_provider.dart';
import '../../../theme/app_colors.dart';

class AttendanceSelectionScreen extends ConsumerStatefulWidget {
  const AttendanceSelectionScreen({super.key});

  @override
  ConsumerState<AttendanceSelectionScreen> createState() => _AttendanceSelectionScreenState();
}

class _AttendanceSelectionScreenState extends ConsumerState<AttendanceSelectionScreen> {
  DateTime _selectedDate = DateTime.now();
  int? _selectedMeetingTypeId;

  @override
  void initState() {
    super.initState();
    // 選択された曜日に合致するデフォルトの集会タイプを選択
    Future.microtask(() {
      final types = ref.read(activeMeetingTypesProvider).value;
      if (types != null) {
        _updateDefaultMeetingType(types, _selectedDate);
      }
    });
  }

  void _updateDefaultMeetingType(List<MeetingType> types, DateTime date) {
    if (types.isEmpty) return;
    
    final currentDay = date.weekday;
    // 曜日に一致する集会があるか探す
    final matchedType = types.where((t) => t.dayOfWeek == currentDay).firstOrNull;
    
    if (matchedType != null) {
      setState(() => _selectedMeetingTypeId = matchedType.id);
    } else {
      // 一致するものがない場合は、displayOrder順で最初のものを選択
      final sorted = List<MeetingType>.from(types)..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      setState(() => _selectedMeetingTypeId = sorted.first.id);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      locale: const Locale('ja', 'JP'),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      // 日付変更時に自動的にその曜日に合う集会を選択
      final types = ref.read(activeMeetingTypesProvider).value;
      if (types != null) {
        _updateDefaultMeetingType(types, picked);
      }
    }
  }

  void _proceedToAttendance() {
    if (_selectedMeetingTypeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('集会を選択してください')),
      );
      return;
    }

    // Set providers
    ref.read(selectedDateProvider.notifier).state = _selectedDate;
    ref.read(selectedMeetingTypeIdProvider.notifier).state = _selectedMeetingTypeId;

    // Go to actual attendance management
    context.go('/attendance/manage');
  }

  @override
  Widget build(BuildContext context) {
    final meetingTypesAsync = ref.watch(activeMeetingTypesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('出席管理 - 開始'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Card(
            margin: const EdgeInsets.all(24),
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '出席管理を開始する集会を選択してください',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 32),
                  
                  // Date Selection
                  const Text('日付', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('yyyy年MM月dd日 (E)', 'ja').format(_selectedDate),
                            style: const TextStyle(fontSize: 16),
                          ),
                          const Icon(Icons.calendar_today, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Meeting Type Selection
                  const Text('集会名', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 8),
                  meetingTypesAsync.when(
                    data: (types) {
                      // 最初のデータロード時に自動選択を行う
                      if (_selectedMeetingTypeId == null && types.isNotEmpty) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _updateDefaultMeetingType(types, _selectedDate);
                        });
                      }

                      // 選択された曜日に一致する集会を優先し、それ以外はdisplayOrder順にする
                      final currentDay = _selectedDate.weekday;
                      final sortedTypes = types.toList();
                      sortedTypes.sort((a, b) {
                        final aMatch = a.dayOfWeek == currentDay ? 0 : 1;
                        final bMatch = b.dayOfWeek == currentDay ? 0 : 1;
                        
                        if (aMatch != bMatch) {
                          return aMatch.compareTo(bMatch);
                        }
                        return a.displayOrder.compareTo(b.displayOrder);
                      });

                      return DropdownButtonFormField<int>(
                        value: _selectedMeetingTypeId,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        items: sortedTypes.map((t) => DropdownMenuItem(
                          value: t.id,
                          child: Text(t.name),
                        )).toList(),
                        onChanged: (val) => setState(() => _selectedMeetingTypeId = val),
                        hint: const Text('集会を選択'),
                      );
                    },
                    loading: () => const CircularProgressIndicator(),
                    error: (e, _) => Text('Error: $e'),
                  ),

                  const SizedBox(height: 48),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _proceedToAttendance,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        '出席管理画面へ進む',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
