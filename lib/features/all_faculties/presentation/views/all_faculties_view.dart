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
  const AllFacultiesView({super.key, this.onViewFaculty});

  final Function(AllFacultiesModel faculty, bool isPrimary)? onViewFaculty;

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
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: _buildModernAppBar(context),
      body: Column(
        children: [
          _buildModernHeader(context),
          Expanded(child: _buildFacultiesGrid()),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildModernAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF12527F), // AppColors.primaryBlue
      elevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: false, // Since it's a main layout page
      title: Text(
        AppLocalizations.of(context)!.allFaculties,
        style: GoogleFonts.cairo(
          fontSize: 22.sp,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.help_outline_rounded, color: Colors.white70),
        ),
        12.w.pw,
      ],
    );
  }

  Widget _buildModernHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 32.h),
      decoration: BoxDecoration(
        color: const Color(0xFF12527F),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40.r),
          bottomRight: Radius.circular(40.r),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF12527F).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(30.r),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5)),
                ],
              ),
              child: Icon(Icons.account_balance_rounded, color: const Color(0xFF12527F), size: 30.sp),
            ),
            20.w.pw,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.allFaculties,
                    style: GoogleFonts.cairo(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context)!.exploreAllFacultiesAndTheirLectureHalls,
                    style: GoogleFonts.cairo(
                      fontSize: 13.sp,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade700),
            strokeWidth: 3,
          ),
          24.h.ph,
          Text(
            AppLocalizations.of(context)!.loadingFaculties,
            style: AppTextStyles.bodyLarge(context).copyWith(
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(AllFacultiesStateFailure state) {
    return Center(
      child: Container(
        padding: EdgeInsets.all(32.h),
        margin: EdgeInsets.symmetric(horizontal: 40.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(16.h),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 64.h,
                color: Colors.red.shade400,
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
