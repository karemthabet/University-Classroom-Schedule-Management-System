import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/app_drop_down_field.dart';
import 'package:whatsapp/features/dashboard/presentation/widgets/build_pie_chart.dart';
import 'package:whatsapp/features/dashboard/presentation/widgets/building_occupancy_card.dart';

class BuildingOccupancySection extends StatefulWidget {
  const BuildingOccupancySection({super.key});

  @override
  State<BuildingOccupancySection> createState() =>
      _BuildingOccupancySectionState();
}

class _BuildingOccupancySectionState extends State<BuildingOccupancySection> {
  String selectedDay = 'Sunday';

  final List<String> days = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
  ];

  final buildings = [
    {
      'name': 'Building 1',
      'color': Colors.teal,
      'occupancy': '30%',
      'timeRanges': [
        '08:45 - 10:25',
        '10:30 - 12:10',
        '12:30 - 01:20',
        '01:20 - 02:10',
        '02:15 - 03:05',
        '03:05 - 03:55',
      ],
      'hallData': {
        'Hall 6006': [100, 0, 100, 100, 0, 100],
        'Hall 6026': [0, 100, 100, 100, 100, 100],
        'Hall 6106': [100, 100, 0, 100, 100, 0],
      },
    },
    {
      'name': 'Building 2',
      'color': Colors.purple,
      'occupancy': '20%',
      'timeRanges': [
        '08:45 - 10:25',
        '10:30 - 12:10',
        '12:30 - 01:20',
        '01:20 - 02:10',
        '02:15 - 03:05',
        '03:05 - 03:55',
      ],
      'hallData': {
        'Hall 6006': [100, 100, 0, 100, 0, 100],
        'Hall 6026': [0, 100, 100, 0, 100, 100],
        'Hall 6106': [100, 0, 100, 100, 100, 0],
      },
    },
    {
      'name': 'Building 3',
      'color': Colors.blue,
      'occupancy': '10%',
      'timeRanges': [
        '08:45 - 10:25',
        '10:30 - 12:10',
        '12:30 - 01:20',
        '01:20 - 02:10',
        '02:15 - 03:05',
        '03:05 - 03:55',
      ],
      'hallData': {
        'Hall 6006': [100, 0, 100, 100, 0, 100],
        'Hall 6026': [0, 100, 100, 0, 100, 100],
        'Hall 6106': [100, 100, 0, 100, 100, 0],
      },
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: const Color(0xffCECECE)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// TITLE + DROPDOWN
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Building Occupancy Rate',
                  style: AppTextStyles.titleMedium(context),
                ),
                SizedBox(
                  width: 125.w,
                  child: AppDropdownField<String>(
                    backgroundColor: Colors.white,
                    value: selectedDay,
                    hintText: 'Day',
                    hintStyle: AppTextStyles.bodyMedium(
                      context,
                    ).copyWith(color: AppColors.greyDark),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    items: days.map((day) {
                      return DropdownMenuItem<String>(
                        value: day,
                        child: Text(
                          day,
                          style: AppTextStyles.bodyMedium(
                            context,
                          ).copyWith(color: Colors.black),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedDay = value!;
                      });
                    },
                  ),
                ),
              ],
            ),

            12.h.ph,

            Text(
              'Click on a building to view detailed hall occupancy by time',
              style: AppTextStyles.bodyLarge(
                context,
              ).copyWith(color: AppColors.greyDark),
            ),

            20.h.ph,

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const BuildPieChart(),

                Column(
                  children: List.generate(buildings.length, (index) {
                    final b = buildings[index];

                    return Padding(
                      padding: EdgeInsets.only(bottom: 28.h),
                      child: BuildingCard(
                        name: b['name'] as String,
                        color: b['color'] as Color,
                        occupancy: b['occupancy'] as String,
                        onPressed: () {},
                      ),
                    );
                  }),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
