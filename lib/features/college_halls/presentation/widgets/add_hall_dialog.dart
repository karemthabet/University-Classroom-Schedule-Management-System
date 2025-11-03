import 'package:flutter/material.dart';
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 600, // 👈 هنا بتحددي أقصى عرض للدايلوج
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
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
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: buildLabeledField(
                          label: 'Hall Name',
                          child: CustomTextFormField(
                            controller: hallNameController,
                            hintText: 'Enter name',
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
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
                  const SizedBox(height: 16),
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
                      const SizedBox(width: 16),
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
                  const SizedBox(height: 16),
                  buildLabeledField(
                    label: 'Location',
                    child: CustomTextFormField(
                      controller: locationController,
                      hintText: 'Location name',
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        width: 120,
                        child: GeneralButton(
                          text: 'Cancel',
                          backgroundColor: Colors.white,
                          textColor: AppColors.greyDark,
                          borderColor: AppColors.greyDark,
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 140,
                        child: AppButtons.withIcon(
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
          style: AppTextStyles.bodySmall(
            context,
          ).copyWith(fontWeight: FontWeight.w500, color: Colors.black87),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}
