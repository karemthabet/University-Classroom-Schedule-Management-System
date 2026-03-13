import 'package:flutter/material.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    this.controller,
    this.onSaved,
    this.validator,
    this.hintText,
    this.textInputType = TextInputType.text,
    this.focusNode,
    this.obscureColor = Colors.grey,
    this.textStyle,
    this.hintStyle,
    this.border,
    this.focusedBorder,
    this.enabledBorder,
    // 👇 إضافات جديدة
    this.textInputAction,
    this.onFieldSubmitted,
  });

  final TextEditingController? controller;
  final Function(String?)? onSaved;
  final String? Function(String?)? validator;
  final String? hintText;
  final TextInputType textInputType;
  final FocusNode? focusNode;
  final Color obscureColor;
  final TextStyle? textStyle;
  final TextStyle? hintStyle;
  final InputBorder? border;
  final InputBorder? focusedBorder;
  final InputBorder? enabledBorder;

  /// 👇 إضافات جديدة للتحكم في الكيبورد
  final TextInputAction? textInputAction;
  final Function(String)? onFieldSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      keyboardType: widget.textInputType,
      obscureText: !isPasswordVisible,
      cursorColor: widget.obscureColor,
      textInputAction: widget.textInputAction, // 👈 علشان نقدر نستخدم Next/Done
      onFieldSubmitted: widget.onFieldSubmitted, // 👈 ينفذ الأكشن عند الضغط
      style:
          widget.textStyle ??
          theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
      decoration: InputDecoration(
        hintText: widget.hintText ?? AppLocalizations.of(context)!.password,
        hintStyle:
            widget.hintStyle ??
            theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey,
              fontSize: 14,
            ),
        border:
            widget.border ??
            OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder:
            widget.focusedBorder ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: widget.obscureColor, width: 1.5),
            ),
        enabledBorder:
            widget.enabledBorder ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.grey),
            ),
        suffixIcon: IconButton(
          splashRadius: 20,
          onPressed: () {
            setState(() {
              isPasswordVisible = !isPasswordVisible;
            });
          },
          icon: Icon(
            isPasswordVisible ? Icons.visibility : Icons.visibility_off,
            color: widget.obscureColor,
          ),
        ),
      ),
      validator:
          widget.validator ??
          (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter ${widget.hintText ?? AppLocalizations.of(context)!.password}';
            }
            return null;
          },
      onSaved: widget.onSaved,
    );
  }
}
