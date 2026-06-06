import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' hide Column;
import '../../../../database/app_database.dart';
import '../../../../providers/member_provider.dart';
import '../../../../providers/member_detail_provider.dart';
import '../../../../theme/app_colors.dart';
import '../../../../models/member_category.dart';
import '../../../../models/ministry_group.dart';
import '../../../../models/gender.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../models/app_role.dart';
import '../../../../widgets/custom_date_picker_field.dart';
import 'widgets/member_edit_dialog.dart';
import '../../../../widgets/member_avatar.dart';
import '../../../../utils/date_utils.dart' as shepherd_utils;

// Sentinel value for "unset" option in popup menus
class _Unset { const _Unset(); }
const _unset = _Unset();

class MemberDetailScreen extends ConsumerWidget {
  final String memberIdStr;

  const MemberDetailScreen({super.key, required this.memberIdStr});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memberId = int.tryParse(memberIdStr);
    if (memberId == null) {
      return const Scaffold(body: Center(child: Text('Invalid Details')));
    }

    final appRole = ref.watch(authProvider);
    final isAdmin = appRole.isAdmin;
    final allMembersAsync = ref.watch(allMembersProvider);

    return allMembersAsync.when(
      data: (members) {
        final member = members.where((m) => m.id == memberId).firstOrNull;
        if (member == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('メンバー詳細')),
            body: const Center(child: Text('メンバーが見つかりません')),
          );
        }

        // 管理者: 4タブ (プロフ, 家族, 奉仕, ノート)
        // その他: 3タブ (プロフ, 家族, 奉仕)
        final tabCount = appRole.canViewSecretNotes ? 4 : 3;

        return DefaultTabController(
          length: tabCount,
          child: Scaffold(
            appBar: AppBar(
              title: Text(member.name),
              actions: [
                if (appRole.canEditAttendance && appRole.isAdmin) ...[
                  IconButton(
                    icon: const Icon(Icons.edit),
                    tooltip: '基本情報を編集',
                    onPressed: () => _editMember(context, ref, member),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'メニュー',
                    onSelected: (value) {
                      if (value == 'delete') {
                        _confirmDeleteMember(context, ref, member);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, color: Colors.red, size: 20),
                            SizedBox(width: 8),
                            Text('このメンバーを削除', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
              bottom: TabBar(
                isScrollable: true,
                tabs: [
                  const Tab(text: 'プロフィール', icon: Icon(Icons.person)),
                  const Tab(text: '家族', icon: Icon(Icons.family_restroom)),
                  const Tab(text: '奉仕履歴', icon: Icon(Icons.handshake)),
                  if (appRole.canViewSecretNotes) const Tab(text: '牧会ノート', icon: Icon(Icons.note)),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _ProfileTab(member: member),
                _FamilyTab(memberId: member.id),
                _MinistryTab(memberId: member.id),
                if (appRole.canViewSecretNotes) _PastoralLogTab(memberId: member.id),
              ],
            ),
          ),
        );
      },
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, st) => Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }

  Future<void> _editMember(BuildContext context, WidgetRef ref, Member member) async {
    final memberNotifier = ref.read(memberNotifierProvider.notifier);
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => MemberEditDialog(member: member),
    );

    if (result != null && context.mounted) {
      // Using context.mounted check correctly
      try {
        final updatedMember = member.copyWith(
          name: result['name'] as String,
          furigana: Value(result['furigana'] as String?),
          phoneNumber: Value(result['phoneNumber'] as String?),
          email: Value(result['email'] as String?),
          address: Value(result['address'] as String?),
          photoUrl: Value(result['photoUrl'] as String?),
          birthDate: Value(result['birthDate'] as DateTime?),
          isBirthYearUnknown: result['isBirthYearUnknown'] as bool? ?? false,
          isBirthDayUnknown: result['isBirthDayUnknown'] as bool? ?? false,
          baptismDate: Value(result['baptismDate'] as DateTime?),
          isBaptismYearUnknown: result['isBaptismYearUnknown'] as bool? ?? false,
          isBaptismDayUnknown: result['isBaptismDayUnknown'] as bool? ?? false,
          category: Value(result['category'] as MemberCategory?),
          ministryGroup: Value(result['ministryGroup'] as MinistryGroup?),
          favoriteHymn: Value(result['favoriteHymn'] as String?),
          deathDate: Value(result['deathDate'] as DateTime?),
          notes: Value(result['notes'] as String?),
          gender: Value(result['gender'] as Gender?),
          updatedAt: DateTime.now(),
        );

        await memberNotifier.updateMember(updatedMember);
        
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('更新しました')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('エラー: $e')),
          );
        }
      }
    }
  }

  Future<void> _confirmDeleteMember(BuildContext context, WidgetRef ref, Member member) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('メンバーの削除'),
        content: Text('「${member.name}」さんを削除してよろしいですか？\n\n※この操作によりメンバー一覧には表示されなくなりますが、過去の出席履歴などのデータは保持されます（論理削除）。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('削除する', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await ref.read(memberNotifierProvider.notifier).deactivateMember(member.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('メンバーを削除しました')),
          );
          context.pop(); // メンバー一覧に戻る
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('削除に失敗しました: $e')),
          );
        }
      }
    }
  }
}

Future<void> _updateMemberBasicInfo(BuildContext context, WidgetRef ref, Member member, {
  Value<MemberCategory?>? category,
  Value<Gender?>? gender,
  Value<MinistryGroup?>? ministryGroup,
}) async {
  final memberNotifier = ref.read(memberNotifierProvider.notifier);
  try {
    final updatedMember = member.copyWith(
      category: category ?? Value(member.category),
      gender: gender ?? Value(member.gender),
      ministryGroup: ministryGroup ?? Value(member.ministryGroup),
      updatedAt: DateTime.now(),
    );

    await memberNotifier.updateMember(updatedMember);
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('更新しました'), duration: Duration(seconds: 1)),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('エラー: $e')),
      );
    }
  }
}

Future<void> _showAddRoleDialog(BuildContext context, WidgetRef ref, int memberId) async {
  final nameController = TextEditingController();
  final notesController = TextEditingController();
  DateTime startDate = DateTime.now();
  DateTime? endDate;

  await showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('献身・奉仕履歴を追加'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: '職名・役割'),
              ),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(labelText: '備考'),
              ),
              const SizedBox(height: 16),
              CustomDatePickerField(
                labelText: '開始日',
                initialDate: startDate,
                onDateChanged: (date) => setState(() => startDate = date ?? DateTime.now()),
              ),
              const SizedBox(height: 16),
              CustomDatePickerField(
                labelText: '終了日 (任意)',
                initialDate: endDate,
                onDateChanged: (date) => setState(() => endDate = date),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final repository = ref.read(memberDetailRepositoryProvider);
                final now = DateTime.now();
                await repository.insertRole(MinistryRolesCompanion.insert(
                  memberId: memberId,
                  role: nameController.text.trim(),
                  startDate: startDate,
                  endDate: Value(endDate),
                  createdAt: now,
                  updatedAt: now,
                ));
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('追加'),
          ),
        ],
      ),
    ),
  );
}

Future<void> _showAddFamilyDialog(BuildContext context, WidgetRef ref, Member currentMember, List<Member> allMembers) async {
  final selectedMemberIds = <int>{};
  String relationship = '配偶者';
  final relationships = ['配偶者', '子', '親', '兄弟', '親族'];

  final otherMembers = allMembers.where((m) => m.id != currentMember.id).toList();
  String searchQuery = '';
  bool filterBySurname = false;

  // 名字を抽出（スペース区切りを想定）
  String extractSurname(String name) {
    final trimmed = name.trim();
    final spaceIndex = trimmed.indexOf(' ');
    final fullSpaceIndex = trimmed.indexOf('　');
    
    int splitIndex = -1;
    if (spaceIndex != -1 && fullSpaceIndex != -1) {
      splitIndex = spaceIndex < fullSpaceIndex ? spaceIndex : fullSpaceIndex;
    } else {
      splitIndex = spaceIndex != -1 ? spaceIndex : fullSpaceIndex;
    }

    if (splitIndex != -1) {
      return trimmed.substring(0, splitIndex).trim();
    }
    return trimmed;
  }

  final surname = extractSurname(currentMember.name);

  await showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        var filteredMembers = searchQuery.isEmpty
            ? otherMembers
            : otherMembers.where((m) => 
                m.name.contains(searchQuery) || 
                (m.furigana?.contains(searchQuery) ?? false)
              ).toList();

        if (filterBySurname && surname.isNotEmpty) {
          filteredMembers = filteredMembers.where((m) => m.name.startsWith(surname)).toList();
        }

        return AlertDialog(
          title: const Text('家族・親族を追加'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // メンバー選択
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '1. メンバーを選択 (${selectedMemberIds.length}人選択中)',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (surname.isNotEmpty)
                      FilterChip(
                        label: Text('名字が「$surname」', style: const TextStyle(fontSize: 11)),
                        selected: filterBySurname,
                        onSelected: (val) => setState(() => filterBySurname = val),
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  decoration: InputDecoration(
                    hintText: '名前で検索...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true,
                    filled: true,
                    fillColor: Colors.grey.withAlpha(25),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (val) => setState(() => searchQuery = val),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.withAlpha(50)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: filteredMembers.isEmpty
                      ? const Center(child: Text('候補がいません', style: TextStyle(color: Colors.grey, fontSize: 13)))
                      : ListView.separated(
                          itemCount: filteredMembers.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final m = filteredMembers[index];
                            final isSelected = selectedMemberIds.contains(m.id);
                            return ListTile(
                              dense: true,
                              title: Text(m.name, style: TextStyle(
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? AppColors.primary : null,
                              )),
                              subtitle: m.furigana != null ? Text(m.furigana!, style: const TextStyle(fontSize: 11)) : null,
                              selected: isSelected,
                              onTap: () => setState(() {
                                if (isSelected) {
                                  selectedMemberIds.remove(m.id);
                                } else {
                                  selectedMemberIds.add(m.id);
                                }
                              }),
                              trailing: isSelected 
                                ? const Icon(Icons.check_circle, color: AppColors.primary, size: 20) 
                                : const Icon(Icons.circle_outlined, color: Colors.grey, size: 20),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 16),
                // 関係性選択
                const Text('2. 関係を選択', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 0,
                  children: relationships.map((r) {
                    final isSelected = relationship == r;
                    return ChoiceChip(
                      label: Text(r, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : null)),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      onSelected: (val) {
                        if (val) setState(() => relationship = r);
                      },
                      showCheckmark: false,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: const Text('キャンセル', style: TextStyle(color: Colors.grey))
            ),
            ElevatedButton(
              onPressed: selectedMemberIds.isEmpty ? null : () async {
                final repository = ref.read(memberDetailRepositoryProvider);
                final now = DateTime.now();
                
                // 一括保存
                for (final id in selectedMemberIds) {
                  await repository.insertFamily(FamilyRelationshipsCompanion.insert(
                    fromMemberId: currentMember.id,
                    toMemberId: id,
                    relationship: relationship,
                    createdAt: now,
                    updatedAt: now,
                  ));
                }
                
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(selectedMemberIds.isEmpty 
                  ? '追加' 
                  : '${selectedMemberIds.length}人を追加'),
            ),
          ],
        );
      },
    ),
  );
}
Future<void> _showEditFamilyDialog(BuildContext context, WidgetRef ref, FamilyRelationship relationshipRecord, String memberName) async {
  String relationship = relationshipRecord.relationship;
  final relationships = ['配偶者', '子', '親', '兄弟', '親族'];

  await showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        return AlertDialog(
          title: Text('$memberName との関係を編集'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('関係を選択', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 0,
                children: relationships.map((r) {
                  final isSelected = relationship == r;
                  return ChoiceChip(
                    label: Text(r, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : null)),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    onSelected: (val) {
                      if (val) setState(() => relationship = r);
                    },
                    showCheckmark: false,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: const Text('キャンセル', style: TextStyle(color: Colors.grey))
            ),
            ElevatedButton(
              onPressed: () async {
                final repository = ref.read(memberDetailRepositoryProvider);
                await repository.updateFamilyRelationship(relationshipRecord.id, relationship);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('更新'),
            ),
          ],
        );
      },
    ),
  );
}

Future<void> _showAddLogDialog(BuildContext context, WidgetRef ref, int memberId) async {
  final contentController = TextEditingController();
  DateTime recordedAt = DateTime.now();

  await showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('牧会ノートを記入'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: contentController,
              decoration: const InputDecoration(hintText: '面談・訪問の記録など...'),
              maxLines: 5,
            ),
            const SizedBox(height: 16),
            CustomDatePickerField(
              labelText: '面談日',
              initialDate: recordedAt,
              onDateChanged: (date) => setState(() => recordedAt = date ?? DateTime.now()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
          ElevatedButton(
            onPressed: () async {
              if (contentController.text.isNotEmpty) {
                final repository = ref.read(memberDetailRepositoryProvider);
                final now = DateTime.now();
                await repository.insertLog(PastoralLogsCompanion.insert(
                  memberId: memberId,
                  content: contentController.text.trim(),
                  recordedAt: recordedAt,
                  createdAt: now,
                  updatedAt: now,
                ));
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    ),
  );
}

class _ProfileTab extends ConsumerWidget {
  final Member member;

  const _ProfileTab({required this.member});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormatter = DateFormat('yyyy/MM/dd');
    final milestonesAsync = ref.watch(memberMilestonesProvider(member.id));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MemberAvatar(
                photoUrl: member.photoUrl,
                name: member.name,
                radius: 40,
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (member.furigana != null)
                      Text(member.furigana!, style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        PopupMenuButton<Object>(
                          tooltip: '種別を変更',
                          onSelected: (value) {
                            final cat = value is _Unset ? null : value as MemberCategory?;
                            _updateMemberBasicInfo(context, ref, member, category: Value(cat));
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem<Object>(value: _unset, child: Text('未設定')),
                            const PopupMenuDivider(),
                            ...MemberCategory.values.map((c) => PopupMenuItem<Object>(value: c, child: Text(c.label))),
                          ],
                          child: Chip(
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(member.category?.label ?? '種別未設定'),
                                const SizedBox(width: 4),
                                const Icon(Icons.arrow_drop_down, size: 18),
                              ],
                            ),
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),

                        PopupMenuButton<Object>(
                          tooltip: '性別を変更',
                          onSelected: (value) {
                            final g = value is _Unset ? null : value as Gender?;
                            _updateMemberBasicInfo(context, ref, member, gender: Value(g));
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem<Object>(value: _unset, child: Text('未設定')),
                            const PopupMenuDivider(),
                            ...Gender.values.map((g) => PopupMenuItem<Object>(value: g, child: Text(g.label))),
                          ],
                          child: Chip(
                            avatar: member.gender != null ? Icon(
                              member.gender == Gender.male ? Icons.male : (member.gender == Gender.female ? Icons.female : Icons.transgender),
                              size: 16,
                              color: member.gender == Gender.male ? Colors.blue : (member.gender == Gender.female ? Colors.pink : Colors.purple),
                            ) : const Icon(Icons.people_outline, size: 16),
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(member.gender?.label ?? '性別未設定'),
                                const SizedBox(width: 4),
                                const Icon(Icons.arrow_drop_down, size: 18),
                              ],
                            ),
                            backgroundColor: member.gender != null 
                              ? (member.gender == Gender.male ? Colors.blue : (member.gender == Gender.female ? Colors.pink : Colors.purple)).withAlpha(25)
                              : null,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),

                        PopupMenuButton<Object>(
                          tooltip: '区分を変更',
                          onSelected: (value) {
                            final g = value is _Unset ? null : value as MinistryGroup?;
                            _updateMemberBasicInfo(context, ref, member, ministryGroup: Value(g));
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem<Object>(value: _unset, child: Text('未設定')),
                            const PopupMenuDivider(),
                            ...MinistryGroup.values.map((g) => PopupMenuItem<Object>(value: g, child: Text(g.label))),
                          ],
                          child: Chip(
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(member.ministryGroup?.label ?? '区分未設定'),
                                const SizedBox(width: 4),
                                const Icon(Icons.arrow_drop_down, size: 18),
                              ],
                            ),
                            backgroundColor: member.ministryGroup?.color.withAlpha(50),
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),

                        if (member.deathDate != null)
                          Chip(
                            label: Text(member.birthDate != null
                                ? '召天: ${DateFormat('yyyy/MM/dd').format(member.deathDate!)} (${shepherd_utils.DateUtils.calculateAge(member.birthDate!, member.deathDate!)}歳没)'
                                : '召天: ${DateFormat('yyyy/MM/dd').format(member.deathDate!)}'),
                            backgroundColor: Colors.grey.shade300,
                          ),
                      ],
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 32),
          
          _SectionHeader(title: '基本情報'),
          _InfoRow(
            icon: Icons.cake, 
            label: '誕生日', 
            value: member.birthDate != null 
                ? (() {
                    final isUnknown = member.isBirthDayUnknown;
                    final birthStr = isUnknown
                        ? shepherd_utils.DateUtils.formatWithJapaneseEraYearOnly(member.birthDate!)
                        : shepherd_utils.DateUtils.formatWithJapaneseEra(member.birthDate!);
                    final currentAge = shepherd_utils.DateUtils.calculateAge(member.birthDate!, DateTime.now());
                    if (member.deathDate != null) {
                      final deathAge = shepherd_utils.DateUtils.calculateAge(member.birthDate!, member.deathDate!);
                      return '$birthStr (召天時 $deathAge歳 / 生きていれば $currentAge歳)';
                    } else {
                      return '$birthStr (現在 $currentAge歳)';
                    }
                  })()
                : '未登録'
          ),
          _InfoRow(
            icon: Icons.water_drop, 
            label: '受洗日', 
            value: member.baptismDate != null 
                ? (() {
                    final isUnknown = member.isBaptismDayUnknown;
                    final baptismStr = isUnknown
                        ? shepherd_utils.DateUtils.formatWithJapaneseEraYearOnly(member.baptismDate!)
                        : shepherd_utils.DateUtils.formatWithJapaneseEra(member.baptismDate!);
                    return member.birthDate != null 
                        ? '$baptismStr (受洗時 ${shepherd_utils.DateUtils.calculateAge(member.birthDate!, member.baptismDate!)}歳)'
                        : baptismStr;
                  })()
                : '未登録'
          ),
          _InfoRow(
            icon: Icons.login, 
            label: '入会・転入日', 
            value: member.joinedAt != null 
                ? shepherd_utils.DateUtils.formatWithJapaneseEra(member.joinedAt!) 
                : '未登録'
          ),
          if (member.deathDate != null)
            _InfoRow(
              icon: Icons.church, 
              label: '召天日', 
              value: member.birthDate != null
                  ? '${shepherd_utils.DateUtils.formatWithJapaneseEra(member.deathDate!)} (召天時 ${shepherd_utils.DateUtils.calculateAge(member.birthDate!, member.deathDate!)}歳)'
                  : shepherd_utils.DateUtils.formatWithJapaneseEra(member.deathDate!)
            ),
          if (member.favoriteHymn != null)
            _InfoRow(icon: Icons.music_note, label: '好きな讃美歌', value: member.favoriteHymn!),
          
          const SizedBox(height: 24),
          
          _SectionHeader(title: '連絡先'),
          _InfoRow(icon: Icons.phone, label: '電話番号', value: member.phoneNumber, onTap: member.phoneNumber != null ? () => launchUrl(Uri.parse('tel:${member.phoneNumber}')) : null),
          _InfoRow(icon: Icons.email, label: 'Email', value: member.email, onTap: member.email != null ? () => launchUrl(Uri.parse('mailto:${member.email}')) : null),
          _InfoRow(icon: Icons.location_on, label: '住所', value: member.address),

          const SizedBox(height: 24),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SectionHeader(title: '歩みの記録 (タイムライン)'),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, color: AppColors.primary),
                onPressed: () => _showAddMilestoneDialog(context, ref, member.id),
              ),
            ],
          ),
          milestonesAsync.when(
            data: (milestones) {
              // Combine milestones with Birth/Baptism/Death
              final List<_TimelineData> events = [];
              final birth = member.birthDate;
              
              if (birth != null) {
                events.add(_TimelineData(
                  date: birth,
                  title: '誕生',
                  icon: Icons.cake,
                  sortPriority: 0, // 誕生は常に最初
                  isYearUnknown: member.isBirthYearUnknown ?? false,
                  isDayUnknown: member.isBirthDayUnknown,
                ));
              }
              if (member.baptismDate != null) {
                final String ageStr = birth != null && member.baptismDate!.isAfter(birth)
                    ? ' (${shepherd_utils.DateUtils.calculateAge(birth, member.baptismDate!)}歳)'
                    : '';
                events.add(_TimelineData(
                  date: member.baptismDate!,
                  title: '受洗$ageStr',
                  icon: Icons.water_drop,
                  isYearUnknown: member.isBaptismYearUnknown ?? false,
                  isDayUnknown: member.isBaptismDayUnknown,
                ));
              }
              if (member.joinedAt != null) {
                final String ageStr = birth != null && member.joinedAt!.isAfter(birth)
                    ? ' (${shepherd_utils.DateUtils.calculateAge(birth, member.joinedAt!)}歳)'
                    : '';
                events.add(_TimelineData(
                  date: member.joinedAt!,
                  title: '入会・転入$ageStr',
                  icon: Icons.login
                ));
              }
              if (member.deathDate != null) {
                final String ageStr = birth != null && member.deathDate!.isAfter(birth)
                    ? ' (召天時 ${shepherd_utils.DateUtils.calculateAge(birth, member.deathDate!)}歳)'
                    : '';
                events.add(_TimelineData(
                  date: member.deathDate!,
                  title: '召天$ageStr',
                  icon: Icons.church,
                  sortPriority: 999, // 召天は常に最後
                ));
              }
              
              for (var m in milestones) {
                final String ageStr = birth != null && m.date.isAfter(birth)
                    ? ' (${shepherd_utils.DateUtils.calculateAge(birth, m.date)}歳)'
                    : '';
                events.add(_TimelineData(
                  date: m.date, 
                  title: '${m.title}$ageStr', 
                  description: m.description, 
                  icon: Icons.event, 
                  id: m.id
                ));
              }
              
              // ソート: まず優先度、次に日付
              events.sort((a, b) {
                if (a.sortPriority != b.sortPriority) {
                  return a.sortPriority.compareTo(b.sortPriority);
                }
                return a.date.compareTo(b.date);
              });

              if (events.isEmpty) return const Text('記録がありません');

              return Column(
                children: events.map((e) => _TimelineItem(data: e, onDelete: e.id != null ? () => _confirmDeleteMilestone(context, ref, e.id!) : null)).toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Text('エラー: $e'),
          ),

          const SizedBox(height: 24),
          
          _SectionHeader(title: '備考'),
          Text(member.notes ?? 'なし'),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Future<void> _showAddMilestoneDialog(BuildContext context, WidgetRef ref, int memberId) async {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    DateTime date = DateTime.now();

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('ライフイベントを追加'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleController, decoration: const InputDecoration(labelText: 'イベント名 (例: 結婚, 転入)')),
                TextField(controller: descController, decoration: const InputDecoration(labelText: '詳細 (任意)')),
                CustomDatePickerField(
                  labelText: '日付',
                  initialDate: date,
                  onDateChanged: (newDate) => setState(() => date = newDate ?? DateTime.now()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('キャンセル')),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isNotEmpty) {
                  final repository = ref.read(memberDetailRepositoryProvider);
                  final now = DateTime.now();
                  await repository.insertMilestone(MemberMilestonesCompanion.insert(
                    memberId: memberId,
                    title: titleController.text.trim(),
                    date: date, // Assuming 'date' is the correct variable, not 'selectedDate' as in the diff example.
                    description: Value(descController.text.isNotEmpty ? descController.text : null),
                    createdAt: now,
                    updatedAt: now,
                  ));
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('追加'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteMilestone(BuildContext context, WidgetRef ref, int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('確認'),
        content: const Text('この記録を削除しますか？'),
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
      final repository = ref.read(memberDetailRepositoryProvider);
      await repository.deleteMilestone(id);
    }
  }
}

class _TimelineData {
  final DateTime date;
  final String title;
  final String? description;
  final IconData icon;
  final int? id; // Only for database milestones
  final int sortPriority; // 0=誕生(最初), 999=召天(最後), 1=その他(日付順)
  final bool isYearUnknown; // 年不明の場合
  final bool isDayUnknown; // 月日不明の場合
  _TimelineData({
    required this.date,
    required this.title,
    this.description,
    required this.icon,
    this.id,
    this.sortPriority = 1,
    this.isYearUnknown = false,
    this.isDayUnknown = false,
  });
}

class _TimelineItem extends StatelessWidget {
  final _TimelineData data;
  final VoidCallback? onDelete;
  const _TimelineItem({required this.data, this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Icon(data.icon, size: 20, color: AppColors.primary),
              Container(width: 2, height: 40, color: AppColors.outline),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      data.isDayUnknown
                          ? shepherd_utils.DateUtils.formatWithJapaneseEraYearOnly(data.date)
                          : shepherd_utils.DateUtils.formatWithJapaneseEra(data.date), 
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)
                    ),
                    if (onDelete != null)
                      IconButton(icon: const Icon(Icons.close, size: 14), onPressed: onDelete),
                  ],
                ),
                Text(data.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                if (data.description != null)
                  Text(data.description!, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
        const Divider(),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback? onTap;

  const _InfoRow({required this.icon, required this.label, this.value, this.onTap});

  @override
  Widget build(BuildContext context) {
    if (value == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: 16),
            SizedBox(width: 120, child: Text(label, style: const TextStyle(color: AppColors.textSecondary))),
            Expanded(child: Text(value!, style: TextStyle(color: onTap != null ? AppColors.primary : AppColors.textPrimary, decoration: onTap != null ? TextDecoration.underline : null))),
          ],
        ),
      ),
    );
  }
}

// Reuse these placeholders for now or implement if simple
class _MinistryTab extends ConsumerWidget {
  final int memberId;
  const _MinistryTab({required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rolesAsync = ref.watch(ministryRolesProvider(memberId));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddRoleDialog(context, ref, memberId),
        icon: const Icon(Icons.add),
        label: const Text('履歴を追加'),
      ),
      body: rolesAsync.when(
        data: (roles) {
          if (roles.isEmpty) {
            return const Center(child: Text('奉仕履歴がありません'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: roles.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final role = roles[index];
              final dateRange = role.endDate != null
                  ? '${DateFormat('yyyy/MM/dd').format(role.startDate)} 〜 ${DateFormat('yyyy/MM/dd').format(role.endDate!)}'
                  : '${DateFormat('yyyy/MM/dd').format(role.startDate)} 〜 (継続中)';

              return ListTile(
                leading: const Icon(Icons.handshake_outlined),
                title: Text(role.role, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(dateRange),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _confirmDeleteRole(context, ref, role.id),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('エラー: $e')),
      ),
    );
  }

  Future<void> _confirmDeleteRole(BuildContext context, WidgetRef ref, int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('確認'),
        content: const Text('この履歴を削除しますか？'),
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
      final repository = ref.read(memberDetailRepositoryProvider);
      await repository.deleteRole(id);
    }
  }
}

class _FamilyTab extends ConsumerWidget {
  final int memberId;
  const _FamilyTab({required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final relationshipsAsync = ref.watch(familyRelationshipsProvider(memberId));
    final allMembersAsync = ref.watch(allMembersProvider);

    return relationshipsAsync.when(
      data: (rels) {
        return allMembersAsync.when(
          data: (members) {
            final currentMember = members.where((m) => m.id == memberId).firstOrNull;
            return Scaffold(
              floatingActionButton: currentMember != null
                  ? FloatingActionButton.extended(
                      onPressed: () => _showAddFamilyDialog(context, ref, currentMember, members),
                      icon: const Icon(Icons.add),
                      label: const Text('家族を追加'),
                    )
                  : null,
              body: rels.isEmpty
                  ? const Center(child: Text('家族情報の登録がありません'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: rels.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final rel = rels[index];
                        final isFromMe = rel.fromMemberId == memberId;
                        final displayMemberId = isFromMe ? rel.toMemberId : rel.fromMemberId;
                        final toMember = members.where((m) => m.id == displayMemberId).firstOrNull;

                        // 関係性の表示を視点に合わせて変換（親子関係など）
                        String displayRelationship = rel.relationship;
                        if (!isFromMe) {
                          if (displayRelationship == '子') {
                            displayRelationship = '親';
                          } else if (displayRelationship == '親') {
                            displayRelationship = '子';
                          }
                        }

                        return ListTile(
                          leading: const CircleAvatar(child: Icon(Icons.person)),
                          title: Text(toMember?.name ?? '不明なメンバー', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(displayRelationship),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (toMember != null)
                                IconButton(
                                  icon: const Icon(Icons.arrow_forward_ios, size: 16),
                                  onPressed: () => context.push('/members/${toMember.id}'),
                                ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                                onPressed: () => _showEditFamilyDialog(context, ref, rel, toMember?.name ?? '不明'),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () => _confirmDeleteRelationship(context, ref, rel.id),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(child: Text('エラー: $e')),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('エラー: $e')),
    );
  }

  Future<void> _confirmDeleteRelationship(BuildContext context, WidgetRef ref, int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('確認'),
        content: const Text('この家族情報を削除しますか？'),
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
      final repository = ref.read(memberDetailRepositoryProvider);
      await repository.deleteFamily(id);
    }
  }
}

class _PastoralLogTab extends ConsumerWidget {
  final int memberId;
  const _PastoralLogTab({required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(pastoralLogsProvider(memberId));

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddLogDialog(context, ref, memberId),
        icon: const Icon(Icons.edit_note),
        label: const Text('ノートを記入'),
      ),
      body: logsAsync.when(
        data: (logs) {
          if (logs.isEmpty) {
            return const Center(child: Text('牧会ノートがありません'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: logs.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final log = logs[index];
              return Card(
                elevation: 0,
                color: AppColors.surface,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('yyyy/MM/dd HH:mm').format(log.recordedAt),
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Text(log.content),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('エラー: $e')),
      ),
    );
  }
}
