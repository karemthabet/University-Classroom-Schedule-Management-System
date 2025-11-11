import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/helper/extensions.dart';

class RequestCard extends StatelessWidget {
  final Map<String, dynamic> request;

  const RequestCard({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6F7),
        border: Border(
          left: BorderSide(color: request['borderColor'], width: 12.w),
        ),
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(16.r),
          bottomRight: Radius.circular(16.r),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            right: BorderSide(color: const Color(0xFFCECECE)),
            top: BorderSide(color: const Color(0xFFCECECE)),
            bottom: BorderSide(color: const Color(0xFFCECECE)),
          ),
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(16.r),
            bottomRight: Radius.circular(16.r),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            children: [
              _buildHeader(context),
              32.ph,
              _buildDetails(context),
              24.ph,
              _buildMessageBox(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            request['title'],
            style: AppTextStyles.titleMedium(
              context,
            ).copyWith(color: AppColors.black),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        16.pw,
        Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: request['statusColor'].withOpacity(0.1),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Text(
                request['status'],
                style: AppTextStyles.bodyMedium(context).copyWith(
                  color: request['statusColor'],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            16.pw,
            Text(
              request['date'],
              style: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: const Color(0xFF7E7E7E)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetails(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildDetailItem(
          context: context,
          icon: Icons.people,
          label: 'Capacity:',
          value: request['capacity'],
        ),
        _buildDetailItem(
          context: context,
          icon: Icons.meeting_room,
          label: 'Type:',
          value: request['type'],
        ),
        _buildDetailItem(
          context: context,
          icon: Icons.access_time,
          label: 'Time:',
          value: request['time'],
        ),
        _buildDetailItem(
          context: context,
          icon: Icons.calendar_today,
          label: 'Day:',
          value: request['day'],
        ),
      ],
    );
  }

  Widget _buildDetailItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF7E7E7E), size: 40.w),
        8.ph,
        Text(
          label,
          style: AppTextStyles.bodyMedium(
            context,
          ).copyWith(color: const Color(0xFF7E7E7E)),
        ),
        4.ph,
        Text(
          value,
          style: AppTextStyles.bodyMedium(
            context,
          ).copyWith(color: AppColors.black),
        ),
      ],
    );
  }

  Widget _buildMessageBox(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: request['showAssigned']
            ? const Color(0xFFF0FDF4)
            : const Color(0xFFFFF0F0),
        border: Border.all(
          color: request['showAssigned'] ? AppColors.success : AppColors.error,
        ),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: request['showAssigned']
          ? Row(
              children: [
                Text(
                  'Assigned Hall: ',
                  style: AppTextStyles.bodyMedium(
                    context,
                  ).copyWith(color: const Color(0xFF7E7E7E)),
                ),
                Text(
                  request['assignedHall'],
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    color: AppColors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            )
          : Text(
              request['message'],
              style: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: const Color(0xFF7E7E7E)),
            ),
    );
  }
}
