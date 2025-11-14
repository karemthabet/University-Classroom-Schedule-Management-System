import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

class CustomHallDetailsCard extends StatelessWidget {
  const CustomHallDetailsCard({
    super.key,
    this.onPressed,
    required this.hallInfo,
  });

  final HallInfo hallInfo;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTextStyles.titleMedium(
      context,
    ).copyWith(fontWeight: FontWeight.w500, color: Colors.black87);

    final valueStyle = AppTextStyles.bodyMedium(
      context,
    ).copyWith(color: Colors.grey[700], fontWeight: FontWeight.w400);

    Widget infoRow(String iconPath, String label, String value) {
      return Row(
        children: [
          SvgPicture.asset(
            iconPath,
            width: 18.w,
            height: 18.h,
            colorFilter: const ColorFilter.mode(
              Colors.black54,
              BlendMode.srcIn,
            ),
          ),
          8.w.pw,
          Text('$label: ', style: labelStyle),
          4.w.pw,
          Expanded(
            child: Text(
              value,
              style: valueStyle,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return Container(
      padding: EdgeInsets.all(24.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hall ${hallInfo.hallNumber}',
            style: AppTextStyles.titleLarge(
              context,
            ).copyWith(fontWeight: FontWeight.bold, color: Colors.black),
          ),
          16.ph,
          Padding(
            padding: EdgeInsets.all(8.h),
            child: Column(
              children: [
                infoRow(
                  'assets/icons/users.svg',
                  'Capacity',
                  hallInfo.capacity,
                ),
                16.h.ph,
                infoRow('assets/icons/type.svg', 'Type', hallInfo.type),
                16.h.ph,
                infoRow(
                  'assets/icons/faculty.svg',
                  'Faculty',
                  hallInfo.faculty,
                ),
                16.h.ph,
                infoRow(
                  'assets/icons/location.svg',
                  'Location',
                  hallInfo.location,
                ),
              ],
            ),
          ),
          18.h.ph,
          // Center(
          //   child: GeneralButton(
          //     height: 56.h,
          //     text: 'View',
          //     width: 170.w,
          //     isFullWidth: false,
          //     onPressed: onPressed,
          //   ),
          // ),
        ],
      ),
    );
  }
}
