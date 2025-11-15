import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/custom_filters_card.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/add_hall_dialog.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/halls_grid_view.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

class AllHallsViews extends StatelessWidget {
  const AllHallsViews({super.key, required this.onViewHall});
  final Function(HallInfo hallInfo) onViewHall;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    title: Text(
                      'All Halls',
                      style: AppTextStyles.displayMedium(
                        context,
                      ).copyWith(fontWeight: FontWeight.w400),
                    ),
                    subtitle: Text(
                      'Manage and view all halls across the university',
                      style: AppTextStyles.titleLarge(context).copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.greyDark,
                      ),
                    ),
                    trailing: GeneralButton(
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
                      width: 170.w,
                    ),
                  ),
                  42.ph,
                  CustomTextFormField(
                    hintText: 'Search by hall name ......',
                    suffixIcon: IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.search),
                    ),
                  ),
                ],
              ),
            ),
            24.h.ph,
            const CustomFiltersCard(
              showFaculties: true,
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
              faculties: [
                'Faculty of Engineering',
                'Faculty of Medicine',
                'Faculty of Pharmacy',
                'Faculty of Dentistry',
                'Faculty of Information',
                'Faculty of Nursing',
              ],
            ),

            24.h.ph,
            Text('All Halls', style: AppTextStyles.displayMedium(context)),
            24.h.ph,
            HallsGridView(
              onHallPressed: (hallInfo) {
                onViewHall(hallInfo);
              },
              halls: const [],
            ),
          ],
        ),
      ),
    );
  }
}
