import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/widgets/custom_input_field.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/widgets/custom_drop_down.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/widgets/create_schedule_button.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class FormContainer extends StatelessWidget {
  final TextEditingController subjectController;
  final TextEditingController courseNameController;
  final String? selectedCapacity;
  final String? selectedType;
  final String? selectedDay;
  final String? selectedTime;
  final String? selectedHall;
  final String? selectedInstructor;
  final List<String> capacities;
  final List<String> types;
  final List<String> days;
  final List<String> times;
  final List<String> halls;
  final List<String> instructors;
  final Function(String?) onCapacityChanged;
  final Function(String?) onTypeChanged;
  final Function(String?) onDayChanged;
  final Function(String?) onTimeChanged;
  final Function(String?) onHallChanged;
  final Function(String?) onInstructorChanged;
  final VoidCallback onAddSchedule;

  const FormContainer({
    super.key,
    required this.subjectController,
    required this.courseNameController,
    required this.selectedCapacity,
    required this.selectedType,
    required this.selectedDay,
    required this.selectedTime,
    required this.selectedHall,
    required this.selectedInstructor,
    required this.capacities,
    required this.types,
    required this.days,
    required this.times,
    required this.halls,
    required this.instructors,
    required this.onCapacityChanged,
    required this.onTypeChanged,
    required this.onDayChanged,
    required this.onTimeChanged,
    required this.onHallChanged,
    required this.onInstructorChanged,
    required this.onAddSchedule,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(32.w),
      decoration: BoxDecoration(
        color: const Color.fromARGB(188, 255, 255, 255),
        border: Border.all(color: AppColors.outlineInputBorder),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          CustomInputField(
            label: AppLocalizations.of(context)!.subjectName,
            hintText: AppLocalizations.of(context)!.enterSubjectName,
            controller: subjectController,
          ),
          32.h.ph,
          Row(
            children: [
              Expanded(
                child: _buildDropdownField(
                  context: context,
                  label: AppLocalizations.of(context)!.capacity,
                  value: selectedCapacity,
                  hintText: AppLocalizations.of(context)!.selectCapacity,
                  items: capacities,
                  onChanged: onCapacityChanged,
                ),
              ),
              39.w.pw,
              Expanded(
                child: _buildDropdownField(
                  context: context,
                  label: AppLocalizations.of(context)!.types,
                  value: selectedType,
                  hintText: AppLocalizations.of(context)!.selectType,
                  items: types,
                  onChanged: onTypeChanged,
                ),
              ),
            ],
          ),
          32.h.ph,
          Row(
            children: [
              Expanded(
                child: _buildDropdownField(
                  context: context,
                  label: AppLocalizations.of(context)!.day,
                  value: selectedDay,
                  hintText: 'Select day',
                  items: days,
                  onChanged: onDayChanged,
                ),
              ),
              39.w.pw,
              Expanded(
                child: _buildDropdownField(
                  context: context,
                  label: AppLocalizations.of(context)!.timePeriod,
                  value: selectedTime,
                  hintText: AppLocalizations.of(context)!.selectTimePeriod,
                  items: times,
                  onChanged: onTimeChanged,
                ),
              ),
            ],
          ),
          32.h.ph,
          _buildDropdownField(
            context: context,
            label: AppLocalizations.of(context)!.selectAvailableHall,
            value: selectedHall,
            hintText: 'Select hall',
            items: halls,
            onChanged: onHallChanged,
          ),
          32.h.ph,
          Row(
            children: [
              Expanded(
                child: CustomInputField(
                  label: AppLocalizations.of(context)!.courseName,
                  hintText: AppLocalizations.of(context)!.enterCourseName,
                  controller: courseNameController,
                ),
              ),
              39.w.pw,
              Expanded(
                child: _buildDropdownField(
                  context: context,
                  label: AppLocalizations.of(context)!.instructorName,
                  value: selectedInstructor,
                  hintText: AppLocalizations.of(context)!.selectInstructor,
                  items: instructors,
                  onChanged: onInstructorChanged,
                ),
              ),
            ],
          ),
          48.h.ph,
          CreateScheduleButton(
            onPressed: onAddSchedule,
            buttonText: AppLocalizations.of(context)!.addToSchedule,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required BuildContext context,
    required String label,
    required String? value,
    required String hintText,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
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
        CustomDropdown(
          value: value,
          hintText: hintText,
          items: items,
          onChanged: onChanged,
          width: double.infinity,
        ),
      ],
    );
  }
}
