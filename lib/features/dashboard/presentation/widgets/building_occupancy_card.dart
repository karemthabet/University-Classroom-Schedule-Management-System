import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/constants/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/dashboard/data/models/building_model.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class BuildingCard extends StatelessWidget {
  final BuildingModel building;
  final VoidCallback? onPressed;

  const BuildingCard({super.key, required this.building, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      onPressed: onPressed,
      child: Container(
        width: 258.w,
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 24.w,
                        height: 24.w,
                        decoration: BoxDecoration(
                          color: building.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      8.w.pw,
                      Expanded(
                        child: Text(
                          building.name,
                          style: AppTextStyles.titleLarge(context),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  13.h.ph,
                  Row(
                    children: [
                      SvgPicture.asset('assets/icons/type.svg', height: 24.w),
                      8.w.pw,
                      Text(
                        '${building.halls.length} Halls',
                        style: AppTextStyles.bodyMedium(
                          context,
                        ).copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: const Color(0xffCECECE),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Text(
                building.occupancy,
                style: AppTextStyles.bodyLarge(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// New card for API data
class BuildingOccupancyCardNew extends StatelessWidget {
  final String buildingName;
  final double occupancyPercentage;
  final int totalHalls;
  final int occupiedHalls;
  final Color color;
  final VoidCallback? onPressed;

  const BuildingOccupancyCardNew({
    super.key,
    required this.buildingName,
    required this.occupancyPercentage,
    required this.totalHalls,
    required this.occupiedHalls,
    required this.color,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.04),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Building Name with Color Indicator
            Row(
              children: [
                Container(
                  width: 32.r,
                  height: 32.r,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Center(
                    child: Container(
                      width: 12.r,
                      height: 12.r,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.4),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                12.w.pw,
                Expanded(
                  child: Text(
                    buildingName,
                    style: GoogleFonts.cairo(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E293B),
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),

            20.h.ph,

            // Occupied / Total Halls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.halls,
                      style: GoogleFonts.cairo(
                        fontSize: 12.sp,
                        color: const Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '$occupiedHalls',
                          style: GoogleFonts.cairo(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w800,
                            color: color,
                            height: 1.2,
                          ),
                        ),
                        Text(
                          ' / $totalHalls',
                          style: GoogleFonts.cairo(
                            fontSize: 14.sp,
                            color: const Color(0xFF64748B),
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: _getOccupancyColor(occupancyPercentage),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Text(
                    '${occupancyPercentage.toStringAsFixed(1)}%',
                    style: GoogleFonts.cairo(
                      fontSize: 13.sp,
                      color: _getOccupancyTextColor(occupancyPercentage),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),

            16.h.ph,
            
            // Progress Bar
            Stack(
              children: [
                Container(
                  height: 8.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  height: 8.h,
                  width: (occupancyPercentage / 100) * 180.w, // Rough width estimate
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withValues(alpha: 0.7)],
                    ),
                    borderRadius: BorderRadius.circular(4.r),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getOccupancyColor(double percentage) {
    if (percentage == 0) return const Color(0xFFECFDF5);
    if (percentage < 30) return const Color(0xFFFFF7ED);
    if (percentage < 70) return const Color(0xFFFEF2F2);
    return const Color(0xFFFEF2F2);
  }

  Color _getOccupancyTextColor(double percentage) {
    if (percentage == 0) return const Color(0xFF059669);
    if (percentage < 30) return const Color(0xFFD97706);
    if (percentage < 70) return const Color(0xFFDC2626);
    return const Color(0xFFDC2626);
  }
}
