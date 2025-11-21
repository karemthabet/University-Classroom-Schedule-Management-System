import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/app_drop_down_field.dart';
import 'package:whatsapp/features/dashboard/data/models/building_model.dart';
import 'package:whatsapp/features/dashboard/data/models/hall_model.dart';
import 'package:whatsapp/features/dashboard/presentation/widgets/build_pie_chart.dart';
import 'package:whatsapp/features/dashboard/presentation/widgets/building_occupancy_card.dart';

class BuildingOccupancySection extends StatefulWidget {
  final void Function(BuildingModel building)? onBuildingPressed;

  const BuildingOccupancySection({super.key, this.onBuildingPressed});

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

  final List<BuildingModel> buildings = [
    BuildingModel(
      name: 'Building 1',
      color: const Color(0xff12527F),
      occupancy: '30%',
      timeRanges: [
        '08:45 - 10:25',
        '10:30 - 12:10',
        '12:30 - 01:20',
        '01:20 - 02:10',
        '02:15 - 03:05',
        '03:05 - 03:55',
      ],
      halls: [
        HallModel(
          hallName: 'Hall 6006',
          occupancyValues: [100, 0, 100, 100, 0, 100],
        ),
        HallModel(
          hallName: 'Hall 6096',
          occupancyValues: [0, 80, 60, 100, 80, 100],
        ),
        HallModel(
          hallName: 'Hall 7776',
          occupancyValues: [100, 50, 80, 100, 90, 0],
        ),
      ],
    ),
    BuildingModel(
      name: 'Building 2',
      color: Colors.purple,
      occupancy: '20%',
      timeRanges: [
        '08:45 - 10:25',
        '10:30 - 12:10',
        '12:30 - 01:20',
        '01:20 - 02:10',
        '02:15 - 03:05',
        '03:05 - 03:55',
      ],
      halls: [
        HallModel(
          hallName: 'Hall 6006',
          occupancyValues: [50, 80, 0, 100, 0, 100],
        ),
        HallModel(
          hallName: 'Hall 6026',
          occupancyValues: [0, 100, 100, 0, 70, 100],
        ),
        HallModel(
          hallName: 'Hall 6106',
          occupancyValues: [100, 0, 80, 100, 100, 0],
        ),
      ],
    ),
    BuildingModel(
      name: 'Building 3',
      color: Colors.teal,
      occupancy: '40%',
      timeRanges: [
        '08:45 - 10:25',
        '10:30 - 12:10',
        '12:30 - 01:20',
        '01:20 - 02:10',
        '02:15 - 03:05',
        '03:05 - 03:55',
      ],
      halls: [
        HallModel(
          hallName: 'Hall 6006',
          occupancyValues: [80, 0, 100, 100, 0, 100],
        ),
        HallModel(
          hallName: 'Hall 6096',
          occupancyValues: [0, 80, 60, 100, 80, 100],
        ),
        HallModel(
          hallName: 'Hall 7776',
          occupancyValues: [100, 50, 80, 100, 90, 0],
        ),
      ],
    ),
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
                    enabled: true,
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
                        building: b,
                        onPressed: () {
                          if (widget.onBuildingPressed != null) {
                            widget.onBuildingPressed!(b);
                          }
                        },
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
