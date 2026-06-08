import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class HallDetailsTable extends StatelessWidget {
  HallDetailsTable({super.key});

  List<String> getDays(BuildContext context) => [
    AppLocalizations.of(context)!.saturday,
    AppLocalizations.of(context)!.sunday,
    AppLocalizations.of(context)!.monday,
    AppLocalizations.of(context)!.tuesday,
    AppLocalizations.of(context)!.wednesday,
    AppLocalizations.of(context)!.thursday,
  ];

  final List<String> periods = [
    '08:45 - 09:35',
    '09:35 - 10:25',
    '10:30 - 11:20',
    '11:20 - 12:10',
    '12:30 - 01:20',
  ];

  Map<String, Map<int, String>> getSchedule(BuildContext context) => {
    AppLocalizations.of(context)!.saturday: {
      0: 'Mathematics I\nDr. Ali',
      2: 'Mathematics I\nDr. Ali',
      3: 'Mathematics I\nDr. Ali',
    },
    AppLocalizations.of(context)!.sunday: {1: 'Mathematics I\nDr. Ali'},
    AppLocalizations.of(context)!.monday: {
      1: 'Mathematics I\nDr. Ali',
      4: 'Mathematics I\nDr. Ali',
    },
    AppLocalizations.of(context)!.tuesday: {},
    AppLocalizations.of(context)!.wednesday: {},
    AppLocalizations.of(context)!.thursday: {},
  };

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Table(
          border: TableBorder.all(color: const Color(0xffDEDEDE)),
          defaultColumnWidth: FixedColumnWidth(115.w),
          children: [
            TableRow(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
                  child: const Text(
                    '',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                ...periods.map(
                  (p) => Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
                    child: Text(
                      p,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall(context),
                    ),
                  ),
                ),
              ],
            ),
            ...getDays(context).map((day) {
              return TableRow(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
                    child: Text(day, style: AppTextStyles.titleMedium(context)),
                  ),
                  ...List.generate(periods.length, (index) {
                    final cellText = getSchedule(context)[day]?[index] ?? '';
                    return Padding(
                      padding: EdgeInsets.all(4.h),
                      child: Container(
                        decoration: BoxDecoration(
                          color: cellText.isEmpty
                              ? Colors.transparent
                              : AppColors.primaryBlue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
                        child: Text(
                          cellText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: cellText.isEmpty
                                ? Colors.black
                                : Colors.white,
                            fontSize: 11.sp,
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
