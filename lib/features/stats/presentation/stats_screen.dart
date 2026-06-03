import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import '../../../../services/attendance_analytics_service.dart';
import '../../../../theme/app_colors.dart';
import '../../../../providers/attendance_provider.dart';
import '../../../../providers/member_provider.dart';
import '../../../../providers/stats_provider.dart';
import '../../../../providers/meeting_type_provider.dart';
import '../../../../providers/settings_provider.dart';
import '../../../../utils/dummy_data_generator.dart';
import '../../../../models/member_category.dart';
import '../../../../models/ministry_group.dart';

import '../../../../models/gender.dart';
import '../../../../models/monthly_report_item.dart';
import '../../attendance/presentation/widgets/attendance_detail_sheet.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;
  bool _isMatrixView = false; // Default to list view

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('統計'),
          bottom: const TabBar(
            tabs: [
              Tab(text: '基本統計'),
              Tab(text: '詳細分析'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // タブ1: 基本統計 (従来のダッシュボード)
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '統計ダッシュボード',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // 出席方法フィルター
                  _buildMethodFilters(context, ref),
                  const SizedBox(height: 24),
                  
                  // 月次集会報告を最上部に配置
                  _buildMonthlyReportSection(context, ref),
                  const SizedBox(height: 32),
                  
                  // 【新機能】出席推移トレンド
                  _buildAttendanceTrendSection(context, ref),
                  const SizedBox(height: 32),
                  
                  _buildSummarySection(ref),
                  const SizedBox(height: 32),
      
                  _buildAverageAttendanceSection(context, ref),
                  const SizedBox(height: 32),
      
                  _buildBreakdownSection(context, ref),
                ],
              ),
            ),
            // タブ2: 詳細分析
            _buildDetailedAnalyticsTab(context, ref),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodFilters(BuildContext context, WidgetRef ref) {
    final inPerson = ref.watch(statsFilterInPersonProvider);
    final youtube = ref.watch(statsFilterYoutubeProvider);
    final meet = ref.watch(statsFilterMeetProvider);

    final inPersonLabel = ref.watch(inPersonLabelProvider);
    final youtubeLabel = ref.watch(youtubeLabelProvider);
    final meetLabel = ref.watch(meetLabelProvider);

    final isYoutubeEnabled = ref.watch(isYoutubeEnabledProvider);
    final isMeetEnabled = ref.watch(isMeetEnabledProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Text(
              '集計対象：',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            FilterChip(
              avatar: Icon(PhosphorIconsFill.church, size: 16, color: inPerson ? Colors.white : Colors.grey),
              label: Text(inPersonLabel),
              selected: inPerson,
              showCheckmark: false,
              onSelected: (selected) {
                ref.read(statsFilterInPersonProvider.notifier).state = selected;
              },
            ),
            if (isYoutubeEnabled) ...[
              const SizedBox(width: 8),
              FilterChip(
                avatar: Icon(PhosphorIconsFill.youtubeLogo, size: 16, color: youtube ? Colors.white : Colors.grey),
                label: Text(youtubeLabel),
                selected: youtube,
                showCheckmark: false,
                onSelected: (selected) {
                  ref.read(statsFilterYoutubeProvider.notifier).state = selected;
                },
              ),
            ],
            if (isMeetEnabled) ...[
              const SizedBox(width: 8),
              FilterChip(
                avatar: Icon(PhosphorIconsFill.videoCamera, size: 16, color: meet ? Colors.white : Colors.grey),
                label: Text(meetLabel),
                selected: meet,
                showCheckmark: false,
                onSelected: (selected) {
                  ref.read(statsFilterMeetProvider.notifier).state = selected;
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSummarySection(WidgetRef ref) {
    final totalMembersAsync = ref.watch(totalMemberCountProvider);
    final thisWeekTotalAsync = ref.watch(thisWeekTotalAttendanceProvider);

    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            title: '総メンバー数',
            value: totalMembersAsync.when(
              data: (count) => '$count名',
              loading: () => '-',
              error: (_, __) => 'Error',
            ),
            icon: PhosphorIconsRegular.users,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _SummaryCard(
            title: '今週の出席',
            value: thisWeekTotalAsync.when(
              data: (count) => '$count名',
              loading: () => '-',
              error: (_, __) => 'Error',
            ),
            icon: PhosphorIconsRegular.calendarCheck,
            color: AppColors.accent,
          ),
        ),
      ],
    );
  }

  Widget _buildBreakdownSection(BuildContext context, WidgetRef ref) {
    final categoryCountsAsync = ref.watch(memberCountsByCategoryProvider);
    final groupCountsAsync = ref.watch(memberCountsByGroupProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'メンバー構成',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: 280,
              child: _BreakdownCard(
                title: 'メンバー種別',
                content: categoryCountsAsync.when(
                  data: (counts) {
                    if (counts.isEmpty) return const Text('データなし');
                    return Column(
                      children: [
                        ...MemberCategory.values.map((category) {
                          final count = counts[category] ?? 0;
                          if (count == 0) return const SizedBox.shrink();
                          return _buildRow(category.label, count);
                        }),
                        if (counts[null] != null)
                          _buildRow('未設定', counts[null]!),
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const Text('エラー'),
                ),
              ),
            ),
            SizedBox(
              width: 280,
              child: _BreakdownCard(
                title: '所属グループ',
                content: groupCountsAsync.when(
                  data: (counts) {
                    if (counts.isEmpty) return const Text('データなし');
                    return Column(
                      children: [
                        ...MinistryGroup.values.map((group) {
                          final count = counts[group] ?? 0;
                          if (count == 0) return const SizedBox.shrink();
                          return _buildRow(group.label, count, color: group.color);
                        }),
                        if (counts[null] != null)
                          _buildRow('未設定', counts[null]!),
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const Text('エラー'),
                ),
              ),
            ),
            SizedBox(
              width: 280,
              child: _BreakdownCard(
                title: '性別内訳',
                content: ref.watch(memberCountsByGenderProvider).when(
                  data: (counts) {
                    if (counts.isEmpty) return const Text('データなし');
                    return Column(
                      children: [
                        ...Gender.values.map((gender) {
                          final count = counts[gender] ?? 0;
                          if (count == 0) return const SizedBox.shrink();
                          return _buildRow(gender.label, count);
                        }),
                        if (counts[null] != null)
                          _buildRow('未設定', counts[null]!),
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const Text('エラー'),
                ),
              ),
            ),
            SizedBox(
              width: 280,
              child: _BreakdownCard(
                title: '年代別内訳',
                content: ref.watch(memberCountsByGenerationProvider).when(
                  data: (counts) {
                    if (counts.isEmpty) return const Text('データなし');
                    final keys = [
                      '10代未満', '10代', '20代', '30代', '40代', '50代', '60代', '70代', '80代以上', '未設定'
                    ];
                    final visibleRows = keys.map((key) {
                      final count = counts[key] ?? 0;
                      if (count == 0) return const SizedBox.shrink();
                      return _buildRow(key, count);
                    }).where((w) => w is! SizedBox).toList();

                    if (visibleRows.isEmpty) return const Text('データなし');
                    return Column(children: visibleRows);
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const Text('エラー'),
                ),
              ),
            ),
            SizedBox(
              width: 280,
              child: _BreakdownCard(
                title: '別帳簿内訳',
                content: ref.watch(separateListMemberCountsByCategoryProvider).when(
                  data: (counts) {
                    if (counts.isEmpty) return const Text('データなし');
                    final total = counts.values.fold(0, (a, b) => a + b);
                    if (total == 0) return const Text('データなし');
                    
                    return Column(
                      children: [
                        ...MemberCategory.values.map((category) {
                          final count = counts[category] ?? 0;
                          if (count == 0) return const SizedBox.shrink();
                          return _buildRow(category.label, count);
                        }),
                        if (counts[null] != null)
                          _buildRow('未設定', counts[null]!),
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const Text('エラー'),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMonthlyReportSection(BuildContext context, WidgetRef ref) {
    // 選択された年月（0の場合は全期間だが、monthlyReportProviderの対応待ち。
    // 現状はmonth=0が渡されるとデータ取得側でどうなるか要確認。
    // 一旦month=0の場合は「全期間」として扱う（リポジトリ側で0なら全検索にする修正が必要）。
    final reportDataAsync = ref.watch(monthlyReportProvider((year: _selectedYear, month: _selectedMonth)));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '月別集会報告',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // 年選択は右上に残す
                DropdownButton<int>(
                  value: _selectedYear,
                  items: List.generate(5, (index) {
                    final year = DateTime.now().year - 2 + index;
                    return DropdownMenuItem(value: year, child: Text('$year年'));
                  }),
                  onChanged: (value) {
                    if (value != null) setState(() => _selectedYear = value);
                  },
                  underline: const SizedBox(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // View Toggle & Month Selector
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ViewToggleIcon(
                        icon: PhosphorIconsRegular.listBullets,
                        isSelected: !_isMatrixView,
                        onTap: () => setState(() => _isMatrixView = false),
                        tooltip: 'リスト表示',
                      ),
                      Container(width: 1, height: 24, color: Theme.of(context).dividerColor),
                      _ViewToggleIcon(
                        icon: PhosphorIconsRegular.table,
                        isSelected: _isMatrixView,
                        onTap: () => setState(() => _isMatrixView = true),
                        tooltip: '表形式',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: _buildMonthSelector()),
              ],
            ),
            const SizedBox(height: 16),
            
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              clipBehavior: Clip.antiAlias,
              child: _isMatrixView
                  ? _buildMatrixTable(ref)
                  : reportDataAsync.when(
                data: (weeks) {
                  if (weeks.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('データがありません')),
                    );
                  }

                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 800),
                      child: Table(
                        columnWidths: const {
                          0: FixedColumnWidth(80),  // 週
                          1: FlexColumnWidth(3),    // 集会名
                          2: FixedColumnWidth(70),  // 日付
                          3: FixedColumnWidth(60),  // 大人
                          4: FixedColumnWidth(60),  // 子供
                          5: FixedColumnWidth(90),  // 合計
                          6: FixedColumnWidth(90),  // 献金
                          7: FlexColumnWidth(4),    // 備考
                        },
                        border: TableBorder(
                          horizontalInside: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
                          verticalInside: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
                          bottom: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
                        ),
                        children: [
                          // ヘッダー行
                          TableRow(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                            ),
                            children: const [
                              _HeaderCell('週'),
                              _HeaderCell('集会名'),
                              _HeaderCell('日付'),
                              _HeaderCell('大人'),
                              _HeaderCell('子供'),
                              _HeaderCell('合計'),
                              _HeaderCell('献金'),
                              _HeaderCell('備考'),
                            ],
                          ),
                          // データ行
                          ...weeks.expand((week) => week.items.asMap().entries.map((entry) {
                            final index = entry.key;
                            final item = entry.value;
                            final isFirstInWeek = index == 0;
    
                            return TableRow(
                              children: [
                                // 週
                                TableCell(
                                  verticalAlignment: TableCellVerticalAlignment.middle,
                                  child: isFirstInWeek 
                                    ? Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text('第${week.weekNumber}週', 
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                          textAlign: TextAlign.center,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                                ),
                                // 集会名
                                TableCell(
                                  verticalAlignment: TableCellVerticalAlignment.middle,
                                  child: InkWell(
                                    onTap: () => _showAttendanceDetail(
                                      context, 
                                      item.attendanceId, 
                                      item.meetingName, 
                                      item.date, 
                                      item.meetingTypeId, 
                                      item.isSpecialEvent ? item.meetingName.replaceAll('特別集会：', '') : null
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(item.meetingName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ),
                                // 日付 (中央寄せ・数字右詰め)
                                TableCell(
                                  verticalAlignment: TableCellVerticalAlignment.middle,
                                  child: InkWell(
                                    onTap: () => _showDateEditDialog(context, ref, item.attendanceId, item.date),
                                    child: Center(
                                      child: Container(
                                        width: 50,
                                        alignment: Alignment.centerRight,
                                        padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                                        child: Text('${item.date.month}/${item.date.day}'),
                                      ),
                                    ),
                                  ),
                                ),
                                _DataCell(item.adultCount.toString(), align: TextAlign.right),
                                _DataCell(item.childCount.toString(), align: TextAlign.right),
                                _DataCell(
                                  item.childCount > 0 
                                    ? '${item.totalCount}(${item.childCount})' 
                                    : item.totalCount.toString(), 
                                  align: TextAlign.right, 
                                  isBold: true,
                                  onTap: () => _showAttendanceDetail(
                                    context, 
                                    item.attendanceId, 
                                    item.meetingName, 
                                    item.date, 
                                    item.meetingTypeId, 
                                    item.isSpecialEvent ? item.meetingName.replaceAll('特別集会：', '') : null
                                  ),
                                ),
                                _DataCell(
                                  item.offeringAmount != null ? NumberFormat('#,###').format(item.offeringAmount) : '-',
                                  align: TextAlign.right,
                                  fontSize: 12,
                                  onTap: () => _showOfferingEditDialog(context, ref, item.attendanceId, item.offeringAmount),
                                ),
                                _DataCell(
                                  item.note ?? '', 
                                  fontSize: 12, 
                                  color: Colors.grey,
                                  onTap: () => _showMemoEditDialog(context, ref, item.attendanceId, item.note ?? ''),
                                ),
                              ],
                            );
                          })),
                        ],
                      ),
                    ),
                  );
                },
                loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
                error: (e, _) => Padding(padding: const EdgeInsets.all(24), child: Center(child: Text('エラーが発生しました: $e'))),
              ),
            ),
            
            // 特別集会セクション
            _buildSpecialEventsTable(ref),
          ],
        ),
      ),
    );
  }

  Widget _buildMatrixTable(WidgetRef ref) {
    final matrixDataAsync = ref.watch(monthlyMatrixReportProvider((year: _selectedYear, month: _selectedMonth)));

    return matrixDataAsync.when(
      data: (data) {
        if (data.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('データがありません')),
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 600),
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(
                Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              ),
              columns: const [
                DataColumn(label: Text('集会名', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('1週', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
                DataColumn(label: Text('2週', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
                DataColumn(label: Text('3週', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
                DataColumn(label: Text('4週', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
                DataColumn(label: Text('5週', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
                DataColumn(label: Text('平均', style: TextStyle(fontWeight: FontWeight.bold)), numeric: true),
              ],
              rows: data.map((item) {
                return DataRow(
                  cells: [
                    DataCell(Text(item.meetingName, style: const TextStyle(fontWeight: FontWeight.bold))),
                    ...List.generate(5, (index) {
                      final weekNum = index + 1;
                      final reportItem = item.weeklyItems[weekNum];
                      return DataCell(
                        Text(
                          reportItem != null 
                            ? (reportItem.childCount > 0 ? '${reportItem.totalCount}(${reportItem.childCount})' : '${reportItem.totalCount}') 
                            : '-', 
                          style: TextStyle(color: reportItem == null ? Colors.grey : null),
                          softWrap: false,
                        ),
                        onTap: reportItem != null ? () => _showAttendanceDetail(
                          context, 
                          reportItem.attendanceId, 
                          reportItem.meetingName, 
                          reportItem.date, 
                          reportItem.meetingTypeId, 
                          reportItem.isSpecialEvent ? reportItem.meetingName.replaceAll('特別集会：', '') : null
                        ) : null,
                      );
                    }),
                    DataCell(Text(item.average.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold))),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      },
      loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
      error: (e, _) => Padding(padding: const EdgeInsets.all(24), child: Center(child: Text('エラー: $e'))),
    );
  }
  
  Widget _buildSpecialEventsTable(WidgetRef ref) {
    final specialEventsAsync = ref.watch(monthlySpecialEventsReportProvider((year: _selectedYear, month: _selectedMonth)));
    
    return specialEventsAsync.when(
      data: (events) {
        if (events.isEmpty) return const SizedBox.shrink();
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                '特別集会',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 720),
                  child: Table(
                    columnWidths: const {
                      0: FlexColumnWidth(3),    // 行事内容
                      1: FixedColumnWidth(70),  // 日付
                      2: FixedColumnWidth(60),  // 大人
                      3: FixedColumnWidth(60),  // 子供
                      4: FixedColumnWidth(90),  // 合計
                      5: FixedColumnWidth(90),  // 献金
                      6: FlexColumnWidth(4),    // 備考
                    },
                    border: TableBorder(
                      horizontalInside: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
                      verticalInside: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
                      bottom: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
                    ),
                    children: [
                      // ヘッダー行
                      TableRow(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        children: const [
                          _HeaderCell('行事内容'),
                          _HeaderCell('日付'),
                          _HeaderCell('大人'),
                          _HeaderCell('子供'),
                          _HeaderCell('合計'),
                          _HeaderCell('献金'),
                          _HeaderCell('備考'),
                        ],
                      ),
                      // データ行
                      ...events.map((event) {
                        final cleanName = event.meetingName.replaceFirst('特別集会：', '');
                        return TableRow(
                          children: [
                            // 行事内容
                            TableCell(
                              verticalAlignment: TableCellVerticalAlignment.middle,
                              child: InkWell(
                                onTap: () => _showAttendanceDetail(
                                  context,
                                  event.attendanceId,
                                  event.meetingName,
                                  event.date,
                                  event.meetingTypeId,
                                  cleanName,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(cleanName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                            // 日付
                            TableCell(
                              verticalAlignment: TableCellVerticalAlignment.middle,
                              child: InkWell(
                                onTap: () => _showDateEditDialog(context, ref, event.attendanceId, event.date),
                                child: Center(
                                  child: Container(
                                    width: 50,
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                                    child: Text('${event.date.month}/${event.date.day}'),
                                  ),
                                ),
                              ),
                            ),
                            _DataCell(event.adultCount.toString(), align: TextAlign.right),
                            _DataCell(event.childCount.toString(), align: TextAlign.right),
                            _DataCell(
                              event.childCount > 0 
                                ? '${event.totalCount}(${event.childCount})' 
                                : event.totalCount.toString(),
                              align: TextAlign.right,
                              isBold: true,
                              onTap: () => _showAttendanceDetail(
                                context,
                                event.attendanceId,
                                event.meetingName,
                                event.date,
                                event.meetingTypeId,
                                cleanName,
                              ),
                            ),
                            _DataCell(
                              event.offeringAmount != null ? NumberFormat('#,###').format(event.offeringAmount) : '-',
                              align: TextAlign.right,
                              fontSize: 12,
                              onTap: () => _showOfferingEditDialog(context, ref, event.attendanceId, event.offeringAmount),
                            ),
                            _DataCell(
                              event.note ?? '',
                              fontSize: 12,
                              color: Colors.grey,
                              onTap: () => _showMemoEditDialog(context, ref, event.attendanceId, event.note ?? ''),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(), // メインテーブルと同時に読み込まれるため、ローディングは非表示
      error: (_, __) => const SizedBox.shrink(),
    );
  }


  Widget _buildMonthSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // 1~12月のボタン
          ...List.generate(12, (index) {
            final month = index + 1;
            final isSelected = _selectedMonth == month;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text('$month月'),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) setState(() => _selectedMonth = month);
                },
              ),
            );
          }),
          // 全期間ボタン (month = 0)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('全期間'),
              selected: _selectedMonth == 0,
              onSelected: (selected) {
                if (selected) setState(() => _selectedMonth = 0);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceTrendSection(BuildContext context, WidgetRef ref) {
    final trendAsync = ref.watch(attendanceTrendProvider((year: _selectedYear, month: _selectedMonth)));
    final meetingTypesAsync = ref.watch(activeMeetingTypesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '出力推移トレンド',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 300,
          padding: const EdgeInsets.fromLTRB(16, 32, 32, 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: trendAsync.when(
            data: (trend) {
              if (trend.isEmpty) {
                return const Center(child: Text('表示するデータがありません'));
              }

              return meetingTypesAsync.when(
                data: (types) {
                  final lineBars = types.map((type) {
                    final spots = trend.asMap().entries.map((entry) {
                      final val = entry.value.attendanceByMeetingType[type.id] ?? 0.0;
                      return FlSpot(entry.key.toDouble(), val);
                    }).where((spot) => spot.y > 0 || _selectedMonth == 0).toList();

                    if (spots.isEmpty) return null;

                    return LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Color(int.parse((type.color ?? '#9E9E9E').replaceAll('#', '0xFF'))),
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Color(int.parse((type.color ?? '#9E9E9E').replaceAll('#', '0xFF'))).withValues(alpha: 0.1),
                      ),
                    );
                  }).whereType<LineChartBarData>().toList();

                  if (lineBars.isEmpty) {
                    return const Center(child: Text('この期間の出席データはありません'));
                  }

                  return LineChart(
                    LineChartData(
                      lineBarsData: lineBars,
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1, // インデックスごとに1つだけラベルを表示
                            getTitlesWidget: (val, meta) {
                              final index = val.toInt();
                              if (index >= 0 && index < trend.length) {
                                // 第1週, 第2週 ... などのラベル
                                final label = trend[index].label;
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    label,
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                );
                              }
                              return const SizedBox();
                            },
                            reservedSize: 28,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 35,
                            getTitlesWidget: (val, meta) => Text(
                              val.toInt().toString(),
                              style: const TextStyle(fontSize: 10),
                            ),
                          ),
                        ),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 10,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: Theme.of(context).dividerColor,
                          strokeWidth: 0.5,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipItems: (touchedSpots) {
                            return touchedSpots.map((spot) {
                              final type = types[spot.barIndex];
                              return LineTooltipItem(
                                '${type.name}: ${spot.y.toInt()}名',
                                const TextStyle(color: Colors.white, fontSize: 12),
                              );
                            }).toList();
                          },
                        ),
                      ),
                    ),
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
        // 凡例
        const SizedBox(height: 12),
        meetingTypesAsync.when(
          data: (types) => Wrap(
            spacing: 16,
            runSpacing: 8,
            children: types.map((type) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Color(int.parse((type.color ?? '#9E9E9E').replaceAll('#', '0xFF'))),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(type.name, style: const TextStyle(fontSize: 12)),
              ],
            )).toList(),
          ),
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildRow(String label, int count, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                if (color != null) ...[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    label, 
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('$count名', style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildAverageAttendanceSection(BuildContext context, WidgetRef ref) {
    final averagesAsync = ref.watch(averageAttendanceProvider);
    final meetingTypesAsync = ref.watch(activeMeetingTypesProvider);
    final periodMonths = ref.watch(statsPeriodMonthsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '平均出席数 (集会別)',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            DropdownButton<int>(
              value: periodMonths,
              underline: const SizedBox(),
              items: const [
                DropdownMenuItem(value: 1, child: Text('過去1ヶ月')),
                DropdownMenuItem(value: 3, child: Text('過去3ヶ月')),
                DropdownMenuItem(value: 6, child: Text('過去6ヶ月')),
                DropdownMenuItem(value: 12, child: Text('過去1年')),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref.read(statsPeriodMonthsProvider.notifier).state = value;
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: averagesAsync.when(
            data: (averages) {
              return meetingTypesAsync.when(
                data: (types) {
                  if (averages.isEmpty) return const Center(child: Text('データがありません'));
                  
                  // Filter types that have data or keep all? Keep all active types.
                  final data = types.map((type) {
                    return _MeetingAverageData(
                      type.name,
                      averages[type.id] ?? 0.0,
                      Color(int.parse((type.color ?? '#9E9E9E').replaceAll('#', '0xFF'))),
                    );
                  }).toList();

                  return AspectRatio(
                    aspectRatio: 1.7,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: (data.map((d) => d.value).fold(0.0, (p, c) => p > c ? p : c) + 5),
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              return BarTooltipItem(
                                '${data[groupIndex].name}\n',
                                const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                children: <TextSpan>[
                                  TextSpan(
                                    text: rod.toY.toStringAsFixed(1),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index >= 0 && index < data.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Transform.rotate(
                                      angle: -0.2,
                                      child: Text(
                                        data[index].name,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  );
                                }
                                return const SizedBox();
                              },
                              reservedSize: 40,
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false), // Hide left titles for cleaner look
                          ),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: data.asMap().entries.map((entry) {
                          final index = entry.key;
                          final item = entry.value;
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: item.value,
                                color: item.color,
                                width: 20,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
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
    );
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
        builder: (context, scrollController) => AttendanceDetailSheet(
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

  void _showMemoEditDialog(BuildContext context, WidgetRef ref, int recordId, String currentMemo) {
    final controller = TextEditingController(text: currentMemo);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('備考の編集'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: '備考を入力',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await ref.read(attendanceNotifierProvider.notifier).updateAttendanceMemo(recordId, controller.text);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('備考を更新しました')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('エラー: $e')),
                    );
                  }
                }
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
  }

  void _showOfferingEditDialog(BuildContext context, WidgetRef ref, int recordId, int? currentAmount) {
    final controller = TextEditingController(text: currentAmount?.toString() ?? '');
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('献金額の編集'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: '金額（円）を入力',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  final text = controller.text.trim();
                  final amount = text.isEmpty ? null : int.tryParse(text);
                  await ref.read(attendanceNotifierProvider.notifier).updateAttendanceOffering(recordId, amount);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('献金額を更新しました')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('エラー: $e')),
                    );
                  }
                }
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
  }

  void _showDateEditDialog(BuildContext context, WidgetRef ref, int recordId, DateTime currentDate) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: DateTime(currentDate.year - 5),
      lastDate: DateTime(currentDate.year + 5),
    );
    if (pickedDate != null && pickedDate != currentDate) {
      try {
        await ref.read(attendanceNotifierProvider.notifier).updateAttendanceDate(recordId, pickedDate);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('日付を更新しました')),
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

  // --- 詳細分析タブ UI とエクスポート機能 ---

  Widget _buildDetailedAnalyticsTab(BuildContext context, WidgetRef ref) {
    final targetMonth = DateTime(_selectedYear, _selectedMonth);
    final analyticsAsync = ref.watch(monthlyAnalyticsProvider(targetMonth));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '礼拝出席 詳細分析',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              // エクスポートボタン
              analyticsAsync.when(
                data: (statsList) => statsList.isNotEmpty
                    ? ElevatedButton.icon(
                        icon: const Icon(Icons.download),
                        label: const Text('エクスポート'),
                        onPressed: () => _showExportDialog(context, statsList),
                      )
                    : const SizedBox.shrink(),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // 月選択コントロール
          _buildDetailedMonthSelector(context),
          const SizedBox(height: 24),

          analyticsAsync.when(
            data: (statsList) {
              if (statsList.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(48),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(PhosphorIconsRegular.chartLine, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text(
                            '選択された年月の主日礼拝データがありません。',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // サマリーカード
                  _buildAnalyticsSummaryCards(statsList),
                  const SizedBox(height: 24),
                  
                  // 出席方法（会堂 vs リモート）の推移
                  _buildInPersonVsRemoteChart(statsList),
                  const SizedBox(height: 24),

                  // 2カラムレイアウト（男女比円グラフ、年齢層棒グラフ）
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth > 800) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildGenderPieChart(statsList)),
                            const SizedBox(width: 24),
                            Expanded(child: _buildGenerationBarChart(statsList)),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            _buildGenderPieChart(statsList),
                            const SizedBox(height: 24),
                            _buildGenerationBarChart(statsList),
                          ],
                        );
                      }
                    },
                  ),
                ],
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(48),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (e, stack) => Center(
              child: Padding(
                padding: const EdgeInsets.all(48),
                child: Text('エラーが発生しました: $e'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedMonthSelector(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () {
                setState(() {
                  if (_selectedMonth == 1) {
                    _selectedMonth = 12;
                    _selectedYear--;
                  } else {
                    _selectedMonth--;
                  }
                });
              },
            ),
            Text(
              '$_selectedYear年 $_selectedMonth月',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () {
                setState(() {
                  if (_selectedMonth == 12) {
                    _selectedMonth = 1;
                    _selectedYear++;
                  } else {
                    _selectedMonth++;
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showExportDialog(BuildContext context, List<DailyAttendanceStats> statsList) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('データのエクスポート'),
          content: const Text('出力するファイル形式を選択してください。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル'),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.table_chart),
              label: const Text('CSV形式'),
              onPressed: () {
                Navigator.pop(context);
                _exportData(statsList, 'csv');
              },
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.code),
              label: const Text('JSON形式'),
              onPressed: () {
                Navigator.pop(context);
                _exportData(statsList, 'json');
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _exportData(List<DailyAttendanceStats> statsList, String format) async {
    final String fileName = 'shepherd_analytics_${_selectedYear}_${_selectedMonth.toString().padLeft(2, '0')}.$format';
    String fileContent = '';
    
    if (format == 'json') {
      final jsonList = statsList.map((s) => s.toJson()).toList();
      fileContent = const JsonEncoder.withIndent('  ').convert(jsonList);
    } else {
      // CSV
      final sb = StringBuffer();
      // ヘッダー
      sb.writeln('日付,集会名,特別行事名,備考,献金額,会堂出席数,リモート出席数,合計出席数,男性数,女性数,性別不明数,10代未満,10代,20代,30代,40代,50代,60代,70代,80代以上,年齢未設定');
      for (final stats in statsList) {
        final fields = [
          stats.date.toIso8601String().substring(0, 10),
          stats.meetingName,
          stats.specialEventName ?? '',
          stats.notes ?? '',
          stats.offeringAmount.toString(),
          stats.inPersonCount.toString(),
          stats.remoteCount.toString(),
          stats.totalCount.toString(),
          stats.maleCount.toString(),
          stats.femaleCount.toString(),
          stats.genderUnknownCount.toString(),
          stats.generationStats['10代未満']?.toString() ?? '0',
          stats.generationStats['10代']?.toString() ?? '0',
          stats.generationStats['20代']?.toString() ?? '0',
          stats.generationStats['30代']?.toString() ?? '0',
          stats.generationStats['40代']?.toString() ?? '0',
          stats.generationStats['50代']?.toString() ?? '0',
          stats.generationStats['60代']?.toString() ?? '0',
          stats.generationStats['70代']?.toString() ?? '0',
          stats.generationStats['80代以上']?.toString() ?? '0',
          stats.generationStats['未設定']?.toString() ?? '0',
        ];
        sb.writeln(fields.map(escapeCsvValue).join(','));
      }
      fileContent = sb.toString();
    }

    try {
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'エクスポートファイルの保存先を選択してください',
        fileName: fileName,
        type: FileType.custom,
        allowedExtensions: [format],
      );

      if (result != null) {
        final file = File(result);
        await file.writeAsString(fileContent);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('ファイルを保存しました: ${file.path}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('エクスポートエラー: $e')),
        );
      }
    }
  }

  String escapeCsvValue(String? value) {
    if (value == null) return '';
    if (value.contains(',') || value.contains('"') || value.contains('\n') || value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  Widget _buildAnalyticsSummaryCards(List<DailyAttendanceStats> statsList) {
    final count = statsList.length;
    final totalInPerson = statsList.fold(0, (sum, item) => sum + item.inPersonCount);
    final totalRemote = statsList.fold(0, (sum, item) => sum + item.remoteCount);
    final total = totalInPerson + totalRemote;

    final avgInPerson = count > 0 ? totalInPerson / count : 0.0;
    final avgRemote = count > 0 ? totalRemote / count : 0.0;
    final avgTotal = count > 0 ? total / count : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double cardWidth = (constraints.maxWidth - 48) / 4;
        
        // 横幅が十分にある場合はRow、狭い場合は2x2または縦並び
        if (constraints.maxWidth > 600) {
          return Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  title: '礼拝回数',
                  value: '$count回',
                  icon: PhosphorIconsRegular.calendar,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _SummaryCard(
                  title: '平均会堂出席',
                  value: '${avgInPerson.toStringAsFixed(1)}人',
                  icon: PhosphorIconsRegular.church,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _SummaryCard(
                  title: '平均リモート',
                  value: '${avgRemote.toStringAsFixed(1)}人',
                  icon: PhosphorIconsRegular.youtubeLogo,
                  color: Colors.red,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _SummaryCard(
                  title: '平均総出席',
                  value: '${avgTotal.toStringAsFixed(1)}人',
                  icon: PhosphorIconsRegular.usersThree,
                  color: Colors.purple,
                ),
              ),
            ],
          );
        } else {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: '礼拝回数',
                      value: '$count回',
                      icon: PhosphorIconsRegular.calendar,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _SummaryCard(
                      title: '平均会堂出席',
                      value: '${avgInPerson.toStringAsFixed(1)}人',
                      icon: PhosphorIconsRegular.church,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: '平均リモート',
                      value: '${avgRemote.toStringAsFixed(1)}人',
                      icon: PhosphorIconsRegular.youtubeLogo,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _SummaryCard(
                      title: '平均総出席',
                      value: '${avgTotal.toStringAsFixed(1)}人',
                      icon: PhosphorIconsRegular.usersThree,
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
            ],
          );
        }
      }
    );
  }

  Widget _buildInPersonVsRemoteChart(List<DailyAttendanceStats> statsList) {
    final lineBars = [
      LineChartBarData(
        spots: statsList.asMap().entries.map((entry) {
          return FlSpot(entry.key.toDouble(), entry.value.inPersonCount.toDouble());
        }).toList(),
        isCurved: true,
        color: Colors.green,
        barWidth: 3,
        isStrokeCapRound: true,
        dotData: const FlDotData(show: true),
        belowBarData: BarAreaData(
          show: true,
          color: Colors.green.withValues(alpha: 0.1),
        ),
      ),
      LineChartBarData(
        spots: statsList.asMap().entries.map((entry) {
          return FlSpot(entry.key.toDouble(), entry.value.remoteCount.toDouble());
        }).toList(),
        isCurved: true,
        color: Colors.red,
        barWidth: 3,
        isStrokeCapRound: true,
        dotData: const FlDotData(show: true),
        belowBarData: BarAreaData(
          show: true,
          color: Colors.red.withValues(alpha: 0.1),
        ),
      ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '出席形態の推移 (会堂 vs リモート)',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  lineBarsData: lineBars,
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (val, meta) {
                          final index = val.toInt();
                          if (index >= 0 && index < statsList.length) {
                            final date = statsList[index].date;
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                '${date.month}/${date.day}',
                                style: const TextStyle(fontSize: 10),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                        reservedSize: 28,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 35,
                        getTitlesWidget: (val, meta) => Text(
                          val.toInt().toString(),
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 10,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Theme.of(context).dividerColor,
                      strokeWidth: 0.5,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          final label = spot.barIndex == 0 ? '会堂' : 'リモート';
                          return LineTooltipItem(
                            '$label: ${spot.y.toInt()}人',
                            const TextStyle(color: Colors.white, fontSize: 12),
                          );
                        }).toList();
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem('会堂出席', Colors.green),
                const SizedBox(width: 24),
                _buildLegendItem('リモート出席', Colors.red),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildGenderPieChart(List<DailyAttendanceStats> statsList) {
    final male = statsList.fold(0, (sum, item) => sum + item.maleCount);
    final female = statsList.fold(0, (sum, item) => sum + item.femaleCount);
    final unknown = statsList.fold(0, (sum, item) => sum + item.genderUnknownCount);
    final total = male + female + unknown;

    final hasData = total > 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '男女比率 (月間累計)',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            if (!hasData)
              const SizedBox(
                height: 200,
                child: Center(child: Text('データがありません')),
              )
            else ...[
              SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                    sections: [
                      if (male > 0)
                        PieChartSectionData(
                          color: Colors.blue,
                          value: male.toDouble(),
                          title: '${(male / total * 100).toStringAsFixed(1)}%',
                          radius: 50,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      if (female > 0)
                        PieChartSectionData(
                          color: Colors.pink,
                          value: female.toDouble(),
                          title: '${(female / total * 100).toStringAsFixed(1)}%',
                          radius: 50,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      if (unknown > 0)
                        PieChartSectionData(
                          color: Colors.grey,
                          value: unknown.toDouble(),
                          title: '${(unknown / total * 100).toStringAsFixed(1)}%',
                          radius: 50,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Column(
                children: [
                  _buildDetailedRow('男性', male, total, Colors.blue),
                  _buildDetailedRow('女性', female, total, Colors.pink),
                  _buildDetailedRow('未設定/不明', unknown, total, Colors.grey),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedRow(String label, int count, int total, Color color) {
    final percentage = total > 0 ? (count / total * 100).toStringAsFixed(1) : '0.0';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          Text('$count人 ($percentage%)', style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildGenerationBarChart(List<DailyAttendanceStats> statsList) {
    final keys = [
      '10代未満', '10代', '20代', '30代', '40代', '50代', '60代', '70代', '80代以上', '未設定'
    ];
    final Map<String, int> totalGenerations = {for (var k in keys) k: 0};

    for (final stats in statsList) {
      for (final entry in stats.generationStats.entries) {
        if (totalGenerations.containsKey(entry.key)) {
          totalGenerations[entry.key] = totalGenerations[entry.key]! + entry.value;
        }
      }
    }

    final data = keys.map((key) => MapEntry(key, totalGenerations[key] ?? 0)).toList();
    final maxVal = data.map((e) => e.value).fold(0, (max, v) => v > max ? v : max);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '年齢層構成 (月間累計)',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            if (maxVal == 0)
              const SizedBox(
                height: 250,
                child: Center(child: Text('データがありません')),
              )
            else ...[
              SizedBox(
                height: 250,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: (maxVal + 2).toDouble(),
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          return BarTooltipItem(
                            '${data[groupIndex].key}\n${rod.toY.toInt()}人',
                            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index >= 0 && index < data.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Transform.rotate(
                                  angle: -0.3,
                                  child: Text(
                                    data[index].key,
                                    style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              );
                            }
                            return const SizedBox();
                          },
                          reservedSize: 35,
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          getTitlesWidget: (val, meta) => Text(
                            val.toInt().toString(),
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: Theme.of(context).dividerColor,
                        strokeWidth: 0.5,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: data.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: item.value.toDouble(),
                            color: Colors.teal,
                            width: 16,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MeetingAverageData {
  final String name;
  final double value;
  final Color color;

  _MeetingAverageData(this.name, this.value, this.color);
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  final String title;
  final Widget content;

  const _BreakdownCard({
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          content,
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String label;
  final TextAlign align;

  const _HeaderCell(this.label, {this.align = TextAlign.center});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 12,
        ),
        textAlign: align,
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  final String text;
  final bool isBold;
  final TextAlign align;
  final double? fontSize;
  final Color? color;
  final VoidCallback? onTap;

  const _DataCell(
    this.text, {
    this.isBold = false,
    this.align = TextAlign.left,
    this.fontSize,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Align(
        alignment: align == TextAlign.right 
            ? Alignment.centerRight 
            : (align == TextAlign.center ? Alignment.center : Alignment.centerLeft),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: fontSize ?? 13,
              color: color,
            ),
            textAlign: align,
            softWrap: false,
          ),
        ),
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        child: content,
      );
    }
    return content;
  }
}

class _ViewToggleIcon extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final String tooltip;

  const _ViewToggleIcon({
    super.key,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isSelected ? theme.colorScheme.primary : theme.disabledColor;
    
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }
}

