import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/core/widgets/general_button.dart';

class CustomFacultyCard extends StatelessWidget {
  final String name;
  final VoidCallback onView;
  final int halls;

  const CustomFacultyCard({
    super.key,
    required this.name,
    required this.halls,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: SvgPicture.asset('assets/icons/college.svg'),
                ),
                16.pw,
                Expanded(
                  child: Text(
                    name,
                    style: AppTextStyles.titleLarge(
                      context,
                    ).copyWith(color: const Color(0xff061023)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Halls:',
                    style: AppTextStyles.bodyLarge(
                      context,
                    ).copyWith(color: AppColors.greyDark),
                  ),
                  Text(
                    halls.toString(),
                    style: AppTextStyles.bodyLarge(context),
                  ),
                ],
              ),
            ),
            20.ph,
            GeneralButton(
              text: 'View',
              width: 170,
              isFullWidth: false,
              onPressed: onView,
            ),
          ],
        ),
      ),
    );
  }
}
