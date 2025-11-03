import 'package:flutter/material.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/widgets/app_drop_down_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';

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
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: Colors.white,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Edit Hall",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.close, color: Colors.black54),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: CustomTextFormField(
                        controller: hallNameController,
                        hintText: "Enter name",
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppDropdownField<String>(
                        backgroundColor: AppColors.white,
                        hintText: "All Capacity",
                        value: selectedCapacity,
                        items: ["50", "100", "200"]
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
                const SizedBox(height: 16),

                // Fields Row 2
                Row(
                  children: [
                    Expanded(
                      child: AppDropdownField<String>(
                        backgroundColor: AppColors.white,
                        hintText: "All types",
                        value: selectedType,
                        items: ["Lecture", "Lab", "Seminar"]
                            .map(
                              (t) => DropdownMenuItem(value: t, child: Text(t)),
                            )
                            .toList(),
                        onChanged: onTypeChanged,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppDropdownField<String>(
                        backgroundColor: AppColors.white,
                        hintText: "Search for faculty",
                        value: selectedFaculty,
                        items: ["Science", "Engineering", "Medicine"]
                            .map(
                              (f) => DropdownMenuItem(value: f, child: Text(f)),
                            )
                            .toList(),
                        onChanged: onFacultyChanged,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomTextFormField(
                  controller: locationController,
                  hintText: "Location name",
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: GeneralButton(
                        text: "Cancel",
                        backgroundColor: const Color(0xffF3F3F3),
                        textColor: Colors.black,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GeneralButton(
                        text: "Save Changes",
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
