import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/colors/app_colors.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';
import 'package:whatsapp/features/hall_details/presentation/widgets/custom_hall_table.dart';
import 'package:whatsapp/features/hall_details/presentation/widgets/delete_hall_popup.dart';
import 'package:whatsapp/features/hall_details/presentation/widgets/edit_hall_popup.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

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
            width: 18.w,
            height: 18.h,
            colorFilter: const ColorFilter.mode(
              Colors.black54,
              BlendMode.srcIn,
            ),
          ),
          8.w.pw,
          Text('$label: ', style: labelStyle),
          4.w.pw,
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
        padding: EdgeInsets.all(48.h),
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

                Row(
                  children: [
                    CupertinoButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => EditHallPopup(
                            hallNameController: TextEditingController(),
                            locationController: TextEditingController(),
                            selectedCapacity: null,
                            selectedFaculty: null,
                            selectedType: null,
                            onTypeChanged: (v) {},
                            onFacultyChanged: (v) {},
                            onCapacityChanged: (v) {},
                            onSave: () =>
                                print(AppLocalizations.of(context)!.saved),
                          ),
                        );
                      },
                      child: Container(
                        height: 40.h,
                        width: 40.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: AppColors.outlineInputBorder,
                          ),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/icons/pencil-square.svg',
                            height: 24.h,
                          ),
                        ),
                      ),
                    ),
                    CupertinoButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => DeleteHallPopup(
                            hallName: 'Hall 1101',
                            onDelete: () => print(
                              AppLocalizations.of(context)!.hallDeleted,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        height: 40.h,
                        width: 40.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: AppColors.greyDark),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            'assets/icons/trash.svg',
                            height: 24.h,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            43.h.ph,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.h),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: infoRow(
                          'assets/icons/users.svg',
                          AppLocalizations.of(context)!.capacity,
                          hallInfo.capacity,
                        ),
                      ),
                      16.w.pw,
                      Expanded(
                        child: infoRow(
                          'assets/icons/type.svg',
                          AppLocalizations.of(context)!.type,
                          hallInfo.type,
                        ),
                      ),
                      16.w.pw,
                      Expanded(
                        child: infoRow(
                          'assets/icons/faculty.svg',
                          AppLocalizations.of(context)!.faculty,
                          hallInfo.faculty,
                        ),
                      ),
                      16.w.pw,
                      Expanded(
                        child: infoRow(
                          'assets/icons/location.svg',
                          AppLocalizations.of(context)!.location,
                          hallInfo.location,
                        ),
                      ),
                    ],
                  ),
                  52.h.ph,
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
