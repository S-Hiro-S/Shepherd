import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:intl/intl.dart';
import '../../../../theme/app_colors.dart';
import '../../../../providers/attendance_provider.dart';
import '../../../../providers/member_provider.dart';
import '../../../../providers/stats_provider.dart';
import '../../../../providers/meeting_type_provider.dart';
import '../../../../utils/dummy_data_generator.dart';
import '../../../../models/member_category.dart';
import '../../../../models/ministry_group.dart';

import '../../../../models/gender.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    return Scaffold(
      appBar: AppBar(
        title: const Text('統計'),
      ),
      body: SingleChildScrollView(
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
            
            // 月次集会報告を最上部に配置
            _buildMonthlyReportSection(context, ref),
            const SizedBox(height: 32),
            
            _buildSummarySection(ref),
            const SizedBox(height: 32),

            _buildBreakdownSection(context, ref),
            const SizedBox(height: 32),
            
            _buildAverageAttendanceSection(context, ref),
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
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _BreakdownCard(
                title: 'メンバー種別',
                content: categoryCountsAsync.when(
                  data: (counts) {
                    if (counts.isEmpty) return const Text('データなし');
                    return Column(
                      children: MemberCategory.values.map((category) {
                        final count = counts[category] ?? 0;
                        if (count == 0) return const SizedBox.shrink();
                        return _buildRow(category.label, count);
                      }).toList(),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const Text('エラー'),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _BreakdownCard(
                title: '所属グループ',
                content: groupCountsAsync.when(
                  data: (counts) {
                    if (counts.isEmpty) return const Text('データなし');
                    return Column(
                      children: MinistryGroup.values.map((group) {
                        final count = counts[group] ?? 0;
                        if (count == 0) return const SizedBox.shrink();
                        return _buildRow(group.label, count, color: group.color);
                      }).toList(),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const Text('エラー'),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _BreakdownCard(
                title: '性別内訳',
                content: ref.watch(memberCountsByGenderProvider).when(
                  data: (counts) {
                    if (counts.isEmpty) return const Text('データなし');
                    return Column(
                      children: Gender.values.map((gender) {
                        final count = counts[gender] ?? 0;
                        if (count == 0) return const SizedBox.shrink();
                        return _buildRow(gender.label, count);
                      }).toList(),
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
            
            // 月選択 UI (ボタン列)
            _buildMonthSelector(),
            const SizedBox(height: 16),
            
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: reportDataAsync.when(
                data: (weeks) {
                  if (weeks.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('データがありません')),
                    );
                  }

                  return Table(
                    columnWidths: const {
                      0: FixedColumnWidth(60), // 週
                      1: FlexColumnWidth(2),   // 集会名
                      2: FixedColumnWidth(60), // 日付
                      3: FixedColumnWidth(40), // 大人
                      4: FixedColumnWidth(40), // 子供
                      5: FixedColumnWidth(50), // 合計
                      6: FixedColumnWidth(70), // 献金
                      7: FlexColumnWidth(3),   // 備考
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
                          color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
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
                            // 集会名 (1行に収める)
                            TableCell(
                              verticalAlignment: TableCellVerticalAlignment.middle,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(item.meetingName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ),
                            // 日付 (中央寄せ・数字右詰め)
                            TableCell(
                              verticalAlignment: TableCellVerticalAlignment.middle,
                              child: Center(
                                child: Container(
                                  width: 50,
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Text('${item.date.month}/${item.date.day}'),
                                ),
                              ),
                            ),
                            _DataCell(item.adultCount.toString(), align: TextAlign.center),
                            _DataCell(item.childCount.toString(), align: TextAlign.center),
                            _DataCell(item.totalCount.toString(), align: TextAlign.center, isBold: true),
                            _DataCell(
                              item.offeringAmount != null ? NumberFormat('#,###').format(item.offeringAmount) : '-',
                              align: TextAlign.center,
                              fontSize: 12,
                            ),
                            _DataCell(item.note ?? '', fontSize: 12, color: Colors.grey),
                          ],
                        );
                      })),
                    ],
                  );
                },
                loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
                error: (e, _) => Padding(padding: const EdgeInsets.all(24), child: Center(child: Text('エラーが発生しました: $e'))),
              ),
            ),
          ],
        ),
      ),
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

  const _HeaderCell(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontSize: 12,
        ),
        textAlign: TextAlign.center,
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

  const _DataCell(
    this.text, {
    this.isBold = false,
    this.align = TextAlign.left,
    this.fontSize,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          fontSize: fontSize ?? 13,
          color: color,
        ),
        textAlign: align,
      ),
    );
  }
}

