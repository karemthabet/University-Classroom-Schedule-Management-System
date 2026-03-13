import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/constants/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/dashboard/presentation/cubit/building_occupancy_time_cubit.dart';
import 'package:whatsapp/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:whatsapp/features/dashboard/presentation/widgets/hall_occupancy_time_table.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class HallOccupancyByTimeScreen extends StatefulWidget {
  const HallOccupancyByTimeScreen({
    super.key,
    this.onBack,
    required this.buildingName,
  });

  final String buildingName;
  final VoidCallback? onBack;

  @override
  State<HallOccupancyByTimeScreen> createState() =>
      _HallOccupancyByTimeScreenState();
}

class _HallOccupancyByTimeScreenState extends State<HallOccupancyByTimeScreen> {
  @override
  void initState() {
    super.initState();
    // Load building occupancy time data when screen initializes
    context.read<BuildingOccupancyTimeCubit>().loadBuildingOccupancyTime(
      widget.buildingName,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            48.h.ph,
            Text(
              AppLocalizations.of(context)!.dashboard,
              style: AppTextStyles.displayMedium(context),
            ),
            12.h.ph,
            Text(
              AppLocalizations.of(
                context,
              )!.anOverviewOfUniversityHallManagementSyst,
              style: AppTextStyles.bodyLarge(
                context,
              ).copyWith(color: const Color(0xff7E7E7E)),
            ),
            72.h.ph,
            CupertinoButton(
              onPressed: widget.onBack,
              child: Container(
                width: 230.w,
                height: 56.h,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xffCECECE)),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    children: [
                      Icon(
                        Icons.arrow_back,
                        size: 18.sp,
                        color: AppColors.primaryTextColor,
                      ),
                      12.w.pw,
                      Text(
                        AppLocalizations.of(context)!.backToBuildings,
                        style: AppTextStyles.titleLarge(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            24.h.ph,
            BlocBuilder<BuildingOccupancyTimeCubit, BuildingOccupancyTimeState>(
              builder: (context, state) {
                if (state is BuildingOccupancyTimeLoading) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (state is BuildingOccupancyTimeError) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(40.h),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red,
                          ),
                          16.h.ph,
                          Text(
                            AppLocalizations.of(
                              context,
                            )!.errorLoadingBuildingData,
                            style: AppTextStyles.titleLarge(context),
                          ),
                          8.h.ph,
                          Text(
                            state.message,
                            style: AppTextStyles.bodyMedium(context),
                            textAlign: TextAlign.center,
                          ),
                          24.h.ph,
                          ElevatedButton(
                            onPressed: () {
                              context
                                  .read<BuildingOccupancyTimeCubit>()
                                  .loadBuildingOccupancyTime(
                                    widget.buildingName,
                                  );
                            },
                            child: Text(AppLocalizations.of(context)!.retry),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (state is BuildingOccupancyTimeLoaded) {
                  return HallOccupancyTimeTable(
                    buildingName: state.buildingName,
                    hallTimeOccupancy: state.hallTimeOccupancy,
                  );
                }

                return const SizedBox.shrink();
              },
            ),
            44.h.ph,
          ],
        ),
      ),
    );
  }
}
