import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/widgets/schedules_table.dart';
import 'package:whatsapp/core/helper/extensions.dart';

class SchedulesBody extends StatelessWidget {
  const SchedulesBody({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;
    final bool isTablet = MediaQuery.of(context).size.width < 1024;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16.w : 24.w,
        vertical: isMobile ? 16.h : 24.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageTitle(context, isMobile),

          isMobile ? 24.h.ph : 32.h.ph,

          _buildTermTitle(context, isMobile),

          isMobile ? 24.h.ph : 32.h.ph,

          _buildScheduleTableContainer(context, isMobile, isTablet),
        ],
      ),
    );
  }

  Widget _buildPageTitle(BuildContext context, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Schedules',
          style: isMobile
              ? AppTextStyles.displayMedium(
                  context,
                ).copyWith(color: AppColors.black, fontSize: 24.sp)
              : AppTextStyles.displayMedium(
                  context,
                ).copyWith(color: AppColors.black),
        ),
        isMobile ? 4.h.ph : 8.h.ph,
        Text(
          'Complete weekly schedule for all halls',
          style: isMobile
              ? AppTextStyles.bodyMedium(context).copyWith(
                  color: AppColors.greyDark,
                  fontWeight: FontWeight.w500,
                )
              : AppTextStyles.bodyLarge(context).copyWith(
                  color: AppColors.greyDark,
                  fontWeight: FontWeight.w500,
                ),
        ),
      ],
    );
  }

  Widget _buildTermTitle(BuildContext context, bool isMobile) {
    return Center(
      child: Text(
        'First Term Schedule',
        style: isMobile
            ? AppTextStyles.displayMedium(
                context,
              ).copyWith(color: AppColors.black, fontSize: 20.sp)
            : AppTextStyles.displayMedium(
                context,
              ).copyWith(color: AppColors.black, fontSize: 24.sp),
      ),
    );
  }

  Widget _buildScheduleTableContainer(
    BuildContext context,
    bool isMobile,
    bool isTablet,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 12.w : 20.w),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: SchedulesTable(isMobile: isMobile, isTablet: isTablet),
    );
  }
}
