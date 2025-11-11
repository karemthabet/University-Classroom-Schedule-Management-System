import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';

class HallDetailsTable extends StatelessWidget {
  HallDetailsTable({super.key});

  final List<String> days = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
  ];

  final List<String> periods = [
    '08:45 - 09:35',
    '09:35 - 10:25',
    '10:30 - 11:20',
    '11:20 - 12:10',
    '12:30 - 01:20',
  ];

  final Map<String, Map<int, String>> schedule = {
    'Saturday': {
      0: 'Mathematics I\nDr. Ali',
      2: 'Mathematics I\nDr. Ali',
      3: 'Mathematics I\nDr. Ali',
    },
    'Sunday': {1: 'Mathematics I\nDr. Ali'},
    'Monday': {1: 'Mathematics I\nDr. Ali', 4: 'Mathematics I\nDr. Ali'},
    'Tuesday': {},
    'Wednesday': {},
    'Thursday': {},
  };

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Table(
          border: TableBorder.all(color: const Color(0xffDEDEDE)),
          defaultColumnWidth: FixedColumnWidth(155.w),
          children: [
            TableRow(
              children: [
                Container(
                  padding: EdgeInsets.all(30.h),
                  child: const Text(
                    '',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                ...periods.map(
                  (p) => Container(
                    padding: EdgeInsets.all(30.h),
                    child: Text(
                      p,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium(context),
                    ),
                  ),
                ),
              ],
            ),
            ...days.map((day) {
              return TableRow(
                children: [
                  Container(
                    padding: EdgeInsets.all(24.h),
                    child: Text(day, style: AppTextStyles.titleLarge(context)),
                  ),
                  ...List.generate(periods.length, (index) {
                    final cellText = schedule[day]?[index] ?? '';
                    return Padding(
                      padding: EdgeInsets.all(12.h),
                      child: Container(
                        decoration: BoxDecoration(
                          color: cellText.isEmpty
                              ? Colors.transparent
                              : AppColors.primaryBlue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.all(16.h),
                        child: Text(
                          cellText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: cellText.isEmpty
                                ? Colors.black
                                : Colors.white,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
