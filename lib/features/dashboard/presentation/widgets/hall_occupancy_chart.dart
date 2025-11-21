import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/dashboard/data/models/building_model.dart';

class HallOccupancyChart extends StatelessWidget {
  final BuildingModel building;

  const HallOccupancyChart({super.key, required this.building});

  @override
  Widget build(BuildContext context) {
    final hallColors = [
      const Color(0xff12527F),
      const Color(0xFF8B5CF6),
      const Color(0xFF10B981),
    ];

    return Container(
      margin: EdgeInsets.all(20.w),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24.w,
                height: 24.h,
                decoration: BoxDecoration(
                  color: building.color,
                  shape: BoxShape.circle,
                ),
              ),
              8.w.pw,
              Text(
                '${building.name} - Hall Occupancy by Time',
                style: AppTextStyles.titleLarge(context),
              ),
            ],
          ),
          48.h.ph,
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Text(
              'Occupancy',
              style: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: const Color(0xffA3A3A3)),
            ),
          ),
          18.h.ph,
          SizedBox(
            height: 400.h,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 100,
                minY: 0,
                gridData: const FlGridData(show: true, drawVerticalLine: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40.sp,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}%',
                          style: AppTextStyles.bodyMedium(
                            context,
                          ).copyWith(color: const Color(0xffA3A3A3)),
                        );
                      },
                    ),
                    axisNameSize: 24,
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50.h,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < building.timeRanges.length) {
                          return Padding(
                            padding: EdgeInsets.only(top: 24.h),
                            child: Text(
                              building.timeRanges[index],
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodyMedium(
                                context,
                              ).copyWith(color: const Color(0xffA3A3A3)),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                barGroups: _buildBarGroups(building, hallColors),
              ),
            ),
          ),
          60.h.ph,
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: List.generate(building.halls.length, (index) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 65.w),
                child: _legendItem(
                  hallColors[index],
                  building.halls[index].hallName,
                  context,
                ),
              );
            }),
          ),
          24.h.ph,
        ],
      ),
    );
  }

  List<BarChartGroupData> _buildBarGroups(
    BuildingModel building,
    List<Color> colors,
  ) {
    return List.generate(building.timeRanges.length, (timeIndex) {
      return BarChartGroupData(
        x: timeIndex,
        barsSpace: 0.w,
        barRods: List.generate(building.halls.length, (hallIndex) {
          double value = building.halls[hallIndex].occupancyValues[timeIndex]
              .toDouble();
          bool isZero = false;
          if (value == 0) {
            value = 1;
            isZero = true;
          }
          return BarChartRodData(
            toY: value,
            width: 37.w,
            borderRadius: BorderRadius.circular(isZero ? 6.r : 40.r),
            color: colors[hallIndex],
          );
        }),
      );
    });
  }

  Widget _legendItem(Color color, String text, BuildContext context) {
    return Row(
      children: [
        Container(
          width: 24.w,
          height: 24.h,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        13.w.pw,
        Text(
          text,
          style: AppTextStyles.bodyMedium(
            context,
          ).copyWith(color: const Color(0xffA3A3A3)),
        ),
      ],
    );
  }
}
