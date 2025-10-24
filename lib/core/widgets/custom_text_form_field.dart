import 'package:flutter/material.dart';
<<<<<<< HEAD
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
=======
import 'package:university_hall_system/core/utils/colors/app_colors.dart';
>>>>>>> login/AddNewAdmin

class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({
    super.key,
    this.controller,
    this.onSaved,
    this.validator,
    this.hintText = '',
    this.textInputType = TextInputType.text,
    this.suffixIcon,
    this.prefixIcon,
    this.maxLines = 1,
    this.enabled = true,
    this.textStyle,
    this.hintStyle,
    this.border,
    this.focusedBorder,
    this.enabledBorder,
    this.cursorColor,
    this.contentPadding,
    this.fillColor,
    this.filled = false,
    // 👇 إضافات جديدة
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  /// Basic field behavior
  final TextEditingController? controller;
  final Function(String?)? onSaved;
  final String? Function(String?)? validator;

  /// Visual customization
  final String hintText;
  final TextInputType textInputType;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final int maxLines;
  final bool enabled;

  /// Style customization
  final TextStyle? textStyle;
  final TextStyle? hintStyle;
  final InputBorder? border;
  final InputBorder? focusedBorder;
  final InputBorder? enabledBorder;
  final Color? cursorColor;
  final EdgeInsetsGeometry? contentPadding;
  final Color? fillColor;
  final bool filled;

  /// 👇 الخصائص الجديدة للتحكم في سلوك الكيبورد
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final Function(String)? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      enabled: enabled,
      controller: controller,
      focusNode: focusNode, // 👈 عشان نتحكم بالـ focus
      keyboardType: textInputType,
      textInputAction: textInputAction, // 👈 "next" أو "done"
      onFieldSubmitted: onFieldSubmitted, // 👈 لما يضغط المستخدم "next" أو "done"
      maxLines: maxLines,
      cursorColor: cursorColor ?? AppColors.primaryColor,
      style: textStyle ??
          theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
<<<<<<< HEAD
            fontSize: 14.sp,
=======
            fontSize: 14,
>>>>>>> login/AddNewAdmin
          ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: hintStyle ??
            theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey,
<<<<<<< HEAD
              fontSize: 14.sp,
=======
              fontSize: 14,
>>>>>>> login/AddNewAdmin
            ),
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        filled: filled,
        fillColor: fillColor,
        contentPadding: contentPadding ??
<<<<<<< HEAD
            EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        border: border ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
        focusedBorder: focusedBorder ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
=======
            EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: border ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
        focusedBorder: focusedBorder ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
>>>>>>> login/AddNewAdmin
              borderSide: const BorderSide(
                color: AppColors.primaryColor,
                width: 1.5,
              ),
            ),
        enabledBorder: enabledBorder ??
            OutlineInputBorder(
<<<<<<< HEAD
              borderRadius: BorderRadius.circular(12.r),
=======
              borderRadius: BorderRadius.circular(12),
>>>>>>> login/AddNewAdmin
              borderSide: const BorderSide(color: Colors.grey),
            ),
      ),
      validator: validator ??
          (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter $hintText';
            }
            return null;
          },
      onSaved: onSaved,
    );
  }
}
