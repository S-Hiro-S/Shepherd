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
import '../../../../database/app_database.dart';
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
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            tooltip: 'ダミーデータ生成 (Debug)',
            onPressed: () async {
               final db = ref.read(databaseProvider);
               final generator = DummyDataGenerator(db);
               await generator.generateInBatches();
               ref.invalidate(totalMemberCountProvider);
               ref.invalidate(thisWeekTotalAttendanceProvider);
               ref.invalidate(recentAttendanceRecordsProvider);
               ref.invalidate(memberCountsByCategoryProvider);
               ref.invalidate(memberCountsByGroupProvider);
               ref.invalidate(averageAttendanceProvider);
               
               if (context.mounted) {
                 ScaffoldMessenger.of(context).showSnackBar(
                   const SnackBar(content: Text('ダミーデータを生成しました')),
                 );
               }
            },
          ),
        ],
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
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 24),
            
            _buildSummarySection(ref),
            const SizedBox(height: 32),

            _buildBreakdownSection(context, ref),
            const SizedBox(height: 32),
            
            _buildMonthlyReportSection(context, ref),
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
    final monthlyStatsAsync = ref.watch(monthlyStatsProvider((year: _selectedYear, month: _selectedMonth)));
    final meetingTypesAsync = ref.watch(activeMeetingTypesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '月別レポート',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              children: [
                DropdownButton<int>(
                  value: _selectedYear,
                  items: List.generate(5, (i) => DateTime.now().year - i).map((y) {
                    return DropdownMenuItem(value: y, child: Text('${y}年'));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedYear = val);
                  },
                ),
                const SizedBox(width: 8),
                DropdownButton<int>(
                  value: _selectedMonth,
                  items: List.generate(12, (i) => i + 1).map((m) {
                    return DropdownMenuItem(value: m, child: Text('${m}月'));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedMonth = val);
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outline),
          ),
          child: monthlyStatsAsync.when(
            data: (stats) {
              return meetingTypesAsync.when(
                data: (types) {
                  if (stats.isEmpty) return const Center(child: Text('データがありません'));
                  return DataTable(
                    columnSpacing: 24,
                    columns: const [
                      DataColumn(label: Text('集会名')),
                      DataColumn(label: Text('回数')),
                      DataColumn(label: Text('合計人数')),
                      DataColumn(label: Text('平均人数')),
                    ],
                    rows: types.map((type) {
                      final s = stats[type.id];
                      return DataRow(cells: [
                        DataCell(Text(type.name)),
                        DataCell(Text(s?['count']?.toString() ?? '0')),
                        DataCell(Text(s?['sum']?.toString() ?? '0')),
                        DataCell(Text(s?['average']?.toStringAsFixed(1) ?? '0.0')),
                      ]);
                    }).toList(),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('エラー: $e'),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('エラー: $e'),
          ),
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
          Row(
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
              Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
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
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outline),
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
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
                  color: AppColors.textSecondary,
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
              color: AppColors.textPrimary,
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          content,
        ],
      ),
    );
  }
}
