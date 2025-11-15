import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/custom_filters_card.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/add_hall_dialog.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/halls_grid_view.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

class CollegeHallsView extends StatefulWidget {
  const CollegeHallsView({
    super.key,
    required this.facultyName,
    required this.onView,
    this.facultyId = 1, // Default faculty ID, should be passed from parent
  });
  final String facultyName;
  final Function(HallInfo hallInfo) onView;
  final int facultyId;

  @override
  State<CollegeHallsView> createState() => _CollegeHallsViewState();
}

class _CollegeHallsViewState extends State<CollegeHallsView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _performSearch() {
    final searchQuery = _searchController.text.trim();
    context.read<CollegeHallsCubit>().fetchCollegeHalls(
      facultyId: widget.facultyId,
      searchQuery: searchQuery.isEmpty ? null : searchQuery,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(24.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    textAlign: TextAlign.left,
                    textDirection: TextDirection.ltr,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'All Faculties / ',
                          style: AppTextStyles.titleLarge(
                            context,
                          ).copyWith(fontWeight: FontWeight.w400),
                        ),
                        TextSpan(
                          text: widget.facultyName,
                          style: AppTextStyles.titleLarge(context).copyWith(
                            fontWeight: FontWeight.w400,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  43.h.ph,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.facultyName,
                        style: AppTextStyles.displayMedium(context),
                      ),
                      GeneralButton(
                        onPressed: () {
                          showDialog(
                            context: Navigator.of(
                              context,
                              rootNavigator: true,
                            ).context,
                            builder: (context) => const AddHallDialog(),
                          );
                        },
                        text: 'Add New Hall',
                        icon: const Icon(Icons.add, color: AppColors.white),
                        isFullWidth: false,
                        width: 160.w,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            43.ph,
            CustomTextFormField(
              controller: _searchController,
              hintText: 'Search by hall name ......',
              suffixIcon: IconButton(
                onPressed: _performSearch,
                icon: const Icon(Icons.search),
              ),
              onFieldSubmitted: (value) => _performSearch(),
            ),
            24.ph,
            const CustomFiltersCard(
              capacities: [
                'All Capacity',
                'Small (Less than 100)',
                'Medium (100-150)',
                'Large (More than 150)',
              ],
              types: ['All Types', 'Lecture Hall', 'Lab', 'Drawing Hall'],
              states: ['All State', 'Empty', 'Occupied', 'Shared'],
              days: [
                'All Days',
                'Sunday',
                'Monday',
                'Tuesday',
                'Wednesday',
                'Thursday',
              ],
              periods: [
                'All Time',
                '8:45 AM',
                '10:30 AM',
                '12:30 PM',
                '2:20 PM',
              ],
            ),
            24.ph,
            Text('All Halls', style: AppTextStyles.displayMedium(context)),
            12.ph,
            BlocBuilder<CollegeHallsCubit, CollegeHallsState>(
              builder: (context, state) {
                if (state is CollegeHallsLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is CollegeHallsFailure) {
                  return Center(
                    child: Column(
                      children: [
                        Text(
                          'Error: ${state.errorMessage}',
                          style: AppTextStyles.bodyLarge(context),
                        ),
                        16.h.ph,
                        GeneralButton(
                          text: 'Retry',
                          onPressed: () {
                            context.read<CollegeHallsCubit>().fetchCollegeHalls(
                              facultyId: widget.facultyId,
                            );
                          },
                        ),
                      ],
                    ),
                  );
                } else if (state is CollegeHallsSuccess) {
                  final halls = state.collegeHalls.halls ?? [];
                  if (halls.isEmpty) {
                    return Center(
                      child: Text(
                        'No halls found',
                        style: AppTextStyles.bodyLarge(context),
                      ),
                    );
                  }
                  return HallsGridView(
                    halls: halls,
                    onHallPressed: (hallInfo) {
                      widget.onView(hallInfo);
                    },
                  );
                }
                return const Center(child: Text('No data available'));
              },
            ),
          ],
        ),
      ),
    );
  }
}
