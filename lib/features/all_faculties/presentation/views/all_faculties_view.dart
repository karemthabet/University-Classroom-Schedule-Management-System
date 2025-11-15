import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/all_faculties/data/models/all_faculties_model/all_faculties_model.dart';
import 'package:whatsapp/features/all_faculties/presentation/manager/cubit/all_faculties_cubit.dart';
import 'package:whatsapp/features/all_faculties/presentation/widgets/custom_faculty_card.dart';

class AllFacultiesView extends StatelessWidget {
  const AllFacultiesView({super.key, this.onViewFaculty});
  final Function(AllFacultiesModel faculty)? onViewFaculty;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<AllFacultiesCubit>()..fetchAllFaculties(),
      child: Padding(
        padding: EdgeInsets.all(24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'All Faculties',
                    style: AppTextStyles.displayMedium(context),
                  ),
                  12.ph,
                  Text(
                    'View all faculties and their halls',
                    style: AppTextStyles.bodyLarge(context),
                  ),
                ],
              ),
            ),
            56.h.ph,
            Expanded(
              child: BlocBuilder<AllFacultiesCubit, AllFacultiesState>(
                builder: (context, state) {
                  if (state is AllFacultiesStateLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is AllFacultiesStateFailure) {
                    return Center(
                      child: Text(
                        'Error: ${state.errorMessage}',
                        style: AppTextStyles.bodyLarge(context),
                      ),
                    );
                  } else if (state is AllFacultiesStateSuccess) {
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        return GridView.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: constraints.maxWidth > 800
                                    ? 3
                                    : 1,
                                crossAxisSpacing: 20.w,
                                mainAxisSpacing: 20.h,
                                childAspectRatio: 1.46,
                              ),
                          itemCount: state.faculties.length,
                          itemBuilder: (context, index) {
                            final faculty = state.faculties[index];
                            return CustomFacultyCard(
                              halls: faculty.halls?.length ?? 0,
                              name: faculty.name ?? 'No Name',
                              onView: () {
                                if (onViewFaculty != null) {
                                  onViewFaculty!(faculty);
                                }
                              },
                            );
                          },
                        );
                      },
                    );
                  }
                  return const Center(child: Text('No data available'));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
