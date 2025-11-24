import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/constants/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/dashboard/data/models/building_model.dart';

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
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: color.withOpacity(0.25), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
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
                  width: 24.w,
                  height: 24.w,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                10.w.pw,
                Expanded(
                  child: Text(
                    buildingName,
                    style: AppTextStyles.titleMedium(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),

            14.h.ph,

            // Occupied / Total Halls
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/icons/hall.svg',
                  height: 18.w,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                ),
                8.w.pw,
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '$occupiedHalls',
                          style: AppTextStyles.titleLarge(context).copyWith(
                            fontWeight: FontWeight.bold,
                            color: color,
                            height: 1.2,
                          ),
                        ),
                        TextSpan(
                          text: ' / ',
                          style: AppTextStyles.bodyMedium(
                            context,
                          ).copyWith(color: Colors.grey.shade500, height: 1.2),
                        ),
                        TextSpan(
                          text: '$totalHalls',
                          style: AppTextStyles.bodyMedium(context).copyWith(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                            height: 1.2,
                          ),
                        ),
                        TextSpan(
                          text: ' Halls',
                          style: AppTextStyles.bodySmall(
                            context,
                          ).copyWith(color: Colors.grey.shade500, height: 1.2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            12.h.ph,

            // Occupancy Percentage Badge
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: _getOccupancyColor(occupancyPercentage),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    occupancyPercentage > 50
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    size: 14.sp,
                    color: _getOccupancyTextColor(occupancyPercentage),
                  ),
                  4.w.pw,
                  Text(
                    '${occupancyPercentage.toStringAsFixed(1)}% Occupied',
                    style: AppTextStyles.bodySmall(context).copyWith(
                      color: _getOccupancyTextColor(occupancyPercentage),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getOccupancyColor(double percentage) {
    if (percentage == 0) {
      return const Color(0xFFE8F5E9); // Light green
    } else if (percentage < 30) {
      return const Color(0xFFFFF3E0); // Light orange
    } else if (percentage < 70) {
      return const Color(0xFFFFEBEE); // Light red
    } else {
      return const Color(0xFFFFCDD2); // Red
    }
  }

  Color _getOccupancyTextColor(double percentage) {
    if (percentage == 0) {
      return const Color(0xFF2E7D32); // Dark green
    } else if (percentage < 30) {
      return const Color(0xFFE65100); // Dark orange
    } else if (percentage < 70) {
      return const Color(0xFFC62828); // Dark red
    } else {
      return const Color(0xFFB71C1C); // Darker red
    }
  }
}
