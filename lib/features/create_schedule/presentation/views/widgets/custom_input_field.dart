import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/helper/extensions.dart';

class CustomInputField extends StatelessWidget {
  final String label;
  final String hintText;
  final TextEditingController? controller;
  final Function(String)? onChanged;
  final double? width;

  const CustomInputField({
    super.key,
    required this.label,
    required this.hintText,
    this.controller,
    this.onChanged,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.titleMedium(
            context,
          ).copyWith(color: AppColors.black, fontWeight: FontWeight.w500),
        ),
        8.h.ph,
        Container(
          width: width ?? double.infinity,
          height: 56.h,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.outlineInputBorder),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: AppTextStyles.bodyMedium(context).copyWith(
                color: AppColors.greyDark,
                fontWeight: FontWeight.w500,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
            ),
          ),
        ),
      ],
    );
  }
}
