import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: BlocBuilder<BuildingOccupancyTimeCubit, BuildingOccupancyTimeState>(
        builder: (context, state) {
          if (state is BuildingOccupancyTimeLoading) {
            return Column(
              children: [
                _buildPremiumHeader(context),
                const Expanded(child: Center(child: CircularProgressIndicator())),
              ],
            );
          }

          if (state is BuildingOccupancyTimeError) {
            return Column(
              children: [
                _buildPremiumHeader(context),
                Expanded(child: _buildErrorState(state)),
              ],
            );
          }

          if (state is BuildingOccupancyTimeLoaded) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPremiumHeader(context),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
                    child: HallOccupancyTimeTable(
                      buildingName: state.buildingName,
                      hallTimeOccupancy: state.hallTimeOccupancy,
                    ),
                  ),
                  44.h.ph,
                ],
              ),
            );
          }

          return const SizedBox.shrink();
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: widget.onBack,
                child: Container(
                  padding: EdgeInsets.all(12.r),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20.sp),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  children: [
                    Icon(Icons.apartment_rounded, color: Colors.white.withValues(alpha: 0.7), size: 16.sp),
                    8.w.pw,
                    Text(
                      widget.buildingName,
                      style: GoogleFonts.cairo(
                        fontSize: 14.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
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
    );
  }

  Widget _buildErrorState(BuildingOccupancyTimeState state) {
    String message = state is BuildingOccupancyTimeError ? state.message : '';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline_rounded, size: 64.sp, color: Colors.red.shade300),
          16.h.ph,
          Text(
            AppLocalizations.of(context)!.errorLoadingBuildingData,
            style: GoogleFonts.cairo(fontSize: 18.sp, fontWeight: FontWeight.bold),
          ),
          8.h.ph,
          Text(message, style: GoogleFonts.cairo(fontSize: 14.sp, color: Colors.grey)),
          24.h.ph,
          ElevatedButton(
            onPressed: () {
              context.read<BuildingOccupancyTimeCubit>().loadBuildingOccupancyTime(widget.buildingName);
            },
            child: Text(AppLocalizations.of(context)!.retry),
          ),
        ],
      ),
    );
  }
}
