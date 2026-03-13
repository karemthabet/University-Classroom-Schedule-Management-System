import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/widgets/app_drop_down_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class EditHallPopup extends StatelessWidget {
  final TextEditingController hallNameController;
  final TextEditingController locationController;
  final String? selectedType;
  final String? selectedFaculty;
  final String? selectedCapacity;
  final Function(String?) onTypeChanged;
  final Function(String?) onFacultyChanged;
  final Function(String?) onCapacityChanged;
  final VoidCallback onSave;

  const EditHallPopup({
    super.key,
    required this.hallNameController,
    required this.locationController,
    this.selectedType,
    this.selectedFaculty,
    this.selectedCapacity,
    required this.onTypeChanged,
    required this.onFacultyChanged,
    required this.onCapacityChanged,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      backgroundColor: Colors.white,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 600.w),
        child: Padding(
          padding: EdgeInsets.all(24.h),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.editHall,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.close, color: Colors.black54),
                    ),
                  ],
                ),
                20.h.ph,
                Row(
                  children: [
                    Expanded(
                      child: CustomTextFormField(
                        onChanged: (value) => onCapacityChanged(value),
                        keyboardType: TextInputType.name,
                        controller: hallNameController,
                        hintText: AppLocalizations.of(context)!.enterName,
                      ),
                    ),
                    12.w.pw,
                    Expanded(
                      child: AppDropdownField<String>(
                        enabled: true,
                        backgroundColor: AppColors.white,
                        hintText: AppLocalizations.of(context)!.allCapacity,
                        value: selectedCapacity,
                        items: ['50', '100', '200']
                            .map(
                              (cap) => DropdownMenuItem(
                                value: cap,
                                child: Text(cap),
                              ),
                            )
                            .toList(),
                        onChanged: onCapacityChanged,
                      ),
                    ),
                  ],
                ),
                16.h.ph,
                Row(
                  children: [
                    Expanded(
                      child: AppDropdownField<String>(
                        enabled: true,
                        backgroundColor: AppColors.white,
                        hintText: 'All types',
                        value: selectedType,
                        items:
                            [
                                  AppLocalizations.of(context)!.lecture,
                                  AppLocalizations.of(context)!.lab,
                                  AppLocalizations.of(context)!.seminar,
                                ]
                                .map(
                                  (t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(t),
                                  ),
                                )
                                .toList(),
                        onChanged: onTypeChanged,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppDropdownField<String>(
                        enabled: true,
                        backgroundColor: AppColors.white,
                        hintText: AppLocalizations.of(
                          context,
                        )!.searchForFaculty,
                        value: selectedFaculty,
                        items:
                            [
                                  AppLocalizations.of(context)!.science,
                                  AppLocalizations.of(context)!.engineering,
                                  AppLocalizations.of(context)!.medicine,
                                ]
                                .map(
                                  (f) => DropdownMenuItem(
                                    value: f,
                                    child: Text(f),
                                  ),
                                )
                                .toList(),
                        onChanged: onFacultyChanged,
                      ),
                    ),
                  ],
                ),
                16.h.ph,
                CustomTextFormField(
                  onChanged: (value) => onCapacityChanged(value),
                  keyboardType: TextInputType.name,
                  controller: locationController,
                  hintText: AppLocalizations.of(context)!.locationName,
                ),
                24.h.ph,
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: GeneralButton(
                        text: AppLocalizations.of(context)!.cancel,
                        backgroundColor: const Color(0xffF3F3F3),
                        textColor: Colors.black,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    12.w.pw,
                    Expanded(
                      child: GeneralButton(
                        text: AppLocalizations.of(context)!.saveChanges,
                        backgroundColor: AppColors.primaryBlue,
                        onPressed: () {
                          Navigator.pop(context);
                          onSave();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
