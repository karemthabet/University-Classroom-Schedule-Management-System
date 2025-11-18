import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/app_drop_down_field.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';

class AddHallDialog extends StatefulWidget {
  const AddHallDialog({super.key});

  @override
  State<AddHallDialog> createState() => _AddHallDialogState();
}

class _AddHallDialogState extends State<AddHallDialog> {
  final _formKey = GlobalKey<FormState>();

  String? selectedType;
  String? selectedCapacity;
  String? selectedFaculty;

  final hallNameController = TextEditingController();
  final locationController = TextEditingController();

  final List<String> types = ['Lecture', 'Lab', 'Meeting'];
  final List<String> capacities = ['Small', 'Medium', 'Large'];
  final List<String> faculties = ['Engineering', 'Medicine', 'Science'];
  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 600.w),
        child: Padding(
          padding: EdgeInsets.all(24.h),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Add New Hall',
                        style: AppTextStyles.titleLarge(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.grey),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  32.h.ph,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: buildLabeledField(
                          label: 'Hall Name',
                          child: CustomTextFormField(
                            keyboardType: TextInputType.name,
                            controller: hallNameController,
                            hintText: 'Enter name',
                          ),
                        ),
                      ),
                      32.w.pw,
                      Expanded(
                        child: buildLabeledField(
                          label: 'Capacity',
                          child: AppDropdownField<String>(
                            backgroundColor: AppColors.white,
                            value: selectedCapacity,
                            hintText: 'All Capacity',
                            items: capacities
                                .map(
                                  (cap) => DropdownMenuItem(
                                    value: cap,
                                    child: Text(cap),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) =>
                                setState(() => selectedCapacity = val),
                          ),
                        ),
                      ),
                    ],
                  ),
                  24.h.ph,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: buildLabeledField(
                          label: 'Type',
                          child: AppDropdownField<String>(
                            backgroundColor: AppColors.white,
                            value: selectedType,
                            hintText: 'All types',
                            items: types
                                .map(
                                  (type) => DropdownMenuItem(
                                    value: type,
                                    child: Text(type),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) =>
                                setState(() => selectedType = val),
                          ),
                        ),
                      ),
                      32.w.pw,
                      Expanded(
                        child: buildLabeledField(
                          label: 'Faculty',
                          child: AppDropdownField<String>(
                            backgroundColor: AppColors.white,
                            value: selectedFaculty,
                            hintText: 'Search for faculty',
                            items: faculties
                                .map(
                                  (f) => DropdownMenuItem(
                                    value: f,
                                    child: Text(f),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) =>
                                setState(() => selectedFaculty = val),
                          ),
                        ),
                      ),
                    ],
                  ),
                  24.h.ph,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: buildLabeledField(
                          label: 'Location',
                          child: CustomTextFormField(
                            keyboardType: TextInputType.name,
                            controller: locationController,
                            hintText: 'Location name',
                          ),
                        ),
                      ),
                      32.w.pw,
                      const Expanded(child: SizedBox()),
                    ],
                  ),
                  32.h.ph,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 170.w,
                        child: GeneralButton(
                          height: 56,
                          borderRadius: 8,
                          text: 'Cancel',
                          backgroundColor: Colors.white,
                          textColor: AppColors.outlineInputBorder,
                          borderColor: AppColors.outlineInputBorder,
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      32.w.pw,
                      SizedBox(
                        width: 170.w,
                        child: AppButtons.withIcon(
                          height: 56,
                          borderRadius: 8,
                          text: 'Add Hall',
                          icon: Icons.add,
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              Navigator.pop(context);
                            }
                          },
                          backgroundColor: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildLabeledField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.titleLarge(
            context,
          ).copyWith(fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        8.h.ph,
        child,
      ],
    );
  }
}
