import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../services/attendance_analytics_service.dart';
import '../../../theme/app_colors.dart';
import '../../../providers/stats_provider.dart';
import '../../../providers/member_provider.dart';
import '../../../providers/meeting_type_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/member_attendance_history.dart';
import '../../../models/attendance_method.dart';
import '../../../models/app_role.dart';
import '../../../database/app_database.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;

  // 選択フィルター用
  int? _selectedMeetingTypeId;
  final Set<int> _selectedWeeks = {};

  // 逆引き用
  Member? _selectedMember;
  int _selectedPeriodMonths = 12; // デフォルト：過去1年

  // 詳細分析用の月/期間の選択（1〜12：各月、13：上半期、14：下半期、15：年間）
  late int _selectedPeriodValue;

  @override
  void initState() {
    super.initState();
    _selectedPeriodValue = DateTime.now().month;
  }

  @override
  Widget build(BuildContext context) {
    final userRole = ref.watch(authProvider);
    final isViewer = userRole == AppRole.viewer;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('分析'),
          bottom: const TabBar(
            tabs: [
              Tab(text: '出席傾向・統計分析'),
              Tab(text: '個人別出席履歴（逆引き）'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // タブ1: 出席履歴分析（グラフ）
            _buildDetailedAnalyticsTab(context),
            
            // タブ2: 個人別出席履歴（逆引き）
            isViewer 
                ? _buildViewerRestrictionWidget() 
                : _buildMemberHistoryTab(context),
          ],
        ),
      ),
    );
  }

  // --- 閲覧専用ユーザー用の制限表示 ---
  Widget _buildViewerRestrictionWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(PhosphorIconsRegular.lockKey, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              '個人別出席履歴の閲覧制限',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'この機能は個人情報保護の観点から、管理者または通常作業のロールをお持ちのユーザーのみが閲覧可能です。',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // タブ1: 出席履歴分析（グラフと詳細）
  // ==========================================

  String get _analyticsPeriodLabel {
    final periodStr = switch (_selectedPeriodValue) {
      13 => '上半期',
      14 => '下半期',
      15 => '年間',
      _ => '$_selectedPeriodValue月',
    };
    return '$_selectedYear年 $periodStr';
  }

  String get _weekFilterLabel {
    if (_selectedPeriodValue > 12) {
      return '累計';
    }
    if (_selectedWeeks.isEmpty || _selectedWeeks.length == 5) {
      return '累計';
    }
    final sorted = _selectedWeeks.toList()..sort();
    return '第${sorted.join(', ')}週';
  }

  List<DailyAttendanceStats> _filterStats(List<DailyAttendanceStats> originalList) {
    var list = originalList;
    if (_selectedPeriodValue <= 12 && _selectedWeeks.isNotEmpty) {
      list = list.where((s) {
        final week = ((s.date.day - 1) / 7).floor() + 1;
        return _selectedWeeks.contains(week);
      }).toList();
    }
    return list;
  }

  Widget _buildPeriodSelector(BuildContext context) {
    final currentYear = DateTime.now().year;
    final years = List.generate(5, (index) => currentYear - index);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 年選択
            Row(
              children: [
                const Text(
                  '対象年：',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                DropdownButton<int>(
                  value: _selectedYear,
                  items: years.map((y) {
                    return DropdownMenuItem<int>(
                      value: y,
                      child: Text('$y年'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedYear = val;
                      });
                    }
                  },
                ),
              ],
            ),
            const Divider(height: 24),
            // 月・期間選択のラベル
            const Text(
              '月・期間選択',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            // 月（1〜12月）の ChoiceChips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(12, (index) {
                final m = index + 1;
                return ChoiceChip(
                  label: Text('$m月'),
                  selected: _selectedPeriodValue == m,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedPeriodValue = m;
                      });
                    }
                  },
                );
              }),
            ),
            const SizedBox(height: 16),
            // 特殊期間の ChoiceChips (上半期, 下半期, 年間)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('上半期 (1-6月)'),
                  selected: _selectedPeriodValue == 13,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedPeriodValue = 13;
                      });
                    }
                  },
                ),
                ChoiceChip(
                  label: const Text('下半期 (7-12月)'),
                  selected: _selectedPeriodValue == 14,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedPeriodValue = 14;
                      });
                    }
                  },
                ),
                ChoiceChip(
                  label: const Text('年間 (1-12月)'),
                  selected: _selectedPeriodValue == 15,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedPeriodValue = 15;
                      });
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterControls(BuildContext context, List<MeetingType> meetingTypes) {
    final showWeekFilter = _selectedPeriodValue <= 12;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 集会選択
            DropdownButtonFormField<int>(
              value: _selectedMeetingTypeId,
              decoration: const InputDecoration(
                labelText: '集会種別',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: meetingTypes.map((t) {
                return DropdownMenuItem<int>(
                  value: t.id,
                  child: Text(t.name),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedMeetingTypeId = val;
                  });
                }
              },
            ),
            if (showWeekFilter) ...[
              const SizedBox(height: 16),
              // 週フィルタ
              const Text(
                '週フィルター (複数選択可)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(5, (index) {
                    final week = index + 1;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('第${week}週'),
                        selected: _selectedWeeks.contains(week),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedWeeks.add(week);
                            } else {
                              _selectedWeeks.remove(week);
                            }
                          });
                        },
                      ),
                    );
                  }),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedAnalyticsTab(BuildContext context) {
    final meetingTypesAsync = ref.watch(activeMeetingTypesProvider);

    return meetingTypesAsync.when(
      loading: () => const Center(child: Padding(
        padding: EdgeInsets.all(48),
        child: CircularProgressIndicator(),
      )),
      error: (e, _) => Center(child: Padding(
        padding: const EdgeInsets.all(48),
        child: Text('エラーが発生しました: $e'),
      )),
      data: (meetingTypes) {
        if (meetingTypes.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: Text(
                '集会種別が登録されていません。\n設定の集会種別設定で登録してください。',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        // 初期選択または無効な選択値の場合の補正
        final activeIds = meetingTypes.map((t) => t.id).toList();
        if (_selectedMeetingTypeId == null || !activeIds.contains(_selectedMeetingTypeId)) {
          _selectedMeetingTypeId = meetingTypes.first.id;
        }

        // 選択された月/期間に基づいて基準月と期間を算出
        final DateTime targetMonth;
        final int periodMonths;
        if (_selectedPeriodValue <= 12) {
          targetMonth = DateTime(_selectedYear, _selectedPeriodValue);
          periodMonths = 1;
        } else if (_selectedPeriodValue == 13) {
          targetMonth = DateTime(_selectedYear, 6);
          periodMonths = 6;
        } else if (_selectedPeriodValue == 14) {
          targetMonth = DateTime(_selectedYear, 12);
          periodMonths = 6;
        } else {
          targetMonth = DateTime(_selectedYear, 12);
          periodMonths = 12;
        }

        final analyticsAsync = ref.watch(monthlyAnalyticsProvider((
          month: targetMonth,
          meetingTypeId: _selectedMeetingTypeId,
          periodMonths: periodMonths,
        )));

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 12,
                children: [
                  Text(
                    '礼拝出席 詳細分析',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // エクスポートボタン
                  analyticsAsync.when(
                    data: (statsList) {
                      final filteredList = _filterStats(statsList);
                      return filteredList.isNotEmpty
                          ? ElevatedButton.icon(
                              icon: const Icon(Icons.download),
                              label: const Text('エクスポート'),
                              onPressed: () => _showExportDialog(context, filteredList),
                            )
                          : const SizedBox.shrink();
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // 期間選択コントロール
              _buildPeriodSelector(context),
              const SizedBox(height: 16),

              // フィルターコントロール
              _buildFilterControls(context, meetingTypes),
              const SizedBox(height: 24),

              analyticsAsync.when(
                data: (statsList) {
                  final filteredList = _filterStats(statsList);

                  if (filteredList.isEmpty) {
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
                                '選択された条件に一致する出席データがありません。',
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
                      _buildAnalyticsSummaryCards(filteredList),
                      const SizedBox(height: 24),
                      
                      // 出席方法（会堂 vs リモート）の推移
                      _buildInPersonVsRemoteChart(filteredList),
                      const SizedBox(height: 24),

                      // 2カラムレイアウト（男女比円グラフ、年齢層棒グラフ）
                      LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth > 800) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _buildGenderPieChart(filteredList)),
                                const SizedBox(width: 24),
                                Expanded(child: _buildGenerationBarChart(filteredList)),
                              ],
                            );
                          } else {
                            return Column(
                              children: [
                                _buildGenderPieChart(filteredList),
                                const SizedBox(height: 24),
                                _buildGenerationBarChart(filteredList),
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
      },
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
    final periodName = switch (_selectedPeriodValue) {
      13 => 'first_half',
      14 => 'second_half',
      15 => 'full_year',
      _ => _selectedPeriodValue.toString().padLeft(2, '0'),
    };
    final String fileName = 'shepherd_analytics_${_selectedYear}_$periodName.$format';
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
        // 横幅が十分にある場合はRow、狭い場合は2x2または縦並び
        if (constraints.maxWidth > 600) {
          return Row(
            children: [
              Expanded(
                child: _LocalSummaryCard(
                  title: '礼拝回数',
                  value: '$count回',
                  icon: PhosphorIconsRegular.calendar,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _LocalSummaryCard(
                  title: '平均会堂出席',
                  value: '${avgInPerson.toStringAsFixed(1)}人',
                  icon: PhosphorIconsRegular.church,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _LocalSummaryCard(
                  title: '平均リモート',
                  value: '${avgRemote.toStringAsFixed(1)}人',
                  icon: PhosphorIconsRegular.youtubeLogo,
                  color: Colors.red,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _LocalSummaryCard(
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
                    child: _LocalSummaryCard(
                      title: '礼拝回数',
                      value: '$count回',
                      icon: PhosphorIconsRegular.calendar,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _LocalSummaryCard(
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
                    child: _LocalSummaryCard(
                      title: '平均リモート',
                      value: '${avgRemote.toStringAsFixed(1)}人',
                      icon: PhosphorIconsRegular.youtubeLogo,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _LocalSummaryCard(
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
    final isSinglePoint = statsList.length == 1;
    final minX = 0.0;
    final maxX = isSinglePoint ? 1.0 : (statsList.length - 1).toDouble();

    // 期間延長によるデータ増加対策：X軸ラベルの間引き間隔を計算
    final double interval = statsList.length > 15
        ? (statsList.length / 5).floorToDouble()
        : 1.0;

    final lineBars = [
      LineChartBarData(
        spots: statsList.asMap().entries.map((entry) {
          return FlSpot(entry.key.toDouble(), entry.value.inPersonCount.toDouble());
        }).toList(),
        isCurved: !isSinglePoint,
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
        isCurved: !isSinglePoint,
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
              '出席形態の推移 (${_analyticsPeriodLabel} $_weekFilterLabel)',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  minX: minX,
                  maxX: maxX,
                  lineBarsData: lineBars,
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: interval,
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
              '男女比率 (${_analyticsPeriodLabel} $_weekFilterLabel)',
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
              '年齢層構成 (${_analyticsPeriodLabel} $_weekFilterLabel)',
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

  // ==========================================
  // タブ2: 個人別出席履歴（逆引き）
  // ==========================================

  Widget _buildMemberHistoryTab(BuildContext context) {
    final membersAsync = ref.watch(allMembersProvider);

    return membersAsync.when(
      data: (members) {
        if (members.isEmpty) {
          return const Center(child: Text('メンバーデータがありません。先にメンバーを追加してください。'));
        }

        // ひらがな昇順でソート（表示の安定のため）
        final sortedMembers = List<Member>.from(members)
          ..sort((a, b) => (a.furigana ?? '').compareTo(b.furigana ?? ''));

        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '個人別出席履歴（逆引き）',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // 検索＆選択コントロール
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 600;
                      final filterDropdown = DropdownButton<int>(
                        value: _selectedPeriodMonths,
                        items: const [
                          DropdownMenuItem(value: 3, child: Text('直近3ヶ月')),
                          DropdownMenuItem(value: 6, child: Text('直近6ヶ月')),
                          DropdownMenuItem(value: 12, child: Text('直近1年')),
                          DropdownMenuItem(value: 9999, child: Text('全期間')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedPeriodMonths = val);
                          }
                        },
                        underline: const SizedBox(),
                      );

                      final autocompleteInput = Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Theme.of(context).dividerColor),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Autocomplete<Member>(
                          displayStringForOption: (Member option) => option.name,
                          initialValue: TextEditingValue(text: _selectedMember?.name ?? ''),
                          optionsBuilder: (TextEditingValue textEditingValue) {
                            if (textEditingValue.text.isEmpty) {
                              return sortedMembers;
                            }
                            return sortedMembers.where((Member option) {
                              return option.name.contains(textEditingValue.text) ||
                                  (option.furigana ?? '').contains(textEditingValue.text);
                            });
                          },
                          onSelected: (Member selection) {
                            setState(() => _selectedMember = selection);
                          },
                          fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                            // もし _selectedMember が外部でクリアされたらテキストもクリアする
                            if (_selectedMember == null && textEditingController.text.isNotEmpty) {
                              textEditingController.clear();
                            }
                            return TextField(
                              controller: textEditingController,
                              focusNode: focusNode,
                              decoration: const InputDecoration(
                                hintText: '名前またはフリガナで検索...',
                                border: InputBorder.none,
                                icon: Icon(Icons.search),
                              ),
                              onChanged: (text) {
                                if (text.isEmpty && _selectedMember != null) {
                                  setState(() => _selectedMember = null);
                                }
                              },
                            );
                          },
                        ),
                      );

                      if (isWide) {
                        return Row(
                          children: [
                            Expanded(child: autocompleteInput),
                            const SizedBox(width: 24),
                            const Text('期間：', style: TextStyle(fontWeight: FontWeight.bold)),
                            filterDropdown,
                          ],
                        );
                      } else {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            autocompleteInput,
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('期間選択：', style: TextStyle(fontWeight: FontWeight.bold)),
                                filterDropdown,
                              ],
                            ),
                          ],
                        );
                      }
                    },
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // 出席履歴リスト表示部
              Expanded(
                child: _selectedMember == null
                    ? _buildSelectPrompt()
                    : _buildHistoryList(_selectedMember!.id),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('エラー: $e')),
    );
  }

  Widget _buildSelectPrompt() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(PhosphorIconsRegular.user, size: 64, color: Colors.grey.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          const Text(
            'メンバーを選択してください',
            style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            '上の検索窓から名前を入力して、出席履歴を確認したいメンバーを選択してください。',
            style: TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList(int memberId) {
    final historyAsync = ref.watch(memberAttendanceHistoryProvider(memberId));

    return historyAsync.when(
      data: (historyList) {
        // 期間フィルターの適用
        final filteredList = _filterHistoryByPeriod(historyList);

        if (filteredList.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(PhosphorIconsRegular.calendarX, size: 64, color: Colors.grey.withValues(alpha: 0.5)),
                const SizedBox(height: 16),
                const Text(
                  '出席データがありません',
                  style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  _selectedPeriodMonths == 9999 ? '登録されている全期間の出席履歴がありません。' : '選択された期間内の出席履歴がありません。',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        // 出席率の集計
        final totalCount = filteredList.length;
        final inPersonCount = filteredList.where((h) => h.method == AttendanceMethod.inPerson).length;
        final remoteCount = filteredList.where((h) => h.method != AttendanceMethod.inPerson).length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // サマリー表示
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Row(
                children: [
                  Text(
                    '出席回数: $totalCount回',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '（会堂: $inPersonCount回 / リモート: $remoteCount回）',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            // リスト表示
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListView.separated(
                  itemCount: filteredList.length,
                  separatorBuilder: (context, index) => Divider(height: 1, color: Theme.of(context).dividerColor),
                  itemBuilder: (context, index) {
                    final item = filteredList[index];
                    return ListTile(
                      leading: _getMethodIcon(item.method),
                      title: Row(
                        children: [
                          Text(
                            item.meetingName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if (item.specialEventName != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.orange.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                '特別集会',
                                style: TextStyle(fontSize: 9, color: Colors.orange, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                '${DateFormat('yyyy年MM月dd日').format(item.date)} (${_getDayOfWeekStr(item.date)})',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '出席方法：${_getMethodLabel(item.method)}',
                                style: TextStyle(fontSize: 12, color: _getMethodColor(item.method)),
                              ),
                            ],
                          ),
                          if (item.memo != null && item.memo!.trim().isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              'メモ: ${item.memo}',
                              style: const TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('履歴の取得に失敗しました: $e')),
    );
  }

  List<MemberAttendanceHistoryItem> _filterHistoryByPeriod(List<MemberAttendanceHistoryItem> original) {
    if (_selectedPeriodMonths == 9999) return original;
    final thresholdDate = DateTime.now().subtract(Duration(days: _selectedPeriodMonths * 30));
    return original.where((item) => item.date.isAfter(thresholdDate)).toList();
  }

  Widget _getMethodIcon(AttendanceMethod method) {
    switch (method) {
      case AttendanceMethod.inPerson:
        return const CircleAvatar(
          backgroundColor: Color(0xFFE8F5E9),
          foregroundColor: Colors.green,
          child: Icon(PhosphorIconsFill.church, size: 20, color: Colors.green),
        );
      case AttendanceMethod.youtube:
        return const CircleAvatar(
          backgroundColor: Color(0xFFFFEBEE),
          foregroundColor: Colors.red,
          child: Icon(PhosphorIconsFill.youtubeLogo, size: 20, color: Colors.red),
        );
      case AttendanceMethod.meet:
        return const CircleAvatar(
          backgroundColor: Color(0xFFE3F2FD),
          foregroundColor: Colors.blue,
          child: Icon(PhosphorIconsFill.videoCamera, size: 20, color: Colors.blue),
        );
    }
  }

  String _getMethodLabel(AttendanceMethod method) {
    switch (method) {
      case AttendanceMethod.inPerson:
        return '会堂（対面）';
      case AttendanceMethod.youtube:
        return 'YouTube';
      case AttendanceMethod.meet:
        return 'Google Meet';
    }
  }

  Color _getMethodColor(AttendanceMethod method) {
    switch (method) {
      case AttendanceMethod.inPerson:
        return Colors.green;
      case AttendanceMethod.youtube:
        return Colors.red;
      case AttendanceMethod.meet:
        return Colors.blue;
    }
  }

  String _getDayOfWeekStr(DateTime date) {
    const days = ['月', '火', '水', '木', '金', '土', '日'];
    return days[date.weekday - 1];
  }
}

// ==========================================
// 画面固有のプライベートカードウィジェット
// ==========================================

class _LocalSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _LocalSummaryCard({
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
