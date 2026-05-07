import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/theme/app_colors.dart';
import '../models/application_status.dart';

class StatusPieChart extends StatelessWidget {
  final Map<ApplicationStatus, int> statusCounts;
  const StatusPieChart({super.key, required this.statusCounts});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = statusCounts.values.fold<int>(0, (sum, v) => sum + v);
    if (total == 0) {
      return Center(child: Text('No data yet', style: TextStyle(color: isDark ? Colors.white54 : Colors.grey)));
    }
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: SizedBox(
            height: 160,
            child: PieChart(PieChartData(
              sectionsSpace: 3, centerSpaceRadius: 35,
              sections: statusCounts.entries.where((e) => e.value > 0).map((entry) {
                final color = AppColors.getStatusColor(entry.key.displayName);
                return PieChartSectionData(
                  color: color, value: entry.value.toDouble(),
                  title: '${(entry.value / total * 100).toStringAsFixed(0)}%',
                  radius: 40, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                );
              }).toList(),
            )),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min,
            children: statusCounts.entries.map((entry) {
              final color = AppColors.getStatusColor(entry.key.displayName);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
                  const SizedBox(width: 6),
                  Expanded(child: Text(entry.key.displayName, style: TextStyle(fontSize: 11, color: isDark ? Colors.white70 : const Color(0xFF64748B)), overflow: TextOverflow.ellipsis)),
                  Text('${entry.value}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF1E293B))),
                ]),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class MonthlyBarChart extends StatelessWidget {
  final Map<String, int> monthlyData;
  const MonthlyBarChart({super.key, required this.monthlyData});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (monthlyData.isEmpty) return Center(child: Text('No data yet', style: TextStyle(color: isDark ? Colors.white54 : Colors.grey)));
    final maxVal = monthlyData.values.isEmpty ? 1.0 : monthlyData.values.reduce((a, b) => a > b ? a : b).toDouble();
    return SizedBox(
      height: 160,
      child: BarChart(BarChartData(
        alignment: BarChartAlignment.spaceAround, maxY: maxVal + 2,
        barGroups: monthlyData.entries.toList().asMap().entries.map((entry) {
          return BarChartGroupData(x: entry.key, barRods: [
            BarChartRodData(toY: entry.value.value.toDouble(), gradient: AppColors.primaryGradient, width: 20, borderRadius: const BorderRadius.vertical(top: Radius.circular(6))),
          ]);
        }).toList(),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) {
            final keys = monthlyData.keys.toList();
            if (value.toInt() < keys.length) return Padding(padding: const EdgeInsets.only(top: 6), child: Text(keys[value.toInt()], style: TextStyle(fontSize: 11, color: isDark ? Colors.white54 : const Color(0xFF94A3B8))));
            return const SizedBox.shrink();
          })),
        ),
        gridData: const FlGridData(show: false), borderData: FlBorderData(show: false),
      )),
    );
  }
}
