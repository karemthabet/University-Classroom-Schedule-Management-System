import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/features/request_hall/data/request_manager.dart';

class RequestHallBody extends StatefulWidget {
  const RequestHallBody({super.key});

  @override
  State<RequestHallBody> createState() => _RequestHallBodyState();
}

class _RequestHallBodyState extends State<RequestHallBody> {
  String? selectedCapacity;
  String? selectedType;
  String? selectedDay;
  String? selectedTime;

  final List<String> capacities = ['50', '100', '150', '200', '250+'];
  final List<String> types = [
    'Lecture Hall',
    'Lab',
    'Conference Room',
    'Auditorium',
  ];
  final List<String> days = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
  ];
  final List<String> timeSlots = [
    '8:00 - 9:40',
    '9:50 - 11:30',
    '11:40 - 13:20',
    '13:30 - 15:10',
    '15:20 - 17:00',
  ];

  void _submitRequest() {
    if (selectedCapacity == null ||
        selectedType == null ||
        selectedDay == null ||
        selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please fill all fields',
            style: AppTextStyles.bodyMedium(context),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final newRequest = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': 'Request Hall for $selectedType',
      'status': 'Pending',
      'statusColor': Colors.orange,
      'borderColor': Colors.orange,
      'capacity': selectedCapacity!,
      'type': selectedType!,
      'time': selectedTime!,
      'day': selectedDay!,
      'date': 'Today',
      'message': 'Waiting for admin approval',
      'showAssigned': false,
    };

    RequestManager().addRequest(newRequest);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Request submitted successfully!',
          style: AppTextStyles.bodyMedium(context),
        ),
        backgroundColor: AppColors.success,
      ),
    );

    setState(() {
      selectedCapacity = null;
      selectedType = null;
      selectedDay = null;
      selectedTime = null;
    });
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.titleMedium(
            context,
          ).copyWith(color: AppColors.black),
        ),
        8.ph,
        Container(
          width: 1060.w,
          height: 56.h,
          decoration: BoxDecoration(
            color: const Color(0xFFF2F1F1),
            border: Border.all(color: const Color(0xFFCECECE)),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: DropdownButtonFormField<String>(
            value: value,
            onChanged: onChanged,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
              hintText: hint,
              hintStyle: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: const Color(0xFF7E7E7E)),
            ),
            items: items.map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item,
                  style: AppTextStyles.bodyMedium(
                    context,
                  ).copyWith(color: AppColors.black),
                ),
              );
            }).toList(),
            icon: Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: const Icon(
                Icons.arrow_drop_down,
                color: Color(0xFF7E7E7E),
              ),
            ),
          ),
        ),
        24.ph,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'New Hall Request',
                style: AppTextStyles.titleLarge(
                  context,
                ).copyWith(color: AppColors.black, fontSize: 24.sp),
              ),
              12.ph,
              Text(
                'Request a new hall from administration',
                style: AppTextStyles.bodyMedium(
                  context,
                ).copyWith(color: const Color(0xFF7E7E7E)),
              ),
            ],
          ),
          32.ph,

          Container(
            width: double.infinity,
            padding: EdgeInsets.all(32.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9F9),
              border: Border.all(color: const Color(0xFFCECECE)),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              children: [
                _buildDropdown(
                  label: 'Capacity',
                  value: selectedCapacity,
                  items: capacities,
                  onChanged: (value) =>
                      setState(() => selectedCapacity = value),
                  hint: 'Choose Capacity',
                ),

                _buildDropdown(
                  label: 'Types',
                  value: selectedType,
                  items: types,
                  onChanged: (value) => setState(() => selectedType = value),
                  hint: 'Choose Type',
                ),

                _buildDropdown(
                  label: 'Day',
                  value: selectedDay,
                  items: days,
                  onChanged: (value) => setState(() => selectedDay = value),
                  hint: 'Choose Day',
                ),

                _buildDropdown(
                  label: 'Time Period',
                  value: selectedTime,
                  items: timeSlots,
                  onChanged: (value) => setState(() => selectedTime = value),
                  hint: 'Choose Time',
                ),
              ],
            ),
          ),
          32.ph,

          Center(
            child: Container(
              width: 1060.w,
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: SizedBox(
                width: double.infinity,
                height: 56.h,
                child: ElevatedButton(
                  onPressed: _submitRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text(
                    'Send Request',
                    style: AppTextStyles.bodyLarge(context).copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
