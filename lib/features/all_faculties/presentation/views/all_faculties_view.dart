import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/all_faculties/data/models/all_faculties_model/all_faculties_model.dart';
import 'package:whatsapp/features/all_faculties/presentation/manager/cubit/all_faculties_cubit.dart';
import 'package:whatsapp/features/all_faculties/presentation/widgets/custom_faculty_card.dart';
import 'package:whatsapp/features/college_halls/presentation/views/assigned_college_halls_view.dart';
import 'package:whatsapp/features/college_halls/presentation/views/primary_college_halls_view.dart';

class AllFacultiesView extends StatefulWidget {
  const AllFacultiesView({super.key, this.onViewFaculty});
  final Function(AllFacultiesModel faculty)? onViewFaculty;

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
        backgroundColor: const Color(0xFFF5F6F7),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                _buildHeaderSection(context),

                32.h.ph,

                // // Search and Filter Bar
                // _buildSearchFilterBar(),
                32.h.ph,

                // Content Section
                Expanded(child: _buildFacultiesGrid()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'All Faculties',
              style: AppTextStyles.displayMedium(context).copyWith(
                color: Colors.blue.shade900,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        12.ph,
        Padding(
          padding: EdgeInsets.only(left: 56.w),
          child: Text(
            'Explore all faculties and their lecture halls in one place',
            style: AppTextStyles.bodyLarge(
              context,
            ).copyWith(color: Colors.grey.shade700),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchFilterBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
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
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search faculties...',
                hintStyle: TextStyle(color: Colors.grey.shade500),
                border: InputBorder.none,
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: Colors.grey.shade500,
                ),
              ),
            ),
          ),
          16.w.pw,
          Container(
            padding: EdgeInsets.all(12.h),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.filter_list_rounded,
              color: Colors.blue.shade700,
              size: 24.h,
            ),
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
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade700),
          ),
          24.h.ph,
          Text(
            'Loading Faculties...',
            style: AppTextStyles.bodyLarge(
              context,
            ).copyWith(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(AllFacultiesStateFailure state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 64.h,
            color: Colors.red.shade400,
          ),
          24.h.ph,
          Text(
            'Something went wrong',
            style: AppTextStyles.titleLarge(
              context,
            ).copyWith(color: Colors.grey.shade800),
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
          ElevatedButton(
            onPressed: () {
              context.read<AllFacultiesCubit>().fetchAllFaculties();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade700,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
            ),
            child: Text(
              'Try Again',
              style: AppTextStyles.bodyLarge(
                context,
              ).copyWith(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessState(AllFacultiesStateSuccess state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount =
            constraints.maxWidth > 800
                ? 3
                : constraints.maxWidth > 600
                ? 2
                : 1;

        return GridView.builder(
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
              buildingName: faculty.buildingName ?? 'No Building',
              halls: faculty.halls?.length ?? 0,
              name: faculty.name ?? 'No Name',
              onViewPrimaryHalls: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => PrimaryCollegeHallsView(
                          facultyName: faculty.name ?? 'No Name',
                          facultyId:
                              faculty.id ??
                              0, // Make sure to include the faculty ID
                          onView: (hallInfo) {
                            // Handle the view action for the hall
                            // You can navigate to hall details or show a dialog
                            print('Viewing hall: ${hallInfo.hallNumber}');
                          },
                          allFaculties:
                              const [], // Pass the list of all faculties if needed
                        ),
                  ),
                );
              },
              onViewAssignedHalls: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => AssignedCollegeHallsView(
                          facultyName: faculty.name ?? 'No Name',
                          facultyId:
                              faculty.id ??
                              0, // Make sure to include the faculty ID
                          onView: (hallInfo) {
                            // Handle the view action for the hall
                            // You can navigate to hall details or show a dialog
                            print('assigned hall: ${hallInfo.hallNumber}');
                          },
                          allFaculties:
                              const [], // Pass the list of all faculties if needed
                        ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.school_outlined, size: 64.h, color: Colors.grey.shade400),
          24.h.ph,
          Text(
            'No Faculties Available',
            style: AppTextStyles.titleLarge(
              context,
            ).copyWith(color: Colors.grey.shade600),
          ),
          12.h.ph,
          Text(
            'Faculties will appear here once added',
            style: AppTextStyles.bodyMedium(
              context,
            ).copyWith(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}
