import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:unitrack_students/core/l10n/app_localizations.dart';
import 'package:unitrack_students/core/theme/app_colors.dart';
import 'package:unitrack_students/core/utils/responsive.dart';
import 'package:unitrack_students/features/students/domain/entities/student.dart';
import 'package:unitrack_students/features/students/domain/entities/student_analytics.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_cubit.dart';
import 'package:unitrack_students/features/students/presentation/cubit/students_state.dart';
import 'package:unitrack_students/features/students/presentation/screens/student_detail_screen.dart';
import 'package:unitrack_students/features/students/presentation/widgets/student_avatar.dart';
import 'package:unitrack_students/features/students/presentation/widgets/student_badges.dart';

/// Analytics dashboard displaying academic KPIs, status donut chart,
/// GPA distribution bar chart, major breakdown, and top performers.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _touchedPieIndex = -1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return BlocBuilder<StudentsCubit, StudentsState>(
      builder: (context, state) {
        final analytics = state.analytics;

        if (analytics.totalCount == 0) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.analytics_outlined,
                    size: 64,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.noAnalyticsData,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          );
        }

        return ResponsiveContainer(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide =
                  !ResponsiveBreakpoints.isCompact(constraints.maxWidth);

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
                children: [
                  Text(
                    l10n.dashboardSubtitle,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  _KpiGrid(analytics: analytics, isWide: isWide),
                  const SizedBox(height: 16),

                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _StatusBreakdownCard(
                            analytics: analytics,
                            touchedIndex: _touchedPieIndex,
                            onTouchedIndexChanged: (i) =>
                                setState(() => _touchedPieIndex = i),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _GpaDistributionCard(analytics: analytics),
                        ),
                      ],
                    )
                  else ...[
                    _StatusBreakdownCard(
                      analytics: analytics,
                      touchedIndex: _touchedPieIndex,
                      onTouchedIndexChanged: (i) =>
                          setState(() => _touchedPieIndex = i),
                    ),
                    const SizedBox(height: 14),
                    _GpaDistributionCard(analytics: analytics),
                  ],

                  const SizedBox(height: 14),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _MajorBreakdownCard(analytics: analytics),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _DeansListCard(
                            topStudents: analytics.topStudents,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _MajorBreakdownCard(analytics: analytics),
                    const SizedBox(height: 14),
                    _DeansListCard(topStudents: analytics.topStudents),
                  ],
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _KpiGrid extends StatelessWidget {
  final StudentAnalytics analytics;
  final bool isWide;

  const _KpiGrid({required this.analytics, required this.isWide});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cards = [
      _KpiCard(
        icon: Icons.groups_rounded,
        color: theme.colorScheme.primary,
        label: l10n.totalStudentsKpi,
        value: l10n.formatInt(analytics.totalCount),
      ),
      _KpiCard(
        icon: Icons.analytics_outlined,
        color: isDark ? AppColors.accentDarkMode : AppColors.accentLight,
        label: l10n.averageGpaKpi,
        value: l10n.formatGpa(analytics.averageGpa),
      ),
      _KpiCard(
        icon: Icons.workspace_premium_rounded,
        color: isDark ? AppColors.honorsDark : AppColors.honorsLight,
        label: l10n.honorsCountKpi,
        value: l10n.formatInt(analytics.honorsCount),
      ),
      _KpiCard(
        icon: Icons.verified_user_outlined,
        color: isDark ? AppColors.graduatedDark : AppColors.graduatedLight,
        label: l10n.activeRateKpi,
        value: '${l10n.formatInt(analytics.activeRatePercent.round())}%',
      ),
    ];

    if (isWide) {
      return Row(
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: cards[i]),
          ],
        ],
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: cards[0]),
            const SizedBox(width: 10),
            Expanded(child: cards[1]),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: cards[2]),
            const SizedBox(width: 10),
            Expanded(child: cards[3]),
          ],
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _KpiCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBreakdownCard extends StatelessWidget {
  final StudentAnalytics analytics;
  final int touchedIndex;
  final ValueChanged<int> onTouchedIndexChanged;

  const _StatusBreakdownCard({
    required this.analytics,
    required this.touchedIndex,
    required this.onTouchedIndexChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final statuses = AcademicStatus.values;
    final sections = <PieChartSectionData>[];

    for (var i = 0; i < statuses.length; i++) {
      final status = statuses[i];
      final count = analytics.countByStatus[status] ?? 0;
      final style = AcademicBadgeStyles.forStatus(status, theme.brightness);
      final isTouched = i == touchedIndex;
      final value = count == 0 ? 0.0001 : count.toDouble();

      sections.add(
        PieChartSectionData(
          value: value,
          color: style.foreground,
          radius: isTouched ? 52 : 44,
          title: count == 0 ? '' : l10n.formatInt(count),
          titleStyle: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.donut_large_rounded,
                    size: 19, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.statusBreakdownTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 184,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 38,
                  sectionsSpace: 2,
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) {
                      if (!event.isInterestedForInteractions ||
                          response == null ||
                          response.touchedSection == null) {
                        onTouchedIndexChanged(-1);
                        return;
                      }
                      onTouchedIndexChanged(
                        response.touchedSection!.touchedSectionIndex,
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                for (final status in statuses)
                  _LegendItem(
                    color: AcademicBadgeStyles.forStatus(
                      status,
                      theme.brightness,
                    ).foreground,
                    icon: AcademicBadgeStyles.forStatus(
                      status,
                      theme.brightness,
                    ).icon,
                    label:
                        '${l10n.statusLabelFor(status)} (${l10n.formatInt(analytics.countByStatus[status] ?? 0)})',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;

  const _LegendItem({
    required this.color,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        ExcludeSemantics(child: Icon(icon, size: 14, color: color)),
        const SizedBox(width: 4),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _GpaDistributionCard extends StatelessWidget {
  final StudentAnalytics analytics;

  const _GpaDistributionCard({required this.analytics});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bucketColors = [
      isDark ? AppColors.probationDark : AppColors.probationLight,
      isDark ? AppColors.regularDark : AppColors.regularLight,
      isDark ? AppColors.goodDark : AppColors.goodLight,
      isDark ? AppColors.honorsDark : AppColors.honorsLight,
    ];
    final bucketLabels = const ['< 12', '12-14', '14-17', '17-20'];
    final maxBucket = analytics.gpaBuckets.fold<int>(1, math.max);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bar_chart_rounded,
                    size: 19, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.gpaDistributionTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 210,
              child: BarChart(
                BarChartData(
                  maxY: (maxBucket + 1).toDouble(),
                  alignment: BarChartAlignment.spaceAround,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: theme.dividerColor.withValues(alpha: 0.4),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          '${l10n.formatDigits(bucketLabels[group.x])}\n${l10n.formatInt(rod.toY.round())}',
                          TextStyle(
                            color: theme.colorScheme.onInverseSurface,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          if (value != value.roundToDouble()) {
                            return const SizedBox.shrink();
                          }
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(
                              l10n.formatInt(value.toInt()),
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(fontSize: 11),
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= bucketLabels.length) {
                            return const SizedBox.shrink();
                          }
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(
                              l10n.formatDigits(bucketLabels[idx]),
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < analytics.gpaBuckets.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: analytics.gpaBuckets[i].toDouble(),
                            width: 26,
                            color: bucketColors[i],
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(8),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MajorBreakdownCard extends StatelessWidget {
  final StudentAnalytics analytics;

  const _MajorBreakdownCard({required this.analytics});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final sortedMajors = AcademicMajor.values.toList()
      ..sort(
        (a, b) => (analytics.countByMajor[b] ?? 0)
            .compareTo(analytics.countByMajor[a] ?? 0),
      );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_tree_outlined,
                    size: 19, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  l10n.majorDistributionTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (final major in sortedMajors) ...[
              _MajorProgressRow(
                label: l10n.majorLabelFor(major),
                count: analytics.countByMajor[major] ?? 0,
                total: analytics.totalCount,
                formattedCount:
                    l10n.formatInt(analytics.countByMajor[major] ?? 0),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _MajorProgressRow extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final String formattedCount;

  const _MajorProgressRow({
    required this.label,
    required this.count,
    required this.total,
    required this.formattedCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = total == 0 ? 0.0 : (count / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formattedCount,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}

class _DeansListCard extends StatelessWidget {
  final List<Student> topStudents;

  const _DeansListCard({required this.topStudents});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.emoji_events_outlined,
                    size: 19, color: theme.colorScheme.secondary),
                const SizedBox(width: 8),
                Text(
                  l10n.topStudentsTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < topStudents.length; i++) ...[
              if (i > 0) const Divider(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: StudentAvatar(
                  student: topStudents[i],
                  size: 42,
                  showStatusDot: false,
                ),
                title: Text(
                  topStudents[i].name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  l10n.majorLabelFor(topStudents[i].major),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
                trailing: GpaStandingPill(
                  gpa: topStudents[i].gpa,
                  standing: topStudents[i].gpaStanding,
                  compact: true,
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => StudentDetailScreen(
                        studentId: topStudents[i].id,
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
