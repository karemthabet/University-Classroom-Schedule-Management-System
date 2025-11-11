import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/helper/extensions.dart';

class CreateScheduleButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String buttonText;

  const CreateScheduleButton({
    super.key,
    required this.onPressed,
    this.buttonText = 'Add To Schedule',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8.r),
          onTap: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, size: 24.sp, color: AppColors.white),
              8.w.pw,
              Text(
                buttonText,
                style: AppTextStyles.titleMedium(
                  context,
                ).copyWith(color: AppColors.white, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
