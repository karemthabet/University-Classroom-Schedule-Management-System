import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.blue.shade50, Colors.white],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderSection(context),
                32.h.ph,
                Expanded(child: _buildFacultiesGrid()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ✅ Left Side: Title & Description
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.h),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade900.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.account_balance,
                        color: Colors.blue.shade900,
                        size: 28.sp,
                      ),
                    ),
                    16.w.pw,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.allFaculties,
                          style: AppTextStyles.displayMedium(context).copyWith(
                            color: Colors.blue.shade900,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        4.h.ph,
                        Text(
                          AppLocalizations.of(
                            context,
                          )!.exploreAllFacultiesAndTheirLectureHalls,
                          style: AppTextStyles.bodyMedium(
                            context,
                          ).copyWith(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          16.w.pw,
          // GeneralButton(
          //   onPressed: () async {
          //     final result = await showDialog<bool>(
          //       context: context,
          //       builder: (context) => const AddHallDialog(),
          //     );

          //     if (result == true && mounted) {
          //       context.read<AllFacultiesCubit>().fetchAllFaculties();
          //     }
          //   },
          //   text: AppLocalizations.of(context)!.addNewHall,
          //   icon: const Icon(Icons.add, color: AppColors.white),
          //   isFullWidth: false,
          //   width: 180.w,
          // ),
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
          physics: const BouncingScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 20.w,
            mainAxisSpacing: 20.h,
            childAspectRatio: 1.5,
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
