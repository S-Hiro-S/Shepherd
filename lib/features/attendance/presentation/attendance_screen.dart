import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'widgets/attendance_member_card.dart';
import '../../../../widgets/custom_date_picker_field.dart';
import '../../../../providers/member_provider.dart';
import '../../../../providers/meeting_type_provider.dart';
import '../../../../providers/attendance_provider.dart';
import '../../../../theme/app_colors.dart';
import '../../../../database/app_database.dart';
import '../../../../models/member_category.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _memoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // 初期データのロード
    WidgetsBinding.instance.addPostFrameCallback((_) {
       // 日付はProviderの初期値(現在)を使用
       // 集会種別は後でロードされるか、ユーザーが選択
    });
  }

  
  
  void _onMeetingTypeChanged(int? value) async {
    ref.read(selectedMeetingTypeIdProvider.notifier).state = value;
    await ref.read(attendanceNotifierProvider.notifier).loadExistingAttendance();
    _memoController.text = ref.read(attendanceMemoProvider);
  }

  void _showMemoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('集会メモ'),
        content: TextField(
          controller: _memoController,
          decoration: const InputDecoration(
            hintText: '例：大雨、特別講師...',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
          autofocus: true,
          onChanged: (value) {
            ref.read(attendanceMemoProvider.notifier).state = value;
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('閉じる'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedDate = ref.watch(selectedDateProvider);
    final selectedMeetingTypeId = ref.watch(selectedMeetingTypeIdProvider);
    
    final meetingTypesAsync = ref.watch(activeMeetingTypesProvider);
    final membersAsync = ref.watch(allMembersProvider);

    return Scaffold(
      body: Column(
        children: [
          // Header Area
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            color: AppColors.surface,
            child: Column(
              children: [
                // Date + Meeting Type (top row)
                Row(
                  children: [
                    // Date Selector
                    Expanded(
                      flex: 2,
                      child: CustomDatePickerField(
                        labelText: '',
                        initialDate: selectedDate,
                        onDateChanged: (date) async {
                          if (date != null && date != selectedDate) {
                            ref.read(selectedDateProvider.notifier).state = date;
                            await ref.read(attendanceNotifierProvider.notifier).loadExistingAttendance();
                            _memoController.text = ref.read(attendanceMemoProvider);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Meeting Type Selector
                    Expanded(
                      flex: 3,
                      child: meetingTypesAsync.when(
                        data: (types) {
                          final currentDay = selectedDate.weekday;
                          
                          final sortedTypes = List<MeetingType>.from(types);
                          sortedTypes.sort((a, b) {
                            final aMatches = a.dayOfWeek == currentDay;
                            final bMatches = b.dayOfWeek == currentDay;
                            if (aMatches && !bMatches) return -1;
                            if (!aMatches && bMatches) return 1;
                            
                            final aUnassigned = a.dayOfWeek == null;
                            final bUnassigned = b.dayOfWeek == null;
                            if (aUnassigned && !bUnassigned) return -1;
                            if (!aUnassigned && bUnassigned) return 1;
                            
                            return a.displayOrder.compareTo(b.displayOrder);
                          });

                          final exactMatches = types.where((t) => t.dayOfWeek == currentDay).toList();
                          
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (selectedMeetingTypeId == null && exactMatches.isNotEmpty) {
                              _onMeetingTypeChanged(exactMatches.first.id);
                            } else if (selectedMeetingTypeId == null && sortedTypes.isNotEmpty) {
                              _onMeetingTypeChanged(sortedTypes.first.id);
                            }
                          });
                          
                          return DropdownButtonFormField<int>(
                            value: selectedMeetingTypeId,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
                              isDense: true,
                            ),
                            hint: const Text('集会を選択', style: TextStyle(fontSize: 13)),
                            style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                            items: sortedTypes.map((type) {
                              final isMatch = type.dayOfWeek == currentDay;
                              return DropdownMenuItem<int>(
                                value: type.id,
                                child: Text(
                                  type.name + (isMatch ? ' (本日)' : ''),
                                  style: TextStyle(
                                    fontWeight: isMatch ? FontWeight.bold : FontWeight.normal,
                                    color: isMatch ? AppColors.primary : null,
                                    fontSize: 13,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: _onMeetingTypeChanged,
                          );
                        },
                        loading: () => const SizedBox(height: 40, child: Center(child: CircularProgressIndicator(strokeWidth: 2))),
                        error: (_, __) => const Text('エラー'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Filter + Search (second row)
                Row(
                  children: [
                    // Category Filter
                    Expanded(
                      flex: 1,
                      child: Consumer(
                        builder: (context, ref, child) {
                          final selectedCategory = ref.watch(selectedCategoryProvider);
                          return DropdownButtonFormField<MemberCategory?>(
                            value: selectedCategory,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
                              isDense: true,
                              prefixIcon: Icon(PhosphorIconsRegular.funnel, size: 18),
                            ),
                            style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
                            items: [
                              const DropdownMenuItem<MemberCategory?>(value: null, child: Text('全て', style: TextStyle(fontSize: 13))),
                              ...MemberCategory.values.map((category) {
                                return DropdownMenuItem<MemberCategory?>(
                                  value: category,
                                  child: Text(category.label, style: const TextStyle(fontSize: 13)),
                                );
                              }),
                            ],
                            onChanged: (value) {
                              ref.read(selectedCategoryProvider.notifier).state = value;
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Search Bar
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: '検索...',
                          hintStyle: const TextStyle(fontSize: 13),
                          prefixIcon: Icon(PhosphorIconsRegular.magnifyingGlass, size: 18),
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          isDense: true,
                        ),
                        style: const TextStyle(fontSize: 13),
                        onChanged: (value) => setState(() {}),
                      ),
                    ),
                    // Memo toggle button
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(
                        _memoController.text.isNotEmpty ? PhosphorIconsFill.note : PhosphorIconsRegular.note,
                        color: _memoController.text.isNotEmpty ? AppColors.primary : AppColors.textTertiary,
                        size: 20,
                      ),
                      tooltip: '集会メモ',
                      onPressed: () => _showMemoDialog(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const Divider(height: 1),

          // Member List
          Expanded(
            child: membersAsync.when(
              data: (members) {
                final selectedCategory = ref.watch(selectedCategoryProvider);
                final regularsAsync = ref.watch(meetingRegularsProvider);
                final regulars = regularsAsync.value ?? [];
                
                // Sorting & Filtering
                final filteredMembers = members.where((m) {
                  final matchesSearch = m.name.contains(_searchController.text) || 
                         (m.furigana?.contains(_searchController.text) ?? false);
                  final matchesCategory = selectedCategory == null || m.category == selectedCategory;
                  return matchesSearch && matchesCategory;
                }).toList();
                
                // Sort: Regulars first, then Kana
                filteredMembers.sort((a, b) {
                  final isARegular = regulars.contains(a.id);
                  final isBRegular = regulars.contains(b.id);
                  
                  if (isARegular && !isBRegular) return -1;
                  if (!isARegular && isBRegular) return 1;
                  
                  // Same regular status, sort by Kana
                  return (a.furigana ?? a.name).compareTo(b.furigana ?? b.name);
                });

                final attendanceMap = ref.watch(selectedAttendanceMapProvider);

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth > 800 ? 3 : 2; // 2列以上保証
                    return GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: 1.8,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: filteredMembers.length,
                      itemBuilder: (context, index) {
                        final member = filteredMembers[index];
                        final currentMethod = attendanceMap[member.id];
                        final isRegular = regulars.contains(member.id);

                        return AttendanceMemberCard(
                          member: member,
                          currentMethod: currentMethod,
                          isRegular: isRegular,
                          onMethodChanged: (method) {
                             if (method == null) {
                               ref.read(selectedAttendanceMapProvider.notifier).remove(member.id);
                             } else {
                               ref.read(selectedAttendanceMapProvider.notifier).setAttendance(member.id, method);
                             }
                          },
                          onToggleRegular: () {
                            ref.read(attendanceNotifierProvider.notifier).toggleRegular(member.id);
                          },
                        );
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('エラー: $e')),
            ),
          ),
          
          // Bottom Action Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  offset: Offset(0, -2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (selectedMeetingTypeId == null) return;
                      try {
                        await ref.read(attendanceNotifierProvider.notifier).saveAttendance();

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('保存しました'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      } catch (e) {
                         if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('エラー: $e'),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(PhosphorIconsBold.floppyDisk),
                    label: const Text('保存する'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  @override
  void dispose() {
    _searchController.dispose();
    _memoController.dispose();
    super.dispose();
  }
}
