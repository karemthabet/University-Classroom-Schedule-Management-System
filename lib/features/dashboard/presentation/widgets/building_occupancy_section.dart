import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/app_drop_down_field.dart';
import 'package:whatsapp/features/dashboard/data/models/building_occupancy_model.dart';
import 'package:whatsapp/features/dashboard/presentation/widgets/build_pie_chart.dart';
import 'package:whatsapp/features/dashboard/presentation/widgets/building_occupancy_card.dart';

class BuildingOccupancySection extends StatefulWidget {
  final void Function(String buildingName)? onBuildingPressed;
  final List<BuildingOccupancyModel> buildings;
  final int selectedDayId;
  final bool isLoadingBuildings;
  final Function(int dayId)? onDayChanged;

  const BuildingOccupancySection({
    super.key,
    this.onBuildingPressed,
    required this.buildings,
    required this.selectedDayId,
    this.isLoadingBuildings = false,
    this.onDayChanged,
  });

  @override
  State<BuildingOccupancySection> createState() =>
      _BuildingOccupancySectionState();
}

class _BuildingOccupancySectionState extends State<BuildingOccupancySection> {
  final Map<int, String> dayNames = {
    1: 'Saturday',
    2: 'Sunday',
    3: 'Monday',
    4: 'Tuesday',
    5: 'Wednesday',
    6: 'Thursday',
    7: 'Friday',
  };

  final List<Color> buildingColors = [
    const Color(0xff12527F),
    const Color(0xff9333EA),
    const Color(0xff14B8A6),
    const Color(0xffF59E0B),
    const Color(0xffEF4444),
    const Color(0xff8B5CF6),
    const Color(0xff10B981),
    const Color(0xff3B82F6),
  ];

  Color _getColorForBuilding(int index) {
    return buildingColors[index % buildingColors.length];
  }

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
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Building Occupancy Rate',
                        style: AppTextStyles.titleMedium(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      8.h.ph,
                      Text(
                        'Click on a building to view detailed hall occupancy by time',
                        style: AppTextStyles.bodyMedium(
                          context,
                        ).copyWith(color: AppColors.greyDark),
                      ),
                    ],
                  ),
                ),
                16.w.pw,
                SizedBox(
                  width: 140.w,
                  child: AppDropdownField<int>(
                    enabled: !widget.isLoadingBuildings,
                    backgroundColor: Colors.white,
                    value: widget.selectedDayId,
                    hintText: 'Select Day',
                    hintStyle: AppTextStyles.bodyMedium(
                      context,
                    ).copyWith(color: AppColors.greyDark),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 12.h,
                    ),
                    items:
                        dayNames.entries.map((entry) {
                          return DropdownMenuItem<int>(
                            value: entry.key,
                            child: Text(
                              entry.value,
                              style: AppTextStyles.bodyMedium(
                                context,
                              ).copyWith(color: Colors.black),
                            ),
                          );
                        }).toList(),
                    onChanged: (value) {
                      if (value != null && widget.onDayChanged != null) {
                        widget.onDayChanged!(value);
                      }
                    },
                  ),
                ),
              ],
            ),

            32.h.ph,

            if (widget.buildings.isEmpty && !widget.isLoadingBuildings)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(40.h),
                  child: Column(
                    children: [
                      Icon(
                        Icons.apartment_outlined,
                        size: 64.sp,
                        color: Colors.grey.shade300,
                      ),
                      16.h.ph,
                      Text(
                        'No building data available for this day',
                        style: AppTextStyles.titleLarge(
                          context,
                        ).copyWith(color: AppColors.greyDark),
                      ),
                    ],
                  ),
                ),
              )
            else
              Stack(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Pie Chart Section
                      Expanded(
                        flex: 2,
                        child: Column(
                          children: [
                            BuildPieChart(buildings: widget.buildings),
                            24.h.ph,
                            Text(
                              'Total Distribution',
                              style: AppTextStyles.titleMedium(
                                context,
                              ).copyWith(fontWeight: FontWeight.w600),
                            ),
                            8.h.ph,
                            Text(
                              '${widget.buildings.length} Buildings',
                              style: AppTextStyles.bodyMedium(
                                context,
                              ).copyWith(color: AppColors.greyDark),
                            ),
                          ],
                        ),
                      ),

                      32.w.pw,

                      // Buildings Grid Section
                      Expanded(
                        flex: 3,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final cardWidth = 230.w;
                            final spacing = 16.w;
                            final maxColumns = ((constraints.maxWidth +
                                        spacing) /
                                    (cardWidth + spacing))
                                .floor()
                                .clamp(1, 2);

                            final actualCardWidth =
                                maxColumns == 1
                                    ? constraints.maxWidth
                                    : (constraints.maxWidth - spacing) / 2;

                            return Wrap(
                              spacing: spacing,
                              runSpacing: 16.h,
                              children: List.generate(
                                widget.buildings.length > 8
                                    ? 8
                                    : widget.buildings.length,
                                (index) {
                                  final building = widget.buildings[index];
                                  return SizedBox(
                                    width: actualCardWidth,
                                    child: BuildingOccupancyCardNew(
                                      buildingName: building.buildingName,
                                      occupancyPercentage:
                                          building.occupancyPercentage,
                                      totalHalls: building.totalHalls,
                                      occupiedHalls: building.occupiedHalls,
                                      color: _getColorForBuilding(index),
                                      onPressed: () {
                                        if (widget.onBuildingPressed != null) {
                                          widget.onBuildingPressed!(
                                            building.buildingName,
                                          );
                                        }
                                      },
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  // Loading Overlay
                  if (widget.isLoadingBuildings)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
