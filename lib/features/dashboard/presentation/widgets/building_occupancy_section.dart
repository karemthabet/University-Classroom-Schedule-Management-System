import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/app_drop_down_field.dart';
import 'package:whatsapp/features/dashboard/data/models/building_occupancy_model.dart';
import 'package:whatsapp/features/dashboard/presentation/widgets/build_pie_chart.dart';
import 'package:whatsapp/features/dashboard/presentation/widgets/building_occupancy_card.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class BuildingOccupancySection extends StatefulWidget {
  final void Function(String buildingName)? onBuildingPressed;
  final List<BuildingOccupancyModel> buildings;
  final int selectedDayId;
  final bool isLoadingBuildings;
  final Function(int dayId)? onDayChanged;
  final String? buildingOccupancyError;

  const BuildingOccupancySection({
    super.key,
    this.onBuildingPressed,
    required this.buildings,
    required this.selectedDayId,
    this.isLoadingBuildings = false,
    this.onDayChanged,
    this.buildingOccupancyError,
  });

  @override
  State<BuildingOccupancySection> createState() =>
      _BuildingOccupancySectionState();
}

class _BuildingOccupancySectionState extends State<BuildingOccupancySection> {
  Map<int, String> getDayNames(BuildContext context) => {
    1: AppLocalizations.of(context)!.saturday,
    2: AppLocalizations.of(context)!.sunday,
    3: AppLocalizations.of(context)!.monday,
    4: AppLocalizations.of(context)!.tuesday,
    5: AppLocalizations.of(context)!.wednesday,
    6: AppLocalizations.of(context)!.thursday,
    7: AppLocalizations.of(context)!.friday,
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
        padding: EdgeInsets.all(32.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32.r),
          border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.06),
              blurRadius: 32,
              offset: const Offset(0, 12),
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
                      Row(
                        children: [
                          Container(
                            width: 4.w,
                            height: 24.h,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF0F172A), Color(0xFF12527F)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(2.r),
                            ),
                          ),
                          12.w.pw,
                          Text(
                            AppLocalizations.of(context)!.buildingOccupancyRate,
                            style: GoogleFonts.cairo(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                      8.h.ph,
                      Text(
                        AppLocalizations.of(context)!.clickOnABuildingToViewDetailedHallOccupa,
                        style: GoogleFonts.cairo(
                          fontSize: 14.sp,
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                16.w.pw,
                SizedBox(
                  width: 160.w,
                  child: AppDropdownField<int>(
                    enabled: !widget.isLoadingBuildings,
                    backgroundColor: const Color(0xFFF8FAFC),
                    value: widget.selectedDayId,
                    hintText: AppLocalizations.of(context)!.selectDay,
                    hintStyle: GoogleFonts.cairo(
                      fontSize: 14.sp,
                      color: const Color(0xFF94A3B8),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    items: getDayNames(context).entries.map((entry) {
                      return DropdownMenuItem<int>(
                        value: entry.key,
                        child: Text(
                          entry.value,
                          style: GoogleFonts.cairo(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1E293B),
                          ),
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

            40.h.ph,

            if (widget.buildingOccupancyError != null)
              Container(
                margin: EdgeInsets.only(bottom: 16.h),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: const Color(0xFFEF4444), size: 20.sp),
                    12.w.pw,
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.errorRetrievingBuildingOccupancyData,
                        style: GoogleFonts.cairo(
                          fontSize: 13.sp,
                          color: const Color(0xFFB91C1C),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else if (widget.buildings.isEmpty && !widget.isLoadingBuildings)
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
                        AppLocalizations.of(
                          context,
                        )!.noBuildingDataAvailableForThisDay,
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
                              AppLocalizations.of(context)!.totalDistribution,
                              style: GoogleFonts.cairo(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                            4.h.ph,
                            Text(
                              '${widget.buildings.length} Buildings',
                              style: GoogleFonts.cairo(
                                fontSize: 14.sp,
                                color: const Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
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
                            final maxColumns =
                                ((constraints.maxWidth + spacing) /
                                        (cardWidth + spacing))
                                    .floor()
                                    .clamp(1, 2);

                            final actualCardWidth = maxColumns == 1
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
