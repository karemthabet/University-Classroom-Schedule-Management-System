import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:whatsapp/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:whatsapp/features/dashboard/presentation/widgets/building_occupancy_section.dart';
import 'package:whatsapp/features/dashboard/presentation/widgets/dashboard_stat_card.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.onBuildingPressed});
  final void Function(String buildingName) onBuildingPressed;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Load dashboard data when screen initializes
    context.read<DashboardCubit>().loadDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        if (state is DashboardLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is DashboardError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                16.h.ph,
                Text(
                  AppLocalizations.of(context)!.errorLoadingDashboard,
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
                    context.read<DashboardCubit>().loadDashboardData();
                  },
                  child: Text(AppLocalizations.of(context)!.retry),
                ),
              ],
            ),
          );
        }

        if (state is DashboardLoaded) {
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
                  DashboardSummary(
                    totalFaculties: state.dashboardData.totalFaculties,
                    totalHalls: state.dashboardData.totalHalls,
                    approvedRequests: state.dashboardData.approvedRequests,
                    pendingRequests: state.dashboardData.pendingRequests,
                    rejectedRequests: state.dashboardData.rejectedRequests,
                  ),
                  56.h.ph,
                  BuildingOccupancySection(
                    buildings: state.buildingOccupancy,
                    selectedDayId: state.selectedDayId,
                    isLoadingBuildings: state.isLoadingBuildings,
                    onBuildingPressed: widget.onBuildingPressed,
                    onDayChanged: (dayId) {
                      context.read<DashboardCubit>().changeDaySelection(dayId);
                    },
                  ),
                  44.h.ph,
                ],
              ),
            ),
          );
        }

        // Initial state
        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
