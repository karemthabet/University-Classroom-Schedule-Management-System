import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';
import 'package:whatsapp/features/hall_details/presentation/widgets/custom_hall_table.dart';

class HallDetailsView extends StatelessWidget {
  const HallDetailsView({super.key, required this.hallInfo});
  final HallInfo hallInfo;

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppTextStyles.titleMedium(
      context,
    ).copyWith(fontWeight: FontWeight.w500, color: Colors.black87);

    final valueStyle = AppTextStyles.bodyMedium(
      context,
    ).copyWith(color: Colors.grey[700], fontWeight: FontWeight.w400);

    Widget infoRow(String iconPath, String label, String value) {
      return Row(
        children: [
          SvgPicture.asset(
            iconPath,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(
              Colors.black54,
              BlendMode.srcIn,
            ),
          ),
          8.pw,
          Text('$label: ', style: labelStyle),
          4.pw,
          Expanded(
            child: Text(
              value,
              style: valueStyle,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              textAlign: TextAlign.left,
              textDirection: TextDirection.ltr,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'All Halls/ ',
                    style: AppTextStyles.titleLarge(
                      context,
                    ).copyWith(fontWeight: FontWeight.w400),
                  ),
                  TextSpan(
                    text: 'Hall ${hallInfo.hallNumber}',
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
                  'Hall ${hallInfo.hallNumber}',
                  style: AppTextStyles.displayMedium(context),
                ),
              ],
            ),
            43.ph,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: infoRow(
                          'assets/icons/users.svg',
                          'Capacity',
                          hallInfo.capacity,
                        ),
                      ),
                      16.pw,
                      Expanded(
                        child: infoRow(
                          'assets/icons/type.svg',
                          'Type',
                          hallInfo.type,
                        ),
                      ),
                      16.pw,
                      Expanded(
                        child: infoRow(
                          'assets/icons/faculty.svg',
                          'Faculty',
                          hallInfo.faculty,
                        ),
                      ),
                      16.pw,
                      Expanded(
                        child: infoRow(
                          'assets/icons/location.svg',
                          'Location',
                          hallInfo.location,
                        ),
                      ),
                    ],
                  ),
                  52.ph,
                  CustomHallTable(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
