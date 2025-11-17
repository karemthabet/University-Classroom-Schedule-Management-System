import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';

class BuildPieChart extends StatelessWidget {
  const BuildPieChart({super.key});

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
        sections: _data(context).map((section) {
          return PieChartSectionData(
            value: section.value,
            color: section.color,
            title: section.title,
            radius: 162.w,
            titleStyle: section.titleStyle,
          );
        }).toList(),
      ),
    );
  }

  List<PieChartSectionData> _data(BuildContext context) {
    return [
      PieChartSectionData(
        value: 10,
        color: const Color(0xFF0D47A1),
        title: '10%',
        titleStyle: AppTextStyles.bodySmall(
          context,
        ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        value: 10,
        color: const Color(0xFF536DFE),
        title: '10%',
        titleStyle: AppTextStyles.bodySmall(
          context,
        ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        value: 10,
        color: const Color(0xFF9575CD),
        title: '10%',
        titleStyle: AppTextStyles.bodySmall(
          context,
        ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        value: 20,
        color: const Color(0xFFAB47BC),
        title: '20%',
        titleStyle: AppTextStyles.bodySmall(
          context,
        ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        value: 20,
        color: const Color(0xFFFF9800),
        title: '20%',
        titleStyle: AppTextStyles.bodySmall(
          context,
        ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        value: 30,
        color: const Color(0xFF26A69A),
        title: '30%',
        titleStyle: AppTextStyles.bodySmall(
          context,
        ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        value: 10,
        color: const Color(0xFFE53935),
        title: '10%',
        titleStyle: AppTextStyles.bodySmall(
          context,
        ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        value: 10,
        color: const Color(0xFFF06292),
        title: '10%',
        titleStyle: AppTextStyles.bodySmall(
          context,
        ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        value: 10,
        color: const Color(0xFF00BCD4),
        title: '10%',
        titleStyle: AppTextStyles.bodySmall(
          context,
        ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        value: 10,
        color: const Color(0xFFFFC107),
        title: '10%',
        titleStyle: AppTextStyles.bodySmall(
          context,
        ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        value: 5,
        color: const Color(0xFF43A047),
        title: '5%',
        titleStyle: AppTextStyles.bodySmall(
          context,
        ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    ];
  }
}
