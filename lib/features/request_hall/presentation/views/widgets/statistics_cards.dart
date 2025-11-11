import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/helper/extensions.dart';

class StatisticsCards extends StatelessWidget {
  final String currentFilter;
  final int totalCount;
  final int pendingCount;
  final int assignedCount;
  final int rejectedCount;
  final Function(String) onFilterChanged;

  const StatisticsCards({
    super.key,
    required this.currentFilter,
    required this.totalCount,
    required this.pendingCount,
    required this.assignedCount,
    required this.rejectedCount,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildStatCard(
          context: context,
          title: 'Total Requests',
          count: totalCount.toString(),
          color: AppColors.primaryBlue,
          icon: Icons.bar_chart,
          isSelected: currentFilter == 'all',
          onTap: () => onFilterChanged('all'),
        ),
        24.pw,
        _buildStatCard(
          context: context,
          title: 'Pending',
          count: pendingCount.toString(),
          color: Colors.orange,
          icon: Icons.access_time,
          isSelected: currentFilter == 'pending',
          onTap: () => onFilterChanged('pending'),
        ),
        24.pw,
        _buildStatCard(
          context: context,
          title: 'Assigned',
          count: assignedCount.toString(),
          color: AppColors.success,
          icon: Icons.check_circle,
          isSelected: currentFilter == 'assigned',
          onTap: () => onFilterChanged('assigned'),
        ),
        24.pw,
        _buildStatCard(
          context: context,
          title: 'Rejected',
          count: rejectedCount.toString(),
          color: AppColors.error,
          icon: Icons.cancel,
          isSelected: currentFilter == 'rejected',
          onTap: () => onFilterChanged('rejected'),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required String title,
    required String count,
    required Color color,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 151.h,
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            border: Border.all(
              color: isSelected ? color : const Color(0xFFCECECE),
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.bodyMedium(
                        context,
                      ).copyWith(color: const Color(0xFF7E7E7E)),
                    ),
                    8.ph,
                    Text(
                      count,
                      style: AppTextStyles.titleMedium(
                        context,
                      ).copyWith(color: AppColors.black),
                    ),
                  ],
                ),
                Container(
                  width: 64.w,
                  height: 64.h,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(icon, color: color, size: 32.w),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
