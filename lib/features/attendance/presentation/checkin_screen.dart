import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../providers/member_provider.dart';
import '../../../../providers/meeting_type_provider.dart';
import '../../../../providers/attendance_provider.dart';
import '../../../../providers/settings_provider.dart';
import 'package:drift/drift.dart' show Value;
import '../../../../theme/app_colors.dart';
import '../../../../database/app_database.dart';
import '../../../../models/attendance_method.dart';
import '../../../../models/member_category.dart';
import '../../../../models/ministry_group.dart';

class CheckinScreen extends ConsumerStatefulWidget {
  final int meetingTypeId;
  final DateTime date;
  final String? specialEventName;

  const CheckinScreen({
    super.key,
    required this.meetingTypeId,
    required this.date,
    this.specialEventName,
  });

  @override
  ConsumerState<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends ConsumerState<CheckinScreen> {
  String _selectedKana = '★'; // デフォルトはスター
  MemberCategory? _selectedCategory; // nullは全カテゴリ
  MinistryGroup? _selectedGroup; // nullは全グループ
  late Timer _clockTimer;
  String _currentTime = '';
  final TextEditingController _offeringAmountController = TextEditingController();
  final TextEditingController _memoController = TextEditingController();

  static const List<String> _kanaFilters = [
    '★', '全部', 'あ', 'か', 'さ', 'た', 'な', 'は', 'ま', 'や', 'ら', 'わ'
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
    _updateTime();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
    
    // 既存の出席データをロード
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(selectedDateProvider.notifier).state = widget.date;
      ref.read(selectedMeetingTypeIdProvider.notifier).state = widget.meetingTypeId;
      
      // 特別集会名が渡されていればセット
      if (widget.specialEventName != null) {
        ref.read(specialEventNameProvider.notifier).state = widget.specialEventName;
      }
      
      await ref.read(attendanceNotifierProvider.notifier).loadExistingAttendance();
      
      // 特別集会の場合は「全部」をデフォルトに（スターは適用外）
      final specialEventName = ref.read(specialEventNameProvider);
      if (specialEventName != null && specialEventName.isNotEmpty) {
        if (mounted) setState(() => _selectedKana = '全部');
        return;
      }
      
      // 通常集会でスターがいなければ「全部」をデフォルトに
      final regulars = ref.read(meetingRegularsProvider).value ?? [];
      if (regulars.isEmpty && mounted) {
        setState(() => _selectedKana = '全部');
      }
    });
  }

  void _updateTime() {
    setState(() {
      _currentTime = DateFormat('HH:mm:ss').format(DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _offeringAmountController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final meetingTypesAsync = ref.watch(activeMeetingTypesProvider);
    final membersAsync = ref.watch(allMembersProvider);
    final attendanceMap = ref.watch(selectedAttendanceMapProvider);
    
    // 献金額の初期値をコントローラーにセット（ロード完了時）
    ref.listen(offeringAmountProvider, (previous, next) {
      if (next != null) {
        final nextStr = next.toString();
        if (_offeringAmountController.text != nextStr) {
          _offeringAmountController.text = nextStr;
        }
      } else {
        if (_offeringAmountController.text.isNotEmpty) {
          _offeringAmountController.clear();
        }
      }
    });

    // メモの初期値をコントローラーにセット（ロード完了時）
    ref.listen(attendanceMemoProvider, (previous, next) {
      if (_memoController.text != next) {
        _memoController.text = next;
      }
    });

    final specialEventName = ref.watch(specialEventNameProvider);
    final isSpecialEvent = specialEventName != null && specialEventName.isNotEmpty;
    
    final meetingName = meetingTypesAsync.whenOrNull(
      data: (types) => types.where((t) => t.id == widget.meetingTypeId).firstOrNull?.name,
    ) ?? '出席受付';
    
    // 特別集会の場合は特別集会名、通常集会の場合は集会種別名を表示
    final displayTitle = isSpecialEvent ? '$meetingName：$specialEventName' : meetingName;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: InkWell(
          onTap: isSpecialEvent ? _editSpecialEventName : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(displayTitle, style: const TextStyle(fontSize: 16)),
                    Text(
                      DateFormat('yyyy年M月d日(E)', 'ja').format(widget.date),
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              if (isSpecialEvent)
                const Padding(
                  padding: EdgeInsets.only(left: 8.0),
                  child: Icon(Icons.edit, size: 16),
                ),
            ],
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  DateFormat('yyyy年M月d日(E)', 'ja').format(DateTime.now()),
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  _currentTime,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _showQuickEntryDialog,
            icon: const Icon(Icons.flash_on),
            tooltip: '簡易入力',
          ),
        ],
      ),
      body: Column(
        children: [
          // リアルタイム集計パネル
          _buildLiveCountPanel(),
          
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // 簡易入力モードのバナー
                  Consumer(
                    builder: (context, ref, child) {
                      final isSummaryOnly = ref.watch(isSummaryOnlyProvider);
                      if (!isSummaryOnly) return const SizedBox.shrink();
                      return Container(
                        width: double.infinity,
                        color: Colors.orange.withValues(alpha: 0.1),
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, color: Colors.orange, size: 20),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                '簡易入力モード（人数固定）: メンバーをタップしても合計人数は変化しません',
                                style: TextStyle(color: Colors.orange, fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                try {
                                  ref.read(isSummaryOnlyProvider.notifier).state = false;
                                  // 手動カウントもリセット
                                  ref.read(manualAdultCountProvider.notifier).state = 0;
                                  ref.read(manualChildCountProvider.notifier).state = 0;
                                  
                                  await ref.read(attendanceNotifierProvider.notifier).saveAttendance(
                                    isSummaryOnly: false,
                                  );
                                  
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('通常入力モードに切り替えました。メンバー操作で人数が更新されます。')),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('解除エラー: $e')),
                                    );
                                  }
                                }
                              },
                              child: const Text('解除'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  
                  // フィルター（スター + 五十音）
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).appBarTheme.backgroundColor?.withOpacity(0.3) ?? Colors.transparent,
                      border: Border(
                        bottom: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 五十音フィルター
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _kanaFilters.map((kana) {
                              final isSelected = _selectedKana == kana;
                              final isStar = kana == '★';
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text(
                                    kana,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isSelected ? Colors.white : (isStar ? Colors.orange : null),
                                    ),
                                  ),
                                  selected: isSelected,
                                  selectedColor: isStar ? Colors.orange : AppColors.primary,
                                  onSelected: (_) => setState(() => _selectedKana = kana),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // カテゴリ・グループフィルター
                        Row(
                          children: [
                            // メンバー種別
                            Expanded(
                              child: DropdownButtonFormField<MemberCategory?>(
                                value: _selectedCategory,
                                decoration: const InputDecoration(
                                  labelText: 'メンバー種別',
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                items: [
                                  const DropdownMenuItem(value: null, child: Text('全て')),
                                  ...MemberCategory.values.map((c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c.label),
                                  )),
                                ],
                                onChanged: (v) => setState(() => _selectedCategory = v),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // 区分
                            Expanded(
                              child: DropdownButtonFormField<MinistryGroup?>(
                                value: _selectedGroup,
                                decoration: const InputDecoration(
                                  labelText: '区分',
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                items: [
                                  const DropdownMenuItem(value: null, child: Text('全て')),
                                  ...MinistryGroup.values.map((g) => DropdownMenuItem(
                                    value: g,
                                    child: Text(g.label),
                                  )),
                                ],
                                onChanged: (v) => setState(() => _selectedGroup = v),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  // メンバーグリッド
                  Consumer(
                    builder: (context, ref, _) {
                      final membersAsync = ref.watch(allMembersProvider);
                      final attendanceMap = ref.watch(selectedAttendanceMapProvider);
                      final regularsAsync = ref.watch(meetingRegularsProvider);
                      
                      return membersAsync.when(
                        data: (members) {
                          final regulars = regularsAsync.value ?? [];
                          final filtered = _filterMembers(members, regulars);
                          
                          if (filtered.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _selectedKana == '★' ? Icons.star_border : Icons.person_off,
                                      size: 48,
                                      color: AppColors.textTertiary,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _selectedKana == '★' ? 'スター登録されたメンバーがいません' : '該当するメンバーがいません',
                                      style: TextStyle(color: AppColors.textSecondary),
                                    ),
                                    if (_selectedKana == '★')
                                      TextButton(
                                        onPressed: () => setState(() => _selectedKana = '全部'),
                                        child: const Text('全部を表示'),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }
                          
                          return LayoutBuilder(
                            builder: (context, constraints) {
                              final crossAxisCount = constraints.maxWidth > 800 ? 5 : 4;
                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                padding: const EdgeInsets.all(12),
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  childAspectRatio: 2.2,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final member = filtered[index];
                                  final method = attendanceMap[member.id];
                                  final isAttended = method != null;
                                  final isRegular = regulars.contains(member.id);

                                  return _MemberButton(
                                    member: member,
                                    isAttended: isAttended,
                                    isRegular: isRegular,
                                    method: method,
                                    onTap: () => _toggleAttendance(member.id, method),
                                    onLongPress: () => _showOptionsMenu(member.id, method, isRegular),
                                  );
                                },
                              );
                            },
                          );
                        },
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (e, _) => Center(child: Text('エラー: $e')),
                      );
                    },
                  ),

                  // ゲストセクション
                  Consumer(
                    builder: (context, ref, _) {
                      final recordAsync = ref.watch(currentAttendanceRecordProvider);
                      return recordAsync.when(
                        data: (record) {
                          if (record == null) return const SizedBox.shrink();
                          
                          final guestsAsync = ref.watch(attendanceGuestsProvider(record.id));
                          return guestsAsync.when(
                            data: (guests) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (guests.isNotEmpty) ...[
                                    const Padding(
                                      padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                                      child: Text('ゲスト・新来者', style: TextStyle(fontWeight: FontWeight.bold)),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: Wrap(
                                        spacing: 8,
                                        children: guests.map((g) {
                                          final total = g.adultMaleCount + g.adultFemaleCount + g.childMaleCount + g.childFemaleCount;
                                          return InputChip(
                                            avatar: const Icon(Icons.person, size: 16),
                                            label: Text('${g.guestName} ($total)'),
                                            onPressed: () => _editGuest(g),
                                            onDeleted: () => _deleteGuest(g.id),
                                            deleteIconColor: Colors.orange,
                                            backgroundColor: Colors.orange.withValues(alpha: 0.1),
                                            side: const BorderSide(color: Colors.orange),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                  ],
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: _addGuest,
                                        icon: const Icon(Icons.person_add),
                                        label: const Text('ゲストを追加'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.orange,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                            loading: () => const SizedBox.shrink(),
                            error: (_, __) => const SizedBox.shrink(),
                          );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      );
                    },
                  ),
                  
                  // メモ・献金入力セクション
                  Container(
                    margin: const EdgeInsets.only(top: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      border: Border(
                        top: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
                        bottom: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildMemoSection(),
                        const Divider(height: 1),
                        _buildOfferingInput(),
                      ],
                    ),
                  ),
                  
                  // 下部余白（FABと重ならないように）
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveAttendance,
        icon: const Icon(Icons.save),
        label: const Text('保存'),
      ),
    );
  }

  Widget _buildLiveCountPanel() {
    return Consumer(
      builder: (context, ref, _) {
        final isSummaryOnly = ref.watch(isSummaryOnlyProvider);
        
        int adult = 0;
        int child = 0;

        if (isSummaryOnly) {
          adult = ref.watch(manualAdultCountProvider);
          child = ref.watch(manualChildCountProvider);
        } else {
          // 選択メンバーの集計
          final attendanceMap = ref.watch(selectedAttendanceMapProvider);
          final membersAsync = ref.watch(allMembersProvider);
          
          membersAsync.whenData((members) {
            final memberMap = {for (var m in members) m.id: m};
            for (final entry in attendanceMap.entries) {
              final member = memberMap[entry.key];
              if (member?.ministryGroup == MinistryGroup.kodomo) {
                child++;
              } else {
                adult++;
              }
            }
          });

          // ゲストの集計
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

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.05),
            border: Border(bottom: BorderSide(color: AppColors.primary.withValues(alpha: 0.2))),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildCountItem('大人', adult, Colors.blue),
              _buildCountItem('子供', child, Colors.green),
              _buildCountItem('合計', total, AppColors.primary, isBold: true),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCountItem(String label, int count, Color color, {bool isBold = false}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  List<Member> _filterMembers(List<Member> members, List<int> regulars) {
    // 亡くなった方を除外
    final livingMembers = members.where((m) => m.deathDate == null).toList();
    
    List<Member> result;
    
    if (_selectedKana == '★') {
      // スターフィルター
      result = livingMembers.where((m) => regulars.contains(m.id)).toList();
    } else if (_selectedKana == '全部') {
      result = List.from(livingMembers);
    } else {
      // 五十音フィルター
      final range = _kanaRanges[_selectedKana] ?? [];
      result = livingMembers
          .where((m) {
            final furigana = m.furigana ?? '';
            if (furigana.isEmpty) return false;
            return range.any((char) => furigana.startsWith(char));
          })
          .toList();
    }
    
    // カテゴリフィルター
    if (_selectedCategory != null) {
      result = result.where((m) => m.category == _selectedCategory).toList();
    }
    
    // グループフィルター
    if (_selectedGroup != null) {
      result = result.where((m) => m.ministryGroup == _selectedGroup).toList();
    }
    
    return result..sort((a, b) => (a.furigana ?? a.name).compareTo(b.furigana ?? b.name));
  }

  Future<void> _toggleAttendance(int memberId, AttendanceMethod? currentMethod) async {
    final notifier = ref.read(attendanceNotifierProvider.notifier);
    final mapNotifier = ref.read(selectedAttendanceMapProvider.notifier);
    final isSummaryOnly = ref.read(isSummaryOnlyProvider);
    
    if (currentMethod != null) {
      // 出席解除
      mapNotifier.remove(memberId);
    } else {
      // 出席登録（デフォルト: 会堂）
      mapNotifier.setAttendance(memberId, AttendanceMethod.inPerson);
    }
    
    // 即時保存
    try {
      await notifier.saveAttendance(
        date: ref.read(selectedDateProvider),
        meetingTypeId: ref.read(selectedMeetingTypeIdProvider)!,
        attendanceMap: ref.read(selectedAttendanceMapProvider),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存エラー: $e')),
        );
      }
    }

    if (isSummaryOnly && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('簡易入力モードのため、合計人数は変更されません。'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  void _showOptionsMenu(int memberId, AttendanceMethod? currentMethod, bool isRegular) {
    final isYoutubeEnabled = ref.read(isYoutubeEnabledProvider);
    final isMeetEnabled = ref.read(isMeetEnabledProvider);

    final visibleMethods = AttendanceMethod.values.where((m) {
      if (m == AttendanceMethod.youtube && !isYoutubeEnabled) return false;
      if (m == AttendanceMethod.meet && !isMeetEnabled) return false;
      return true;
    }).toList();

    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // スタートグル
            ListTile(
              leading: Icon(
                isRegular ? Icons.star : Icons.star_border,
                color: Colors.orange,
              ),
              title: Text(isRegular ? 'スターを解除' : 'スターに登録'),
              subtitle: Text(isRegular ? 'この集会の常連から外す' : 'この集会の常連に追加'),
              onTap: () {
                ref.read(attendanceNotifierProvider.notifier).toggleRegular(memberId);
                Navigator.pop(context);
              },
            ),
            const Divider(),
            // 出席方法選択
            ...visibleMethods.map((method) {
              final isSelected = currentMethod == method;
              final label = ref.read(attendanceMethodLabelProvider(method));
              return ListTile(
                leading: Icon(method.icon, color: method.color),
                title: Text(label),
                trailing: isSelected ? const Icon(Icons.check, color: AppColors.success) : null,
                onTap: () {
                  ref.read(selectedAttendanceMapProvider.notifier).setAttendance(memberId, method);
                  ref.read(attendanceNotifierProvider.notifier).saveAttendance(
                    date: ref.read(selectedDateProvider),
                    meetingTypeId: ref.read(selectedMeetingTypeIdProvider)!,
                    attendanceMap: ref.read(selectedAttendanceMapProvider),
                  );
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _addGuest() {
    final record = ref.read(currentAttendanceRecordProvider).value;
    if (record != null) {
      _showGuestDialog(attendanceId: record.id);
    }
  }

  Widget _buildMemoSection() {
    final memo = ref.watch(attendanceMemoProvider);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor, width: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('メモ', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextFormField(
            controller: _memoController,
            decoration: const InputDecoration(
              hintText: '特記事項があれば入力してください',
              border: OutlineInputBorder(),
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            onChanged: (value) => ref.read(attendanceMemoProvider.notifier).state = value,
          ),
        ],
      ),
    );
  }

  Widget _buildOfferingInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      color: Theme.of(context).cardColor,
      child: Row(
        children: [
          const Text('献金:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 16),
          Expanded(
            child: TextFormField(
              controller: _offeringAmountController,
              decoration: const InputDecoration(
                hintText: '金額を入力',
                border: OutlineInputBorder(),
                isDense: true,
                suffixText: '円',
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
              keyboardType: TextInputType.number,
            ),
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
      ref.read(specialEventNameProvider.notifier).state = newName;
      
      // すでにDBに保存済みのレコードがある場合はメタデータを更新
      final record = ref.read(currentAttendanceRecordProvider).value;
      if (record != null) {
        await ref.read(attendanceNotifierProvider.notifier).updateMeetingMeta(
          record.id, 
          record.meetingTypeId, 
          newName.isNotEmpty ? newName : null
        );
      }
    }
  }

  void _editGuest(AttendanceGuest guest) {
    _showGuestDialog(attendanceId: guest.attendanceId, guest: guest);
  }

  Future<void> _deleteGuest(int guestId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ゲストの削除'),
        content: const Text('このゲスト情報を削除しますか？'),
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
      await ref.read(attendanceNotifierProvider.notifier).deleteGuest(guestId);
    }
  }

  Future<void> _showGuestDialog({required int attendanceId, AttendanceGuest? guest}) async {
    final nameController = TextEditingController(text: guest?.guestName ?? '');
    int adultMale = guest?.adultMaleCount ?? 0;
    int adultFemale = guest?.adultFemaleCount ?? 0;
    int childMale = guest?.childMaleCount ?? 0;
    int childFemale = guest?.childFemaleCount ?? 0;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(guest == null ? 'ゲストの追加' : 'ゲストの編集'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: '名前・ラベル',
                    hintText: '例：佐藤さん、〇〇さん友人',
                  ),
                  autofocus: guest == null,
                ),
                const SizedBox(height: 24),
                _buildGuestCounter('大人 男性', adultMale, (val) => setState(() => adultMale = val)),
                _buildGuestCounter('大人 女性', adultFemale, (val) => setState(() => adultFemale = val)),
                _buildGuestCounter('子供 男性', childMale, (val) => setState(() => childMale = val)),
                _buildGuestCounter('子供 女性', childFemale, (val) => setState(() => childFemale = val)),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty) return;
                
                final companion = AttendanceGuestsCompanion(
                  id: guest != null ? Value(guest.id) : const Value.absent(),
                  attendanceId: Value(attendanceId),
                  guestName: Value(nameController.text),
                  adultMaleCount: Value(adultMale),
                  adultFemaleCount: Value(adultFemale),
                  childMaleCount: Value(childMale),
                  childFemaleCount: Value(childFemale),
                );

                await ref.read(attendanceNotifierProvider.notifier).upsertGuest(companion);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuestCounter(String label, int value, ValueChanged<int> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          IconButton(
            onPressed: value > 0 ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          SizedBox(
            width: 30,
            child: Text(value.toString(), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          IconButton(
            onPressed: () => onChanged(value + 1),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );
  }

  Future<void> _saveAttendance() async {
    // 献金額をプロバイダーにセット
    final amountText = _offeringAmountController.text;
    if (amountText.isNotEmpty) {
      final amount = int.tryParse(amountText);
      ref.read(offeringAmountProvider.notifier).state = amount;
    } else {
      ref.read(offeringAmountProvider.notifier).state = null;
    }

    try {
      await ref.read(attendanceNotifierProvider.notifier).saveAttendance(
        date: ref.read(selectedDateProvider),
        meetingTypeId: ref.read(selectedMeetingTypeIdProvider)!,
        attendanceMap: ref.read(selectedAttendanceMapProvider),
        memo: ref.read(attendanceMemoProvider),
        specialEventName: ref.read(specialEventNameProvider),
        offeringAmount: ref.read(offeringAmountProvider),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('保存しました')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: $e')),
        );
      }
    }
  }

  void _showQuickEntryDialog() {
    // 簡易入力モードへ切り替える際、現在選択されているメンバーから初期値を計算してセット
    if (!ref.read(isSummaryOnlyProvider)) {
      final membersAsync = ref.read(allMembersProvider);
      final attendanceMap = ref.read(selectedAttendanceMapProvider);
      
      membersAsync.whenData((members) {
        final memberMap = {for (var m in members) m.id: m};
        int adult = 0;
        int child = 0;
        
        for (final entry in attendanceMap.entries) {
          final member = memberMap[entry.key];
          if (member?.ministryGroup == MinistryGroup.kodomo) {
            child++;
          } else {
            adult++;
          }
        }
        
        // ゲスト分も反映（もしあれば）
        // ※現時点ではゲスト追加ロジックが別なので、もしあればここでも集計
        
        ref.read(manualAdultCountProvider.notifier).state = adult;
        ref.read(manualChildCountProvider.notifier).state = child;
      });
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final adultCount = ref.watch(manualAdultCountProvider);
          final childCount = ref.watch(manualChildCountProvider);
          final total = adultCount + childCount;

          return AlertDialog(
            title: const Text('簡易入力モード'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('メンバーを特定せず、人数と献金額のみを記録します。入力後はメンバーをタップしても人数は変わりません。', 
                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 16),
                  _buildManualCounter('大人', adultCount, (v) {
                    ref.read(manualAdultCountProvider.notifier).state = v;
                    setDialogState(() {});
                  }),
                  const SizedBox(height: 12),
                  _buildManualCounter('子供', childCount, (v) {
                    ref.read(manualChildCountProvider.notifier).state = v;
                    setDialogState(() {});
                  }),
                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('合計人数', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('$total 名', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _offeringAmountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '献金額（任意）',
                      prefixText: '¥ ',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      ref.read(offeringAmountProvider.notifier).state = int.tryParse(value);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              if (ref.read(isSummaryOnlyProvider))
                TextButton(
                  onPressed: () async {
                    try {
                      ref.read(isSummaryOnlyProvider.notifier).state = false;
                      // 手動カウントもリセット
                      ref.read(manualAdultCountProvider.notifier).state = 0;
                      ref.read(manualChildCountProvider.notifier).state = 0;
                      
                      await ref.read(attendanceNotifierProvider.notifier).saveAttendance(
                        isSummaryOnly: false,
                      );
                      
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('簡易入力を解除しました。通常モードに戻ります。')),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('解除エラー: $e')),
                        );
                      }
                    }
                  },
                  child: const Text('解除して通常へ', style: TextStyle(color: Colors.red)),
                ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('キャンセル'),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    ref.read(isSummaryOnlyProvider.notifier).state = true;
                    await ref.read(attendanceNotifierProvider.notifier).saveAttendance(
                      isSummaryOnly: true,
                    );
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('簡易入力モードで記録しました。人数は固定されます。')),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('保存エラー: $e')),
                      );
                    }
                  }
                },
                child: const Text('記録する'),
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
          icon: const Icon(Icons.remove_circle_outline),
        ),
        SizedBox(
          width: 40,
          child: Text('$value', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        IconButton(
          onPressed: () => onChanged(value + 1),
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}

class _MemberButton extends StatelessWidget {
  final Member member;
  final bool isAttended;
  final bool isRegular;
  final AttendanceMethod? method;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _MemberButton({
    required this.member,
    required this.isAttended,
    required this.isRegular,
    this.method,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = isAttended ? (method?.color ?? AppColors.success) : theme.dividerColor;
    final bgColor = isAttended ? color : theme.cardColor;
    final textColor = isAttended ? Colors.white : theme.textTheme.bodyMedium?.color ?? AppColors.textSecondary;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(8),
      elevation: isAttended ? 2 : 0,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color, width: isAttended ? 0 : 1),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isRegular)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.star,
                    size: 14,
                    color: isAttended ? Colors.white.withOpacity(0.8) : Colors.orange,
                  ),
                ),
              Flexible(
                child: Text(
                  member.name,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: isAttended ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
