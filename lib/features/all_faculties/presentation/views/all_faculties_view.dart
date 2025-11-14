import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/all_faculties/presentation/manager/cubit/all_faculties_cubit.dart';
import 'package:whatsapp/features/all_faculties/presentation/widgets/custom_faculty_card.dart';

class AllFacultiesView extends StatelessWidget {
  final Function(String facultyName) onViewFaculty;
  const AllFacultiesView({super.key, required this.onViewFaculty});
  final faculties = const [
    {'name': 'Faculty of Engineering', 'halls': 20},
    {'name': 'Faculty of Medicine', 'halls': 50},
    {'name': 'Faculty of Dentistry', 'halls': 30},
    {'name': 'Faculty of Applied Health Sciences', 'halls': 15},
    {'name': 'Faculty of Pharmacy', 'halls': 25},
    {'name': 'Faculty of Languages & Translation', 'halls': 20},
    {'name': 'Faculty of Physical Therapy', 'halls': 26},
    {'name': 'Faculty of Information', 'halls': 22},
    {'name': 'Faculty of Applied Arts', 'halls': 34},
  ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt <AllFacultiesCubit>(),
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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GridView.count(
                    crossAxisCount: constraints.maxWidth > 800 ? 3 : 1,
                    crossAxisSpacing: 20.w,
                    mainAxisSpacing: 20.h,
                    childAspectRatio: 1.46,
                    children: faculties.map((faculty) {
                      return CustomFacultyCard(
                        onView: () => onViewFaculty(faculty['name'] as String),
                        name: faculty['name'] as String,
                        halls: faculty['halls'] as int,
                      );
                    }).toList(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
