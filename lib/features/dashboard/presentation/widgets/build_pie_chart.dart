import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/dashboard/data/models/building_occupancy_model.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class BuildPieChart extends StatelessWidget {
  final List<BuildingOccupancyModel> buildings;

  const BuildPieChart({super.key, required this.buildings});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 100.w, top: 55.w),
      child: SizedBox(
        width: 312.w,
        height: 312.w,
        child: _buildPieChart(context),
      ),
    );
  }

  Widget _buildPieChart(BuildContext context) {
    return PieChart(
      PieChartData(
        sectionsSpace: 1,
        centerSpaceRadius: 0,
        sections: _generateSections(context),
      ),
    );
  }

  List<PieChartSectionData> _generateSections(BuildContext context) {
    if (buildings.isEmpty) {
      return [
        PieChartSectionData(
          value: 100,
          color: Colors.grey.shade300,
          title: AppLocalizations.of(context)!.noData,
          radius: 162.w,
          titleStyle: AppTextStyles.bodySmall(
            context,
          ).copyWith(color: Colors.grey.shade600, fontWeight: FontWeight.bold),
        ),
      ];
    }

    final List<Color> colors = [
      const Color(0xff12527F),
      const Color(0xff9333EA),
      const Color(0xff14B8A6),
      const Color(0xffF59E0B),
      const Color(0xffEF4444),
      const Color(0xff8B5CF6),
      const Color(0xff10B981),
      const Color(0xff3B82F6),
    ];

    // Calculate total halls to get percentages
    final totalHalls = buildings.fold<int>(
      0,
      (sum, building) => sum + building.totalHalls,
    );

    if (totalHalls == 0) {
      return [
        PieChartSectionData(
          value: 100,
          color: Colors.grey.shade300,
          title: AppLocalizations.of(context)!.noHalls,
          radius: 162.w,
          titleStyle: AppTextStyles.bodySmall(
            context,
          ).copyWith(color: Colors.grey.shade600, fontWeight: FontWeight.bold),
        ),
      ];
    }

    return buildings.asMap().entries.map((entry) {
      final index = entry.key;
      final building = entry.value;
      final percentage = (building.totalHalls / totalHalls) * 100;

      return PieChartSectionData(
        value: building.totalHalls.toDouble(),
        color: colors[index % colors.length],
        title: percentage >= 5 ? '${percentage.toStringAsFixed(0)}%' : '',
        radius: 162.w,
        titleStyle: AppTextStyles.bodySmall(
          context,
        ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      );
    }).toList();
  }
}
