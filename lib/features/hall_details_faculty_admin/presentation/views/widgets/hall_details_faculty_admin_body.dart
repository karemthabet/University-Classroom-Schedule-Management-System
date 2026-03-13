import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/features/hall_details_faculty_admin/presentation/views/widgets/hall_details_table.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class HallDetailsFacultyAdminBody extends StatelessWidget {
  final Map<String, dynamic> hall;

  const HallDetailsFacultyAdminBody({super.key, required this.hall});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBreadcrumb(context),

          24.h.ph,

          Text(
            hall['name'],
            style: AppTextStyles.displayMedium(
              context,
            ).copyWith(color: const Color(0xFF061023)),
          ),

          32.h.ph,

          _buildHallDetailsGrid(context),

          32.h.ph,

          _buildScheduleSection(context),
        ],
      ),
    );
  }

  Widget _buildBreadcrumb(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Text(
            AppLocalizations.of(context)!.allHalls,
            style: AppTextStyles.bodyLarge(
              context,
            ).copyWith(color: const Color(0xFF061023)),
          ),
        ),
        8.w.pw,
        Text(
          '/',
          style: AppTextStyles.bodyLarge(
            context,
          ).copyWith(color: const Color(0xFF061023)),
        ),
        8.w.pw,
        Text(
          hall['name'],
          style: AppTextStyles.bodyLarge(context).copyWith(
            color: const Color(0xFF12527F),
            decoration: TextDecoration.underline,
          ),
        ),
      ],
    );
  }

  Widget _buildHallDetailsGrid(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildDetailItem(
            icon: Icons.people,
            label: AppLocalizations.of(context)!.capacity1,
            value: hall['capacity'],
            context: context,
          ),

          _buildDetailItem(
            icon: Icons.door_front_door,
            label: 'Type:',
            value: hall['type'],
            context: context,
          ),

          _buildDetailItem(
            icon: Icons.school,
            label: 'Faculty:',
            value: hall['faculty'],
            context: context,
          ),

          _buildDetailItem(
            icon: Icons.location_on,
            label: 'Location:',
            value: hall['location'],
            context: context,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    required BuildContext context,
  }) {
    return Row(
      children: [
        Icon(icon, size: 24.sp, color: const Color(0xFF7E7E7E)),
        8.w.pw,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.bodyLarge(context).copyWith(
                color: const Color(0xFF7E7E7E),
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              value,
              style: AppTextStyles.bodyLarge(context).copyWith(
                color: const Color(0xFF061023),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildScheduleSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.schedule,
          style: AppTextStyles.titleLarge(context).copyWith(
            color: const Color(0xFF061023),
            fontWeight: FontWeight.w500,
          ),
        ),

        24.h.ph,

        HallDetailsTable(),
      ],
    );
  }
}
