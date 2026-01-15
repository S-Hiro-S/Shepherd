import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../providers/member_provider.dart';
import '../../../../providers/meeting_type_provider.dart';
import '../../../../providers/attendance_provider.dart';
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
        if (_offeringAmountController.text.isEmpty || _offeringAmountController.text != next.toString()) {
          _offeringAmountController.text = next.toString();
        }
      } else {
        // nullになったらクリア（ただし編集中に消えると困るか？ loadExistingAttendanceでnullがセットされるのは初期化時のみ）
        if (previous != null) { 
           _offeringAmountController.clear();
        }
      }
    });

    final specialEventName = ref.watch(specialEventNameProvider);
    final isSpecialEvent = specialEventName != null && specialEventName.isNotEmpty;
    
    final meetingName = meetingTypesAsync.whenOrNull(
      data: (types) => types.where((t) => t.id == widget.meetingTypeId).firstOrNull?.name,
    ) ?? '出席受付';
    
    // 特別集会の場合は特別集会名、通常集会の場合は集会種別名を表示
    final displayTitle = isSpecialEvent ? '特別集会：$specialEventName' : meetingName;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(displayTitle, style: const TextStyle(fontSize: 16)),
            Text(
              DateFormat('yyyy年M月d日(E)', 'ja').format(widget.date),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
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
        ],
      ),
      body: Column(
        children: [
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
          Expanded(
            child: membersAsync.when(
              data: (members) {
                final regularsAsync = ref.watch(meetingRegularsProvider);
                final regulars = regularsAsync.value ?? [];
                final filtered = _filterMembers(members, regulars);
                
                if (filtered.isEmpty) {
                  return Center(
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
                  );
                }
                
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth > 800 ? 4 : 3;
                    
                    return GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: 2.5,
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
            ),
          ),

          // ゲスト追加ボタン
          Container(
            padding: const EdgeInsets.all(12),
            color: Theme.of(context).cardColor,
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addGuest,
                icon: const Icon(Icons.person_add),
                label: const Text('ゲスト'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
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
      bottomNavigationBar: Container(
        color: Theme.of(context).cardColor,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildMemoSection(),
              const Divider(height: 1),
              _buildOfferingInput(),
            ],
          ),
        ),
      ),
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
    
    if (currentMethod != null) {
      // 出席解除
      mapNotifier.remove(memberId);
    } else {
      // 出席登録（デフォルト: 会堂）
      mapNotifier.setAttendance(memberId, AttendanceMethod.inPerson);
    }
    
    // 即時保存
    await notifier.saveAttendance();
  }

  void _showOptionsMenu(int memberId, AttendanceMethod? currentMethod, bool isRegular) {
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
            ...AttendanceMethod.values.map((method) {
              final isSelected = currentMethod == method;
              return ListTile(
                leading: Icon(method.icon, color: method.color),
                title: Text(method.label),
                trailing: isSelected ? const Icon(Icons.check, color: AppColors.success) : null,
                onTap: () {
                  ref.read(selectedAttendanceMapProvider.notifier).setAttendance(memberId, method);
                  ref.read(attendanceNotifierProvider.notifier).saveAttendance();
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
    // ゲスト追加機能（将来実装）
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ゲスト追加機能は今後実装予定です')),
    );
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
            initialValue: memo,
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
      await ref.read(attendanceNotifierProvider.notifier).saveAttendance();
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
