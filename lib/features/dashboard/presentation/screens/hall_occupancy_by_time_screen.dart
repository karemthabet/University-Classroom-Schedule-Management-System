import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/constants/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/dashboard/data/models/building_model.dart';
import 'package:whatsapp/features/dashboard/presentation/widgets/hall_occupancy_chart.dart';

class HallOccupancyByTimeScreen extends StatelessWidget {
  const HallOccupancyByTimeScreen({
    super.key,
    this.onBack,
    required this.building,
  });
  final BuildingModel building;

  final VoidCallback? onBack;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            48.h.ph,
            Text('Dashboard', style: AppTextStyles.displayMedium(context)),
            12.h.ph,
            Text(
              'An Overview of University Hall Management System Statistics',
              style: AppTextStyles.bodyLarge(
                context,
              ).copyWith(color: const Color(0xff7E7E7E)),
            ),
            72.h.ph,
            CupertinoButton(
              onPressed: onBack,
              child: Container(
                width: 230.w,
                height: 56.h,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xffCECECE)),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    children: [
                      Icon(
                        Icons.arrow_back,
                        size: 18.sp,
                        color: AppColors.primaryTextColor,
                      ),
                      12.w.pw,
                      Text(
                        'Back to Building',
                        style: AppTextStyles.titleLarge(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            HallOccupancyChart(building: building),
          ],
        ),
      ),
    );
  }
}
