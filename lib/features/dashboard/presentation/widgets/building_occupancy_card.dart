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
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      8.w.pw,
                      Expanded(
                        child: Text(
                          buildingName,
                          style: AppTextStyles.titleLarge(context),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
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
                        '$totalHalls Halls',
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
                '${occupancyPercentage.toStringAsFixed(1)}%',
                style: AppTextStyles.bodyLarge(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
