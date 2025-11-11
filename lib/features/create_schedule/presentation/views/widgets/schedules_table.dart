import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/widgets/create_schedule_body.dart';

class SchedulesTable extends StatelessWidget {
  final bool isMobile;
  final bool isTablet;

  SchedulesTable({super.key, required this.isMobile, required this.isTablet});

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
    '01:20 - 02:10',
    '02:15 - 03:05',
    '03:05 - 03:55',
  ];

  Map<String, Map<int, List<String>>> _getScheduleData() {
    final Map<String, Map<int, List<String>>> tableData = {};

    for (final day in days) {
      tableData[day] = {};
    }

    for (final schedule in CreateScheduleBody.createdSchedules) {
      final day = schedule['day'];
      final hall = schedule['hall'];
      final time = schedule['time'];

      final hallNumber = hall.toString().replaceAll('Hall ', '');
      final periodIndex = periods.indexWhere((period) => period == time);

      if (periodIndex != -1 && tableData.containsKey(day)) {
        if (tableData[day]!.containsKey(periodIndex)) {
          tableData[day]![periodIndex]!.add(hallNumber);
        } else {
          tableData[day]![periodIndex] = [hallNumber];
        }
      }
    }

    return tableData;
  }

  @override
  Widget build(BuildContext context) {
    final scheduleData = _getScheduleData();

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: Table(
              border: TableBorder.all(color: const Color(0xffDEDEDE)),
              defaultColumnWidth: _getColumnWidth(isMobile, isTablet),
              children: [
                _buildHeaderRow(context, isMobile, isTablet),
                ...days.map(
                  (day) => _buildDayRow(
                    day,
                    scheduleData,
                    context,
                    isMobile,
                    isTablet,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  TableColumnWidth _getColumnWidth(bool isMobile, bool isTablet) {
    if (isMobile) {
      return const FixedColumnWidth(120);
    } else if (isTablet) {
      return const FixedColumnWidth(140);
    } else {
      return const FixedColumnWidth(155);
    }
  }

  TableRow _buildHeaderRow(BuildContext context, bool isMobile, bool isTablet) {
    final double headerHeight = isMobile ? 80.h : 109.h;
    final double padding = isMobile ? 16.h : 30.h;
    final double fontSize = isMobile ? 14.sp : 16.sp;

    return TableRow(
      children: [
        Container(
          height: headerHeight,
          padding: EdgeInsets.all(padding),
          child: const Text(''),
        ),
        ...periods
            .map(
              (period) => Container(
                height: headerHeight,
                padding: EdgeInsets.all(padding),
                child: Text(
                  _getShortenedPeriod(period, isMobile),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyLarge(
                    context,
                  ).copyWith(fontWeight: FontWeight.w400, fontSize: fontSize),
                ),
              ),
            )
            .toList(),
      ],
    );
  }

  TableRow _buildDayRow(
    String day,
    Map<String, Map<int, List<String>>> scheduleData,
    BuildContext context,
    bool isMobile,
    bool isTablet,
  ) {
    final double rowHeight = isMobile ? 120.h : 156.h;
    final double padding = isMobile ? 16.h : 30.h;
    final double fontSize = isMobile ? 14.sp : 16.sp;
    final double hallHeight = isMobile ? 24.h : 32.h;

    return TableRow(
      children: [
        Container(
          height: rowHeight,
          padding: EdgeInsets.all(padding),
          child: Center(
            child: Text(
              _getShortenedDay(day, isMobile),
              style: AppTextStyles.bodyLarge(
                context,
              ).copyWith(fontWeight: FontWeight.w400, fontSize: fontSize),
            ),
          ),
        ),
        ...List.generate(periods.length, (periodIndex) {
          final hallNumbers = scheduleData[day]?[periodIndex] ?? [];

          return Container(
            height: rowHeight,
            padding: EdgeInsets.all(isMobile ? 4.w : 8.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                ...hallNumbers
                    .map(
                      (hallNumber) => Padding(
                        padding: EdgeInsets.only(bottom: 2.h),
                        child: Container(
                          width: double.infinity,
                          height: hallHeight,
                          decoration: BoxDecoration(
                            color: const Color(0xFF306B94),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Center(
                            child: Text(
                              hallNumber,
                              style: AppTextStyles.bodyMedium(context).copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.white,
                                fontSize: isMobile ? 12.sp : 14.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
                if (hallNumbers.isEmpty) const SizedBox.shrink(),
              ],
            ),
          );
        }),
      ],
    );
  }

  String _getShortenedDay(String day, bool isMobile) {
    if (!isMobile) return day;

    switch (day) {
      case 'Saturday':
        return 'Sat';
      case 'Sunday':
        return 'Sun';
      case 'Monday':
        return 'Mon';
      case 'Tuesday':
        return 'Tue';
      case 'Wednesday':
        return 'Wed';
      case 'Thursday':
        return 'Thu';
      default:
        return day;
    }
  }

  String _getShortenedPeriod(String period, bool isMobile) {
    if (!isMobile) return period;

    final parts = period.split(' - ');
    if (parts.length == 2) {
      return '${parts[0]}\n${parts[1]}';
    }
    return period;
  }
}
