import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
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
      padding: EdgeInsets.all(32.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32.r),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.06),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4.w,
                height: 24.h,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF12527F)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              12.w.pw,
              Text(
                '$buildingName - ${Localizations.localeOf(context).languageCode == 'ar' ? 'جدول إشغال القاعات' : 'Hall Occupancy Schedule'}',
                style: GoogleFonts.cairo(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          8.h.ph,
          Text(
            AppLocalizations.of(context)!.weeklyOccupancyPercentageForEachHallAcro,
            style: GoogleFonts.cairo(
              fontSize: 14.sp,
              color: const Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          32.h.ph,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                _buildHeaderRow(context, sortedTimeSlots),
                16.h.ph,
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
          32.h.ph,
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
          width: 140.w,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF12527F)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Text(
            AppLocalizations.of(context)!.hall,
            style: GoogleFonts.cairo(
              fontSize: 14.sp,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        12.w.pw,
        // Time Slot Headers
        ...timeSlots.map((slot) {
          return Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: Container(
              width: 110.w,
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 14.h),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                slot.timeRange,
                style: GoogleFonts.cairo(
                  fontSize: 12.sp,
                  color: const Color(0xFF475569),
                  fontWeight: FontWeight.w700,
                ),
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
          width: 140.w,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Text(
            hallName,
            style: GoogleFonts.cairo(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        12.w.pw,
        // Occupancy Cells
        ...allTimeSlots.map((slot) {
          final data = hallData[slot.timeSlotId];
          final percent = data?.occupancyPercent ?? 0.0;

          return Padding(
            padding: EdgeInsets.only(right: 12.w),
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
      backgroundColor = const Color(0xFFECFDF5);
      textColor = const Color(0xFF059669);
    } else if (occupancyPercent < 50) {
      backgroundColor = const Color(0xFFFFF7ED);
      textColor = const Color(0xFFD97706);
    } else if (occupancyPercent < 80) {
      backgroundColor = const Color(0xFFFEF2F2);
      textColor = const Color(0xFFDC2626);
    } else {
      backgroundColor = const Color(0xFFEF4444);
      textColor = Colors.white;
    }

    return Container(
      width: 110.w,
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: textColor.withValues(alpha: 0.15), width: 1.2),
        boxShadow: [
          if (occupancyPercent > 0)
            BoxShadow(
              color: textColor.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      child: Text(
        '${occupancyPercent.toStringAsFixed(0)}%',
        style: GoogleFonts.cairo(
          fontSize: 16.sp,
          color: textColor,
          fontWeight: FontWeight.w800,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildLegend(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 20.sp, color: const Color(0xFF64748B)),
              10.w.pw,
              Text(
                AppLocalizations.of(context)!.occupancyLegend,
                style: GoogleFonts.cairo(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF475569),
                ),
              ),
            ],
          ),
          20.h.ph,
          Wrap(
            spacing: 24.w,
            runSpacing: 12.h,
            children: [
              _buildLegendItem(
                context,
                AppLocalizations.of(context)!.available0,
                const Color(0xFFECFDF5),
                const Color(0xFF059669),
              ),
              _buildLegendItem(
                context,
                AppLocalizations.of(context)!.low149,
                const Color(0xFFFFF7ED),
                const Color(0xFFD97706),
              ),
              _buildLegendItem(
                context,
                AppLocalizations.of(context)!.medium5079,
                const Color(0xFFFEF2F2),
                const Color(0xFFDC2626),
              ),
              _buildLegendItem(
                context,
                AppLocalizations.of(context)!.high80100,
                const Color(0xFFEF4444),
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
          width: 20.r,
          height: 20.r,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(color: textColor.withValues(alpha: 0.2)),
          ),
        ),
        10.w.pw,
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 13.sp,
            color: const Color(0xFF475569),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
