import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/all_faculties/data/models/all_faculties_model/all_faculties_model.dart';
import 'package:whatsapp/features/all_faculties/presentation/manager/cubit/all_faculties_cubit.dart';
import 'package:whatsapp/features/all_faculties/presentation/widgets/custom_faculty_card.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class AllFacultiesView extends StatefulWidget {
  const AllFacultiesView({
    super.key,
    this.onViewFaculty,
    this.onViewFacultyDetail,
  });

  final Function(AllFacultiesModel faculty, bool isPrimary)? onViewFaculty;
  final Function(AllFacultiesModel faculty)? onViewFacultyDetail;

  @override
  State<AllFacultiesView> createState() => _AllFacultiesViewState();
}

class _AllFacultiesViewState extends State<AllFacultiesView> {
  @override
  initState() {
    super.initState();
    context.read<AllFacultiesCubit>().fetchAllFaculties();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          _buildPremiumHeader(context),
          Expanded(child: _buildFacultiesGrid()),
        ],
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
                    child: Icon(Icons.account_balance_rounded, color: Colors.white, size: 28.sp),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(Icons.help_outline_rounded, color: Colors.white.withValues(alpha: 0.7), size: 24.sp),
                  ),
                ],
              ),
              24.h.ph,
              Text(
                AppLocalizations.of(context)!.allFaculties,
                style: GoogleFonts.cairo(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
              8.h.ph,
              Text(
                AppLocalizations.of(context)!.exploreAllFacultiesAndTheirLectureHalls,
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

  Widget _buildFacultiesGrid() {
    return BlocBuilder<AllFacultiesCubit, AllFacultiesState>(
      builder: (context, state) {
        if (state is AllFacultiesStateLoading) {
          return _buildLoadingState();
        } else if (state is AllFacultiesStateFailure) {
          return _buildErrorState(state);
        } else if (state is AllFacultiesStateSuccess) {
          return _buildSuccessState(state);
        }
        return _buildEmptyState();
      },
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

  Widget _buildErrorState(AllFacultiesStateFailure state) {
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
              AppLocalizations.of(context)!.somethingWentWrong,
              style: AppTextStyles.titleLarge(context).copyWith(
                color: Colors.grey.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
            12.h.ph,
            Text(
              state.errorMessage,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: Colors.grey.shade600),
            ),
            24.h.ph,
            ElevatedButton.icon(
              onPressed: () {
                context.read<AllFacultiesCubit>().fetchAllFaculties();
              },
              icon: const Icon(Icons.refresh_rounded),
              label: Text(AppLocalizations.of(context)!.tryAgain),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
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

  Widget _buildSuccessState(AllFacultiesStateSuccess state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 800
            ? 3
            : constraints.maxWidth > 600
            ? 2
            : 1;

        return GridView.builder(
          padding: EdgeInsets.all(24.w),
          physics: const BouncingScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 20.w,
            mainAxisSpacing: 20.h,
            mainAxisExtent: 320.h,
          ),
          itemCount: state.faculties.length,
          itemBuilder: (context, index) {
            final faculty = state.faculties[index];
            return CustomFacultyCard(
              primaryHallsCount: faculty.primaryHallsCount as int,
              assignedHallsCount: faculty.hallsCount as int,
              buildingName:
                  faculty.buildingName ??
                  AppLocalizations.of(context)!.noBuilding,
              halls: faculty.halls?.length ?? 0,
              name: faculty.name ?? AppLocalizations.of(context)!.noName,
              onTap: () {
                if (widget.onViewFacultyDetail != null) {
                  widget.onViewFacultyDetail!(faculty);
                }
              },
              onViewPrimaryHalls: () {
                if (widget.onViewFaculty != null) {
                  widget.onViewFaculty!(faculty, true);
                }
              },
              onViewAssignedHalls: () {
                if (widget.onViewFaculty != null) {
                  widget.onViewFaculty!(faculty, false);
                }
              },
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        padding: EdgeInsets.all(40.h),
        margin: EdgeInsets.symmetric(horizontal: 40.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(20.h),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.school_outlined,
                size: 64.h,
                color: Colors.grey.shade400,
              ),
            ),
            24.h.ph,
            Text(
              AppLocalizations.of(context)!.noFacultiesAvailable,
              style: AppTextStyles.titleLarge(context).copyWith(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
            12.h.ph,
            Text(
              AppLocalizations.of(context)!.facultiesWillAppearHereOnceAdded,
              style: AppTextStyles.bodyMedium(
                context,
              ).copyWith(color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}
