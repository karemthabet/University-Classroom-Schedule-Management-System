import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/dashboard/data/models/hall_time_occupancy_model.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class HallOccupancyTimeTable extends StatelessWidget {
  final String buildingName;
  final List<HallTimeOccupancyModel> hallTimeOccupancy;

  const HallOccupancyTimeTable({
    super.key,
    required this.buildingName,
    required this.hallTimeOccupancy,
  });

  @override
  Widget build(BuildContext context) {
    if (hallTimeOccupancy.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(40.h),
          child: Column(
            children: [
              Icon(
                Icons.meeting_room_outlined,
                size: 64.sp,
                color: Colors.grey.shade400,
              ),
              16.h.ph,
              Text(
                AppLocalizations.of(
                  context,
                )!.noHallDataAvailableForThisBuilding,
                style: AppTextStyles.titleLarge(
                  context,
                ).copyWith(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }

    // 1. Get all unique Time Slots
    final Map<int, HallTimeOccupancyModel> uniqueTimeSlots = {};
    for (var item in hallTimeOccupancy) {
      if (!uniqueTimeSlots.containsKey(item.timeSlotId)) {
        uniqueTimeSlots[item.timeSlotId] = item;
      }
    }
    final sortedTimeSlots = uniqueTimeSlots.values.toList()
      ..sort((a, b) => a.timeSlotId.compareTo(b.timeSlotId));

    // 2. Group data by hall (Map<HallName, Map<TimeSlotId, Model>>)
    final Map<String, Map<int, HallTimeOccupancyModel>> hallsData = {};
    for (var item in hallTimeOccupancy) {
      if (!hallsData.containsKey(item.hallNumber)) {
        hallsData[item.hallNumber] = {};
      }
      hallsData[item.hallNumber]![item.timeSlotId] = item;
    }

    // Sort hall names for consistent display
    final sortedHallNames = hallsData.keys.toList()..sort();

    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xffCECECE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$buildingName - Hall Occupancy Schedule',
            style: AppTextStyles.titleMedium(context),
          ),
          12.h.ph,
          Text(
            AppLocalizations.of(
              context,
            )!.weeklyOccupancyPercentageForEachHallAcro,
            style: AppTextStyles.bodyLarge(
              context,
            ).copyWith(color: const Color(0xff7E7E7E)),
          ),
          24.h.ph,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                _buildHeaderRow(context, sortedTimeSlots),
                12.h.ph,
                // Data Rows
                ...sortedHallNames.map((hallName) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: _buildHallRow(
                      context,
                      hallName,
                      hallsData[hallName]!,
                      sortedTimeSlots,
                    ),
                  );
                }),
              ],
            ),
          ),
          24.h.ph,
          _buildLegend(context),
        ],
      ),
    );
  }

  Widget _buildHeaderRow(
    BuildContext context,
    List<HallTimeOccupancyModel> timeSlots,
  ) {
    return Row(
      children: [
        // Hall Name Column Header
        Container(
          width: 120.w,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: const Color(0xff12527F),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            AppLocalizations.of(context)!.hall,
            style: AppTextStyles.bodyMedium(
              context,
            ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
        8.w.pw,
        // Time Slot Headers
        ...timeSlots.map((slot) {
          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: Container(
              width: 100.w,
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: const Color(0xff12527F),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                slot.timeRange,
                style: AppTextStyles.bodySmall(
                  context,
                ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildHallRow(
    BuildContext context,
    String hallName,
    Map<int, HallTimeOccupancyModel> hallData,
    List<HallTimeOccupancyModel> allTimeSlots,
  ) {
    return Row(
      children: [
        // Hall Name
        Container(
          width: 120.w,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: const Color(0xffF5F5F5),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: const Color(0xffE0E0E0)),
          ),
          child: Text(
            hallName,
            style: AppTextStyles.bodyMedium(
              context,
            ).copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        8.w.pw,
        // Occupancy Cells
        ...allTimeSlots.map((slot) {
          final data = hallData[slot.timeSlotId];
          final percent = data?.occupancyPercent ?? 0.0;

          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: _buildOccupancyCell(context, percent),
          );
        }),
      ],
    );
  }

  Widget _buildOccupancyCell(BuildContext context, double occupancyPercent) {
    Color backgroundColor;
    Color textColor;

    if (occupancyPercent == 0) {
      backgroundColor = const Color(0xffE8F5E9); // Light green
      textColor = const Color(0xff2E7D32); // Dark green
    } else if (occupancyPercent < 50) {
      backgroundColor = const Color(0xffFFF3E0); // Light orange
      textColor = const Color(0xffE65100); // Dark orange
    } else if (occupancyPercent < 80) {
      backgroundColor = const Color(0xffFFEBEE); // Light red
      textColor = const Color(0xffC62828); // Dark red
    } else {
      backgroundColor = const Color(0xffB71C1C); // Dark red
      textColor = Colors.white;
    }

    return Container(
      width: 100.w,
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: textColor.withValues(alpha: 0.3)),
      ),
      child: Text(
        '${occupancyPercent.toStringAsFixed(0)}%',
        style: AppTextStyles.bodyMedium(
          context,
        ).copyWith(color: textColor, fontWeight: FontWeight.bold),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildLegend(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xffF5F5F5),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.occupancyLegend,
            style: AppTextStyles.bodyMedium(
              context,
            ).copyWith(fontWeight: FontWeight.bold),
          ),
          12.h.ph,
          Wrap(
            spacing: 16.w,
            runSpacing: 8.h,
            children: [
              _buildLegendItem(
                context,
                AppLocalizations.of(context)!.available0,
                const Color(0xffE8F5E9),
                const Color(0xff2E7D32),
              ),
              _buildLegendItem(
                context,
                AppLocalizations.of(context)!.low149,
                const Color(0xffFFF3E0),
                const Color(0xffE65100),
              ),
              _buildLegendItem(
                context,
                AppLocalizations.of(context)!.medium5079,
                const Color(0xffFFEBEE),
                const Color(0xffC62828),
              ),
              _buildLegendItem(
                context,
                AppLocalizations.of(context)!.high80100,
                const Color(0xffB71C1C),
                Colors.white,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(
    BuildContext context,
    String label,
    Color bgColor,
    Color textColor,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24.w,
          height: 24.w,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(4.r),
            border: Border.all(color: textColor.withValues(alpha: 0.3)),
          ),
        ),
        8.w.pw,
        Text(label, style: AppTextStyles.bodyMedium(context)),
      ],
    );
  }
}
