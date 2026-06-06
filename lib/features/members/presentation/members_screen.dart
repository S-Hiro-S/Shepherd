import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import '../../../../database/app_database.dart';
import '../../../../providers/member_provider.dart';
import '../../../../providers/attendance_provider.dart';
import '../../../../theme/app_colors.dart';
import '../../../../models/member_category.dart';
import '../../../../models/ministry_group.dart';
import '../../../../models/gender.dart';
import '../../../../services/photo_storage_service.dart';
import '../../../../services/member_csv_service.dart';
import 'widgets/member_card.dart';
import 'widgets/member_edit_dialog.dart';

class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key});

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedKana = '全部';
  String _categoryFilter = 'all'; // 'all', 'unset', or category name
  String _groupFilter = 'all'; // 'all', 'unset', or group name
  String _dataIssueFilter = 'all'; // 'all', 'missingGender', 'missingBirthDate', 'missingBirthYear'

  static const List<String> _kanaFilters = [
    '全部', 'あ', 'か', 'さ', 'た', 'な', 'は', 'ま', 'や', 'ら', 'わ'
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

  Future<void> _showAddMemberDialog() async {
    final memberNotifier = ref.read(memberNotifierProvider.notifier);
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const MemberEditDialog(),
    );

    if (result != null && mounted) {
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      try {
        // まずメンバーを追加して ID を取得
        final memberId = await memberNotifier.addMember(
          name: result['name'] as String,
          furigana: result['furigana'] as String?,
          phoneNumber: result['phoneNumber'] as String?,
          email: result['email'] as String?,
          address: result['address'] as String?,
          birthDate: result['birthDate'] as DateTime?,
          isBirthYearUnknown: result['isBirthYearUnknown'] as bool? ?? false,
          isBirthDayUnknown: result['isBirthDayUnknown'] as bool? ?? false,
          baptismDate: result['baptismDate'] as DateTime?,
          isBaptismYearUnknown: result['isBaptismYearUnknown'] as bool? ?? false,
          isBaptismDayUnknown: result['isBaptismDayUnknown'] as bool? ?? false,
          category: result['category'] as MemberCategory?,
          ministryGroup: result['ministryGroup'] as MinistryGroup?,
          favoriteHymn: result['favoriteHymn'] as String?,
          deathDate: result['deathDate'] as DateTime?,
          notes: result['notes'] as String?,
          gender: result['gender'] as Gender?,
          photoUrl: result['photoUrl'] as String?,
          isInSeparateList: result['isInSeparateList'] as bool? ?? false,
        );
        
        // 写真ファイルがあれば保存してメンバーを更新
        final selectedPhotoFile = result['selectedPhotoFile'] as File?;
        if (selectedPhotoFile != null && memberId != null) {
          final savedPath = await PhotoStorageService.savePhoto(selectedPhotoFile, memberId);
          if (savedPath != null) {
            await memberNotifier.updateMemberPhotoUrl(memberId, savedPath);
          }
        }
        
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('メンバーを追加しました')),
        );
      } catch (e) {
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('エラーが発生しました: $e')),
        );
      }
    }
  }

  Future<void> _showEditMemberDialog(Member member) async {
    final memberNotifier = ref.read(memberNotifierProvider.notifier);
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => MemberEditDialog(member: member),
    );

    if (result != null && mounted) {
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      try {
        // 写真ファイルがあれば保存
        String? photoUrl = result['photoUrl'] as String?;
        final selectedPhotoFile = result['selectedPhotoFile'] as File?;
        if (selectedPhotoFile != null) {
          final savedPath = await PhotoStorageService.savePhoto(selectedPhotoFile, member.id);
          if (savedPath != null) {
            photoUrl = savedPath;
          }
        }

        final updatedMember = member.copyWith(
          name: result['name'] as String,
          furigana: Value(result['furigana'] as String?),
          phoneNumber: Value(result['phoneNumber'] as String?),
          email: Value(result['email'] as String?),
          address: Value(result['address'] as String?),
          photoUrl: Value(photoUrl),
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
          isInSeparateList: result['isInSeparateList'] as bool? ?? false,
          updatedAt: DateTime.now(),
        );

        await memberNotifier.updateMember(updatedMember);

        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('メンバー情報を更新しました')),
        );
      } catch (e) {
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('エラーが発生しました: $e')),
        );
      }
    }
  }
  
  final _csvService = MemberCsvService();

  Future<void> _exportMembers() async {
    try {
      final members = await ref.read(allMembersProvider.future);
      final csv = _csvService.exportMembers(members);
      
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').substring(0, 19);
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'メンバーデータを保存',
        fileName: 'members_$timestamp.csv',
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null) {
        final file = File(result);
        final bytes = utf8.encode(csv);
        await file.writeAsBytes([0xEF, 0xBB, 0xBF, ...bytes]);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${members.length}件のメンバーをエクスポートしました')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: $e')),
        );
      }
    }
  }

  Future<void> _importMembers() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('インポート確認'),
        content: const Text('CSVファイルからメンバーを一括登録します。\n\n・1行目: ヘッダー\n・2行目: サンプル（無視）\n・3行目以降: データ\n\n同名のメンバーはスキップされます。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('ファイルを選択')),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final bytes = await file.readAsBytes();
        
        List<int> contentBytes = bytes.toList();
        if (contentBytes.length >= 3 && contentBytes[0] == 0xEF && contentBytes[1] == 0xBB && contentBytes[2] == 0xBF) {
          contentBytes = contentBytes.sublist(3);
        }
        final csvContent = utf8.decode(contentBytes, allowMalformed: true);

        final members = _csvService.parseMembers(csvContent);

        if (members.isEmpty) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('インポート可能なデータがありませんでした')),
            );
          }
          return;
        }

        final existingMembers = await ref.read(allMembersProvider.future);
        final existingNames = existingMembers.map((m) => m.name.trim()).toSet();

        final db = ref.read(databaseProvider);
        int successCount = 0;
        int skipCount = 0;
        
        for (final companion in members) {
          final name = companion.name.value?.trim() ?? '';
          if (existingNames.contains(name)) {
            skipCount++;
            continue;
          }
          try {
            await db.into(db.members).insert(companion);
            successCount++;
            existingNames.add(name);
          } catch (e) {
            // Error ignored
          }
        }

        ref.invalidate(allMembersProvider);
        ref.invalidate(totalMemberCountProvider);

        if (mounted) {
          String message = '$successCount件をインポートしました';
          if (skipCount > 0) {
            message += '（$skipCount件は既存のためスキップ）';
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エラー: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(allMembersProvider);
    final searchQuery = ref.watch(memberSearchQueryProvider);

    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            color: AppColors.surface,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'メンバーを検索...',
                      prefixIcon: Icon(PhosphorIconsRegular.magnifyingGlass),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onChanged: (value) {
                      ref.read(memberSearchQueryProvider.notifier).state = value;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: _showAddMemberDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('追加'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  tooltip: 'その他',
                  onSelected: (value) {
                    if (value == 'export') {
                      _exportMembers();
                    } else if (value == 'import') {
                      _importMembers();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'export',
                      child: ListTile(
                        leading: Icon(Icons.upload, color: Colors.green),
                        title: Text('エクスポート'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'import',
                      child: ListTile(
                        leading: Icon(Icons.download, color: Colors.orange),
                        title: Text('インポート'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const Divider(height: 1),
          
          // フィルターセクション
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: Theme.of(context).cardColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 五十音フィルター
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _kanaFilters.map((kana) {
                      final isSelected = _selectedKana == kana;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(
                            kana,
                            style: TextStyle(
                              fontSize: 13,
                              color: isSelected ? Colors.white : null,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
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
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _categoryFilter,
                        decoration: const InputDecoration(
                          labelText: 'メンバー種別',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: [
                          const DropdownMenuItem(value: 'all', child: Text('全て')),
                          const DropdownMenuItem(value: 'unset', child: Text('未設定')),
                          ...MemberCategory.values.map((c) => DropdownMenuItem(
                            value: c.name,
                            child: Text(c.label),
                          )),
                        ],
                        onChanged: (v) => setState(() => _categoryFilter = v ?? 'all'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _groupFilter,
                        decoration: const InputDecoration(
                          labelText: '区分',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: [
                          const DropdownMenuItem(value: 'all', child: Text('全て')),
                          const DropdownMenuItem(value: 'unset', child: Text('未設定')),
                          ...MinistryGroup.values.map((g) => DropdownMenuItem(
                            value: g.name,
                            child: Text(g.label),
                          )),
                        ],
                        onChanged: (v) => setState(() => _groupFilter = v ?? 'all'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _dataIssueFilter,
                        decoration: const InputDecoration(
                          labelText: 'データ不備',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('無し')),
                          DropdownMenuItem(value: 'missingGender', child: Text('性別未設定')),
                          DropdownMenuItem(value: 'missingBirthDate', child: Text('生年月日未設定')),
                          DropdownMenuItem(value: 'missingBirthYear', child: Text('生まれ年不明')),
                        ],
                        onChanged: (v) => setState(() => _dataIssueFilter = v ?? 'all'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const Divider(height: 1),
          
          // Body
          Expanded(
            child: membersAsync.when(
              data: (members) {
                // テキスト検索フィルター
                var filteredMembers = searchQuery.isEmpty
                    ? members
                    : members.where((m) => m.name.contains(searchQuery) || (m.furigana?.contains(searchQuery) ?? false)).toList();
                
                // 五十音フィルター
                if (_selectedKana != '全部') {
                  final range = _kanaRanges[_selectedKana] ?? [];
                  filteredMembers = filteredMembers.where((m) {
                    final furigana = m.furigana ?? '';
                    if (furigana.isEmpty) return false;
                    return range.any((char) => furigana.startsWith(char));
                  }).toList();
                }
                
                // カテゴリフィルター
                if (_categoryFilter == 'unset') {
                  filteredMembers = filteredMembers.where((m) => m.category == null).toList();
                } else if (_categoryFilter != 'all') {
                  final category = MemberCategory.values.firstWhere((c) => c.name == _categoryFilter);
                  filteredMembers = filteredMembers.where((m) => m.category == category).toList();
                }
                
                // グループフィルター
                if (_groupFilter == 'unset') {
                  filteredMembers = filteredMembers.where((m) => m.ministryGroup == null).toList();
                } else if (_groupFilter != 'all') {
                  final group = MinistryGroup.values.firstWhere((g) => g.name == _groupFilter);
                  filteredMembers = filteredMembers.where((m) => m.ministryGroup == group).toList();
                }
                
                // データ不備フィルター
                if (_dataIssueFilter == 'missingGender') {
                  filteredMembers = filteredMembers.where((m) => m.gender == null).toList();
                } else if (_dataIssueFilter == 'missingBirthDate') {
                  filteredMembers = filteredMembers.where((m) => m.birthDate == null).toList();
                } else if (_dataIssueFilter == 'missingBirthYear') {
                  filteredMembers = filteredMembers.where((m) => m.birthDate != null && m.isBirthYearUnknown).toList();
                }
                
                // ソート
                filteredMembers.sort((a, b) => (a.furigana ?? a.name).compareTo(b.furigana ?? b.name));

                if (filteredMembers.isEmpty) {
                  return const Center(child: Text('メンバーがいません'));
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    // Responsive Grid
                    // 幅に応じてカラム数を調整
                    int crossAxisCount = 1;
                    if (constraints.maxWidth > 1200) {
                      crossAxisCount = 4;
                    } else if (constraints.maxWidth > 900) {
                      crossAxisCount = 3;
                    } else if (constraints.maxWidth > 600) {
                      crossAxisCount = 2;
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.all(24),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: 1.6, // 少し高さを広げて余裕を持たせる
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: filteredMembers.length,
                      itemBuilder: (context, index) {
                        final member = filteredMembers[index];
                        return MemberCard(
                          member: member,
                          onTap: () => context.push('/members/${member.id}'),
                          onEdit: () => _showEditMemberDialog(member),
                          onToggleSeparateList: () async {
                            await ref.read(memberNotifierProvider.notifier).updateMember(
                              member.copyWith(isInSeparateList: !member.isInSeparateList)
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(member.isInSeparateList 
                                    ? '${member.name}さんを通常リストに戻しました' 
                                    : '${member.name}さんを別帳簿に移動しました'
                                  ),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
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
        ],
      ),
    );
  }
}
