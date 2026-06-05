import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: BlocBuilder<DashboardCubit, DashboardState>(
        builder: (context, state) {
          if (state is DashboardLoading) {
            return Column(
              children: [
                _buildPremiumHeader(context),
                Expanded(child: _buildLoadingState()),
              ],
            );
          }

          if (state is DashboardError) {
            return Column(
              children: [
                _buildPremiumHeader(context),
                Expanded(child: _buildErrorState(state)),
              ],
            );
          }

          if (state is DashboardLoaded) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(bottom: 32.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPremiumHeader(context),
                  DashboardSummary(
                    totalFaculties: state.dashboardData.totalFaculties,
                    totalHalls: state.dashboardData.totalHalls,
                    approvedRequests: state.dashboardData.approvedRequests,
                    pendingRequests: state.dashboardData.pendingRequests,
                    rejectedRequests: state.dashboardData.rejectedRequests,
                  ),
                  BuildingOccupancySection(
                    buildings: state.buildingOccupancy,
                    selectedDayId: state.selectedDayId,
                    isLoadingBuildings: state.isLoadingBuildings,
                    onBuildingPressed: widget.onBuildingPressed,
                    buildingOccupancyError: state.buildingOccupancyError,
                    onDayChanged: (dayId) {
                      context.read<DashboardCubit>().changeDaySelection(dayId);
                    },
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              _buildPremiumHeader(context),
              Expanded(child: _buildLoadingState()),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPremiumHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 20.h,
        bottom: 32.h,
        left: 24.w,
        right: 24.w,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF12527F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32.r),
          bottomRight: Radius.circular(32.r),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF12527F).withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 150.r,
              height: 150.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.all(12.r),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: Icon(Icons.dashboard_customize_rounded, color: Colors.white, size: 28.sp),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.notifications_none_rounded, color: Colors.white.withValues(alpha: 0.7), size: 24.sp),
                  ),
                ],
              ),
              24.h.ph,
              Text(
                AppLocalizations.of(context)!.dashboard,
                style: GoogleFonts.cairo(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
              8.h.ph,
              Text(
                AppLocalizations.of(context)!.anOverviewOfUniversityHallManagementSyst,
                style: GoogleFonts.cairo(
                  fontSize: 14.sp,
                  color: Colors.white.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 40.r,
            height: 40.r,
            child: CircularProgressIndicator(
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF12527F)),
              strokeWidth: 3,
              backgroundColor: const Color(0xFF12527F).withValues(alpha: 0.1),
            ),
          ),
          24.h.ph,
          Text(
            AppLocalizations.of(context)!.loadingFaculties,
            style: GoogleFonts.cairo(
              fontSize: 16.sp,
              color: const Color(0xFF64748B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(DashboardError state) {
    return Center(
      child: Container(
        padding: EdgeInsets.all(32.r),
        margin: EdgeInsets.symmetric(horizontal: 40.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: const Color(0xFFFEE2E2)),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 50.r,
                color: const Color(0xFFEF4444),
              ),
            ),
            24.h.ph,
            Text(
              AppLocalizations.of(context)!.errorLoadingDashboard,
              style: GoogleFonts.cairo(
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
            12.h.ph,
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 14.sp,
                color: const Color(0xFF64748B),
              ),
            ),
            24.h.ph,
            ElevatedButton.icon(
              onPressed: () {
                context.read<DashboardCubit>().loadDashboardData();
              },
              icon: const Icon(Icons.refresh_rounded),
              label: Text(AppLocalizations.of(context)!.retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF12527F),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
