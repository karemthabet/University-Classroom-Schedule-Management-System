import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/widgets/form_container.dart'; // ADD THIS
import 'package:whatsapp/core/helper/extensions.dart';

class CreateScheduleBody extends StatefulWidget {
  const CreateScheduleBody({super.key});

  static List<Map<String, dynamic>> createdSchedules = [];

  @override
  State<CreateScheduleBody> createState() => _CreateScheduleBodyState();
}

class _CreateScheduleBodyState extends State<CreateScheduleBody> {
  String? selectedHall;
  String? selectedDay;
  String? selectedTime;
  String? selectedInstructor;
  String? selectedType;
  String? selectedCapacity;

  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _courseNameController = TextEditingController();

  final List<String> halls = [
    'Hall 1101',
    'Hall 1102',
    'Hall 1103',
    'Hall 1104',
  ];
  final List<String> days = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
  ];
  final List<String> times = [
    '08:45 - 09:35',
    '09:35 - 10:25',
    '10:30 - 11:20',
    '11:20 - 12:10',
    '12:30 - 01:20',
    '01:20 - 02:10',
    '02:15 - 03:05',
    '03:05 - 03:55',
  ];
  final List<String> instructors = [
    'Dr. Ali',
    'Dr. Mohamed',
    'Dr. Ahmed',
    'Dr. Sarah',
  ];
  final List<String> types = ['Lecture', 'Lab', 'Tutorial', 'Seminar'];
  final List<String> capacities = ['50', '100', '200', '300', '500'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPageTitle(context),
          32.h.ph,
          // USE THE SEPARATE FORM CONTAINER
          FormContainer(
            subjectController: _subjectController,
            courseNameController: _courseNameController,
            selectedCapacity: selectedCapacity,
            selectedType: selectedType,
            selectedDay: selectedDay,
            selectedTime: selectedTime,
            selectedHall: selectedHall,
            selectedInstructor: selectedInstructor,
            capacities: capacities,
            types: types,
            days: days,
            times: times,
            halls: halls,
            instructors: instructors,
            onCapacityChanged: (value) =>
                setState(() => selectedCapacity = value),
            onTypeChanged: (value) => setState(() => selectedType = value),
            onDayChanged: (value) => setState(() => selectedDay = value),
            onTimeChanged: (value) => setState(() => selectedTime = value),
            onHallChanged: (value) => setState(() => selectedHall = value),
            onInstructorChanged: (value) =>
                setState(() => selectedInstructor = value),
            onAddSchedule: _addSchedule,
          ),
        ],
      ),
    );
  }

  Widget _buildPageTitle(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create Schedule',
          style: AppTextStyles.displayMedium(
            context,
          ).copyWith(color: AppColors.black),
        ),
        8.h.ph,
        Text(
          'Add halls to the weekly schedule',
          style: AppTextStyles.bodyLarge(
            context,
          ).copyWith(color: AppColors.greyDark, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  void _addSchedule() {
    if (_validateForm()) {
      final newSchedule = {
        'subject': _subjectController.text,
        'capacity': selectedCapacity,
        'type': selectedType,
        'day': selectedDay,
        'time': selectedTime,
        'hall': selectedHall,
        'courseName': _courseNameController.text,
        'instructor': selectedInstructor,
      };

      CreateScheduleBody.createdSchedules.add(newSchedule);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Schedule Added Successfully! Go to Schedules tab to view.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      _clearForm();
    }
  }

  bool _validateForm() {
    if (_subjectController.text.isEmpty) {
      _showError('Please enter subject name');
      return false;
    }
    if (selectedCapacity == null) {
      _showError('Please select capacity');
      return false;
    }
    if (selectedType == null) {
      _showError('Please select type');
      return false;
    }
    if (selectedDay == null) {
      _showError('Please select day');
      return false;
    }
    if (selectedTime == null) {
      _showError('Please select time period');
      return false;
    }
    if (selectedHall == null) {
      _showError('Please select available hall');
      return false;
    }
    if (_courseNameController.text.isEmpty) {
      _showError('Please enter course name');
      return false;
    }
    if (selectedInstructor == null) {
      _showError('Please select instructor');
      return false;
    }
    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _clearForm() {
    setState(() {
      _subjectController.clear();
      selectedCapacity = null;
      _courseNameController.clear();
      selectedType = null;
      selectedDay = null;
      selectedTime = null;
      selectedHall = null;
      selectedInstructor = null;
    });
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _courseNameController.dispose();
    super.dispose();
  }
}
