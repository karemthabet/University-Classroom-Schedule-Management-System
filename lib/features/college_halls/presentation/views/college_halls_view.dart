import 'package:flutter/material.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/custom_text_form_field.dart';
import 'package:whatsapp/core/widgets/general_button.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/custom_filters_card.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/halls_grid_view.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

class CollegeHallsView extends StatelessWidget {
  const CollegeHallsView({
    super.key,
    required this.facultyName,
    required this.onView,
  });
  final String facultyName;
  final Function(HallInfo hallInfo) onView;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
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
                          text: facultyName,
                          style: AppTextStyles.titleLarge(context).copyWith(
                            fontWeight: FontWeight.w400,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  43.ph,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        facultyName,
                        style: AppTextStyles.displayMedium(context),
                      ),
                      const GeneralButton(
                        text: 'Add New Hall',
                        icon: Icon(Icons.add, color: AppColors.white),
                        isFullWidth: false,
                        width: 160,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            43.ph,
            CustomTextFormField(
              hintText: 'Search by hall name ......',
              suffixIcon: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.search),
              ),
            ),
            24.ph,
            CustomFiltersCard(),
            24.ph,
            Text('All Halls', style: AppTextStyles.displayMedium(context)),
            12.ph,
            HallsGridView(
              onHallPressed: (hallInfo) {
                onView(hallInfo);
              },
            ),
          ],
        ),
      ),
    );
  }
}
