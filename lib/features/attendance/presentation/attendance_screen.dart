import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:intl/intl.dart';
import 'package:drift/drift.dart' show Value;
import 'widgets/attendance_member_card.dart';
import '../../../../providers/member_provider.dart';
import '../../../../providers/meeting_type_provider.dart';
import '../../../../providers/attendance_provider.dart';
import '../../../../database/app_database.dart';
import '../../../../models/member_category.dart';
import '../../../../models/ministry_group.dart';
import '../../../../providers/settings_provider.dart';
import '../../../../providers/sync_provider.dart';
import '../../../../models/sync_status.dart';
import '../../../../models/attendance_method.dart';
import '../../../../theme/app_colors.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  final int? initialMeetingTypeId;
  final DateTime? initialDate;
  final String? initialSpecialEventName;

  const AttendanceScreen({
    super.key, 
    this.initialMeetingTypeId, 
    this.initialDate,
    this.initialSpecialEventName,
  });

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _memoController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  late DateTime _currentTime;
  Timer? _timer;
  String _selectedFilter = '☆'; // Default to '☆'
  MemberCategory? _selectedCategory;
  MinistryGroup? _selectedGroup;

  static const List<String> _kanaFilters = [
    '全部', '☆', 'あ', 'か', 'さ', 'た', 'な', 'は', 'ま', 'や', 'ら', 'わ', '別帳簿'
  ];

  static const Map<String, List<String>> _kanaRanges = {
    'あ': ['あ', 'い', 'う', 'え', 'お'],
    'か': ['か', 'き', 'く', 'け', 'こ', 'が', 'ぎ', 'ぐ', 'げ', 'ご'],
    'さ': ['さ', 'し', 'す', 'せ', 'そ', 'ざ', 'じ', 'ず', 'ぜ', 'ぞ'],
    'た': ['た', 'ち', 'つ', 'て', 'と', 'だ', 'ぢ', 'づ', 'で', 'ど'],
    'な': ['な', 'に', 'ぬ', 'ね', 'の'],
    'は': ['は', 'ひ', 'ふ', 'へ', 'ほ', 'ば', 'び', 'ぶ', 'べ', 'ぼ', 'ぱ', 'ぴ', 'ぷ', 'ぺ', 'ぽ'],
    'ま': ['ま', 'み', 'む', 'め', 'も'],
    'や': ['や', 'ゆ', 'よ'],
    'ら': ['ら', 'り', 'る', 'れ', 'ろ'],
    'わ': ['わ', 'を', 'ん'],
  };

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _selectedFilter = '☆'; 
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });

    // Initialize from arguments if provided
    if (widget.initialMeetingTypeId != null && widget.initialDate != null) {
      Future.microtask(() {
        ref.read(selectedDateProvider.notifier).state = widget.initialDate!;
        ref.read(selectedMeetingTypeIdProvider.notifier).state = widget.initialMeetingTypeId;
        // widget.initialSpecialEventName が null の場合も含めて明示的に代入（クリア）
        ref.read(specialEventNameProvider.notifier).state = widget.initialSpecialEventName;
        _loadInitialData();
      });
    } else {
      // Load initial data based on existing provider state (e.g. from Selection Screen)
      Future.microtask(() {
        // 通常遷移時は specialEventNameProvider をクリアする
        ref.read(specialEventNameProvider.notifier).state = null;
        _loadInitialData();
      });
    }
  }

  Future<void> _loadInitialData() async {
    final meetingTypeId = ref.read(selectedMeetingTypeIdProvider);
    if (meetingTypeId != null) {
      await ref.read(attendanceNotifierProvider.notifier).loadExistingAttendance();
      if (mounted) {
        _memoController.text = ref.read(attendanceMemoProvider);
        final amount = ref.read(offeringAmountProvider) ?? 0;
        _updateAmountDisplay(amount);
      }
    }
  }

  void _onMeetingTypeChanged(int? value) async {
    ref.read(selectedMeetingTypeIdProvider.notifier).state = value;
    // 集会種別の変更時は特別集会名をクリアする
    ref.read(specialEventNameProvider.notifier).state = null;
    
    await ref.read(attendanceNotifierProvider.notifier).loadExistingAttendance();
    if (mounted) {
      _memoController.text = ref.read(attendanceMemoProvider);
      
      // Update amount controller
      final amount = ref.read(offeringAmountProvider) ?? 0;
      _updateAmountDisplay(amount);
    }
  }

  Timer? _debounceTimer;

  void _updateAmountDisplay(int amount) {
    if (amount == 0) {
      if (_amountController.text.isNotEmpty && _amountController.text != '0') {
         // If user typed "0", leave it. If it was "100" and became 0, clear it?
         // Simpler: If amount is 0, text should be empty to show hint.
         // But if user is typing "0", let them? 
         // If came from external (DB), 0 means empty.
         _amountController.text = '';
      }
      return;
    }
    
    final formatter = NumberFormat('#,###');
    final formatted = formatter.format(amount);
    
    if (_amountController.text != formatted) {
      _amountController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  void _showAddGuestDialog() async {
    final recordAsync = ref.read(currentAttendanceRecordProvider);
    final record = recordAsync.value;
    
    int adultMale = 0;
    int adultFemale = 0;
    int childMale = 0;
    int childFemale = 0;

    // 既存のゲスト数を取得（一般参加レコード）
    if (record != null) {
      final guestsAsync = ref.read(attendanceGuestsProvider(record.id));
      final guests = guestsAsync.valueOrNull ?? [];
      final generalGuest = guests.where((g) => g.guestName == '一般参加').firstOrNull;
      
      if (generalGuest != null) {
        adultMale = generalGuest.adultMaleCount;
        adultFemale = generalGuest.adultFemaleCount;
        childMale = generalGuest.childMaleCount;
        childFemale = generalGuest.childFemaleCount;
      }
    }

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('ゲスト・人数カウント'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('ゲスト（未登録者）の人数を入力してください', style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 24),
                _buildCounterRow(context, '大人 男性', adultMale, (val) => setState(() => adultMale = val)),
                const Divider(height: 16),
                _buildCounterRow(context, '大人 女性', adultFemale, (val) => setState(() => adultFemale = val)),
                const Divider(height: 16),
                _buildCounterRow(context, '子供 男性', childMale, (val) => setState(() => childMale = val)),
                const Divider(height: 16),
                _buildCounterRow(context, '子供 女性', childFemale, (val) => setState(() => childFemale = val)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  // Save Guests
                  await ref.read(attendanceNotifierProvider.notifier).saveGuestCounts(
                    adultMale: adultMale,
                    adultFemale: adultFemale,
                    childMale: childMale,
                    childFemale: childFemale,
                  );
                  
                  if (context.mounted) Navigator.pop(context);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('エラー: $e')));
                  }
                }
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCounterRow(BuildContext context, String label, int value, Function(int) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.remove_circle_outline, size: 32, color: Colors.grey),
          onPressed: () {
            if (value > 0) onChanged(value - 1);
          },
        ),
        GestureDetector(
          onTap: () async {
            // Show simple number input dialog
            final controller = TextEditingController(text: value.toString());
            final newValue = await showDialog<int>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('$labelの人数'),
                content: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  decoration: const InputDecoration(suffixText: '名'),
                  onSubmitted: (v) => Navigator.pop(context, int.tryParse(v) ?? value),
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
                  TextButton(
                    onPressed: () => Navigator.pop(context, int.tryParse(controller.text) ?? value),
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
            if (newValue != null) {
              onChanged(newValue);
            }
          },
          child: Container(
            width: 60,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text('$value', textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline, size: 32, color: Colors.green),
          onPressed: () {
            onChanged(value + 1);
          },
        ),
      ],
    );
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

  Future<void> _editSpecialEventName() async {
    final currentName = ref.read(specialEventNameProvider) ?? '';
    final controller = TextEditingController(text: currentName);
    
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('特別集会名の変更'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: '集会名', 
            hintText: '例：元旦礼拝',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('キャンセル')
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text), 
            child: const Text('変更')
          ),
        ],
      ),
    );

    if (newName != null && mounted) {
      final trimmedName = newName.trim();
      ref.read(specialEventNameProvider.notifier).state = trimmedName.isNotEmpty ? trimmedName : null;
      
      // すでにDBに保存済みのレコードがある場合はメタデータを更新
      final record = ref.read(currentAttendanceRecordProvider).value;
      if (record != null) {
        await ref.read(attendanceNotifierProvider.notifier).updateMeetingMeta(
          record.id, 
          record.meetingTypeId, 
          trimmedName.isNotEmpty ? trimmedName : null
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedMeetingTypeId = ref.watch(selectedMeetingTypeIdProvider);
    final meetingTypesAsync = ref.watch(activeMeetingTypesProvider);
    final membersAsync = ref.watch(allMembersProvider);
    final canEdit = ref.watch(canEditProvider);
    final syncStatus = ref.watch(syncNotifierProvider).status;
    final isConflict = syncStatus == SyncStatus.conflict;
    final isReadOnly = !canEdit || isConflict;
    final specialEventName = ref.watch(specialEventNameProvider);
    final isSpecialEvent = selectedMeetingTypeId == 7;

    // Listen to changes from elsewhere (e.g. loaded from DB)
    ref.listen<int?>(offeringAmountProvider, (prev, next) {
      if (next != null) {
        _updateAmountDisplay(next);
      }
    });

    // Get selected meeting name
    final selectedMeetingName = meetingTypesAsync.when(
      data: (types) {
        final type = types.where((t) => t.id == selectedMeetingTypeId).firstOrNull;
        if (type?.id == 7 && specialEventName != null && specialEventName.isNotEmpty) {
          return '特別集会：$specialEventName';
        }
        return type?.name ?? '未選択';
      },
      loading: () => '読み込み中...',
      error: (_, __) => 'エラー',
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: Column(
        children: [
          // Header Area
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0))),
            ),
            child: Column(
              children: [
                // Row 1: Church/Meeting Name (Left) and DateTime (Right)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Consumer(
                            builder: (context, ref, _) {
                              final churchName = ref.watch(churchNameProvider);
                              return Text(churchName, style: const TextStyle(fontSize: 12, color: Colors.grey));
                            },
                          ),
                          // 特別集会の場合はタップして名称変更できるようにする
                          InkWell(
                            onTap: isSpecialEvent && !isReadOnly ? _editSpecialEventName : null,
                            borderRadius: BorderRadius.circular(4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    selectedMeetingName, 
                                    style: const TextStyle(
                                      fontSize: 22, 
                                      fontWeight: FontWeight.bold, 
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                if (isSpecialEvent && !isReadOnly) ...[
                                  const SizedBox(width: 8),
                                  const Icon(Icons.edit, size: 18, color: Colors.grey),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: _showMemoDialog,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            DateFormat('yyyy年M月d日(E)', 'ja').format(_currentTime),
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black),
                          ),
                          Text(
                            DateFormat('HH:mm:ss').format(_currentTime),
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black, fontFamily: 'monospace'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Row 2: Filters (Unified Row)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Kana Filters
                      ..._kanaFilters.map((filter) {
                        final isSelected = _selectedFilter == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: filter == '☆' 
                              ? Text('☆のみ', style: TextStyle(color: isSelected ? Colors.white : isSelected == false ? Colors.amber : Colors.black, fontWeight: FontWeight.bold, fontSize: 13)) 
                              : Text(filter, style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontSize: 13)),
                            selected: isSelected,
                            onSelected: (v) => setState(() => _selectedFilter = filter),
                            selectedColor: const Color(0xFF4A6741), // Deep green like image
                            backgroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                              side: BorderSide(color: Colors.grey.shade300),
                            ),
                            showCheckmark: false,
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Row 3: Search & Advanced Filters
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 600;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // Name Search
                        Container(
                          width: isNarrow ? double.infinity : 240,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: TextField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              hintText: '名前で検索...',
                              prefixIcon: Icon(Icons.search, size: 18, color: Colors.grey),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 9),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        
                        // Member Category Filter
                        Container(
                          width: isNarrow ? (constraints.maxWidth / 2) - 4 : 180,
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<MemberCategory?>(
                              value: _selectedCategory,
                              isExpanded: true,
                              hint: const Text('会員種別', style: TextStyle(fontSize: 12)),
                              items: [
                                const DropdownMenuItem(value: null, child: Text('全て', style: TextStyle(fontSize: 12))),
                                ...MemberCategory.values.map((c) => DropdownMenuItem(value: c, child: Text(c.label, style: const TextStyle(fontSize: 12)))),
                              ],
                              onChanged: (v) => setState(() => _selectedCategory = v),
                            ),
                          ),
                        ),
  
                        // Ministry Group Filter
                        Container(
                          width: isNarrow ? (constraints.maxWidth / 2) - 4 : 180,
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<MinistryGroup?>(
                              value: _selectedGroup,
                              isExpanded: true,
                              hint: const Text('区分', style: TextStyle(fontSize: 12)),
                              items: [
                                const DropdownMenuItem(value: null, child: Text('全て', style: TextStyle(fontSize: 12))),
                                ...MinistryGroup.values.map((g) => DropdownMenuItem(value: g, child: Text(g.label, style: const TextStyle(fontSize: 12)))),
                              ],
                              onChanged: (v) => setState(() => _selectedGroup = v),
                            ),
                          ),
                        ),
                      ],
                    );
                  }
                ),
              ],
            ),
          ),
          
          // Member List
          Expanded(
            child: selectedMeetingTypeId == null
                ? const Center(child: Text('集会を選択してください'))
                : membersAsync.when(
                    data: (members) {
                      final regulars = ref.watch(meetingRegularsProvider).value ?? [];
                      final attendanceMap = ref.watch(selectedAttendanceMapProvider);
                      
                      // Filter logic
                      var filtered = members.where((m) {
                        // 1. Deceased members are ALWAYS hidden in attendance
                        if (m.deathDate != null) return false;

                        // 2. Separate List Logic
                        if (_selectedFilter == '別帳簿') {
                          // Only show separate list members
                          if (!m.isInSeparateList) return false;
                        } else {
                          // Hide separate list members in normal views (All, Star, Kana)
                          if (m.isInSeparateList) return false;
                        }

                        // Search filter
                        final search = m.name.contains(_searchController.text) || (m.furigana?.contains(_searchController.text) ?? false);
                        if (!search) return false;

                        // Selection filter
                        if (_selectedFilter == '☆' && !regulars.contains(m.id)) return false;

                        // Type filters
                        if (_selectedCategory != null && m.category != _selectedCategory) return false;
                        if (_selectedGroup != null && m.ministryGroup != _selectedGroup) return false;
                        
                        // Kana filter
                        if (_selectedFilter != '全部' && _selectedFilter != '☆' && _selectedFilter != '別帳簿') {
                          final range = _kanaRanges[_selectedFilter] ?? [];
                          final furigana = m.furigana ?? '';
                          if (furigana.isEmpty) return false;
                          if (!range.any((char) => furigana.startsWith(char))) return false;
                        }

                        return true;
                      }).toList();

                      // Sort: Always Alphabetical (Furigana)
                      filtered.sort((a, b) => (a.furigana ?? a.name).compareTo(b.furigana ?? b.name));

                      return LayoutBuilder(
                        builder: (context, constraints) {
                          // 幅に応じて列数を調整
                          final crossAxisCount = (constraints.maxWidth / 200).floor().clamp(2, 8);
                          return GridView.builder(
                            padding: const EdgeInsets.all(12),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              childAspectRatio: 2.2,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final m = filtered[index];
                                return AttendanceMemberCard(
                                  member: m,
                                  currentMethod: attendanceMap[m.id],
                                  isRegular: regulars.contains(m.id),
                                onMethodChanged: isReadOnly ? (_) {} : (method) {
                                  if (method == null) {
                                    ref.read(selectedAttendanceMapProvider.notifier).remove(m.id);
                                  } else {
                                    ref.read(selectedAttendanceMapProvider.notifier).setAttendance(m.id, method);
                                  }
                                  // Auto Save
                                  ref.read(attendanceNotifierProvider.notifier).saveAttendance();
                                },
                                onToggleRegular: isReadOnly ? () {} : () {
                                  ref.read(attendanceNotifierProvider.notifier).toggleRegular(m.id);
                                  // Auto Save
                                  ref.read(attendanceNotifierProvider.notifier).saveAttendance();
                                },
                                );
                            },
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('Error: $e')),
                  ),
          ),
          if (selectedMeetingTypeId != null)
            Container(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + MediaQuery.of(context).padding.bottom),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    offset: const Offset(0, -2),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // Amount Field
                  Container(
                    width: 200,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        const Text('献金額 ', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        Expanded(
                          child: Consumer(
                            builder: (context, ref, child) {
                              return TextField(
                                controller: _amountController,
                                decoration: const InputDecoration(
                                  hintText: '0',
                                  hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
                                  border: InputBorder.none,
                                  isDense: true,
                                  suffixText: '円',
                                ),
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF4A6741)),
                                keyboardType: TextInputType.number,
                                enabled: !isReadOnly,
                                onChanged: isReadOnly ? null : (v) {
                                  // Parse digits only
                                  final clean = v.replaceAll(RegExp(r'[^0-9]'), '');
                                  final val = int.tryParse(clean) ?? 0;
                                  
                                  // Update provider immediately for local state
                                  ref.read(offeringAmountProvider.notifier).state = val;
                                  
                                  // Debounce heavy save operation
                                  if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
                                  _debounceTimer = Timer(const Duration(milliseconds: 1000), () {
                                     ref.read(attendanceNotifierProvider.notifier).saveAttendance();
                                  });
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Guest Button (Centered / Main Action)
                  ElevatedButton.icon(
                    onPressed: isReadOnly ? null : _showAddGuestDialog,
                    icon: const Icon(Icons.person_add),
                    label: const Text('ゲスト追加', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isReadOnly ? Colors.grey : Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                  ),
                  // Stats Row
                  _buildStatsRow(),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _searchController.dispose();
    _memoController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Widget _buildStatsRow() {
    return Consumer(
      builder: (context, ref, _) {
        final isSummaryOnly = ref.watch(isSummaryOnlyProvider);
        int adult = 0;
        int child = 0;

        if (isSummaryOnly) {
          adult = ref.watch(manualAdultCountProvider);
          child = ref.watch(manualChildCountProvider);
        } else {
          // 1. Count selected members
          final attendanceMap = ref.watch(selectedAttendanceMapProvider);
          final membersAsync = ref.watch(allMembersProvider);
          
          membersAsync.whenData((members) {
            final memberMap = {for (var m in members) m.id: m};
            for (final entry in attendanceMap.entries) {
              final member = memberMap[entry.key];
              if (member != null) {
                if (member.ministryGroup == MinistryGroup.kodomo) {
                  child++;
                } else {
                  adult++;
                }
              }
            }
          });

          // 2. Add Guests from DB record if available
          final recordAsync = ref.watch(currentAttendanceRecordProvider);
          recordAsync.whenData((record) {
            if (record != null) {
              final guestsAsync = ref.watch(attendanceGuestsProvider(record.id));
              guestsAsync.whenData((guests) {
                for (final g in guests) {
                  adult += (g.adultMaleCount + g.adultFemaleCount);
                  child += (g.childMaleCount + g.childFemaleCount);
                }
              });
            }
          });
        }

        final total = adult + child;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatItem('大人', adult),
            const SizedBox(width: 16),
            _buildStatItem('子供', child),
            const SizedBox(width: 16),
            _buildStatItem('合計', total, isBold: true),
          ],
        );
      },
    );
  }

  Widget _buildStatItem(String label, int count, {bool isBold = false}) {
    return Row(
      children: [
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 12, 
            color: Colors.grey.shade600,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          '$count名',
          style: TextStyle(
            fontSize: 16, 
            fontWeight: FontWeight.bold,
            color: isBold ? AppColors.primary : Colors.black87,
          ),
        ),
      ],
    );
  }
}
