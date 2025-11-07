import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/general_button.dart';

class CustomFacultyCard extends StatelessWidget {
  final String name;
  final VoidCallback onView;
  final int halls;

  const CustomFacultyCard({
    super.key,
    required this.name,
    required this.halls,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
      child: Padding(
        padding: EdgeInsets.all(20.h),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  padding: EdgeInsets.all(12.h),
                  child: SvgPicture.asset('assets/icons/college.svg'),
                ),
                16.w.pw,
                Expanded(
                  child: Text(
                    name,
                    style: AppTextStyles.titleLarge(
                      context,
                    ).copyWith(color: const Color(0xff061023)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 32.h),

              child: Row(
                spacing: 16.w,
                //mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Halls:',
                    style: AppTextStyles.bodyLarge(
                      context,
                    ).copyWith(color: AppColors.greyDark),
                  ),
                  Text(
                    halls.toString(),
                    style: AppTextStyles.bodyLarge(context),
                  ),
                ],
              ),
            ),
            10.h.ph,
            GeneralButton(
              height: 56.h,
              text: 'View',
              width: 170.w,
              isFullWidth: false,
              onPressed: onView,
            ),
          ],
        ),
      ),
    );
  }
}
