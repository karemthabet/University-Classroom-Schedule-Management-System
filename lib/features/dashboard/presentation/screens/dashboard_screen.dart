import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/helper/extensions.dart';
import 'package:whatsapp/core/utils/styles/app_text_styles.dart';
import 'package:whatsapp/features/dashboard/data/models/building_model.dart';
import 'package:whatsapp/features/dashboard/presentation/widgets/building_occupancy_section.dart';
import 'package:whatsapp/features/dashboard/presentation/widgets/dashboard_stat_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onPressed});
  final void Function(BuildingModel building) onPressed;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            48.h.ph,
            Text('Dashboard', style: AppTextStyles.displayMedium(context)),
            12.h.ph,
            Text(
              'An Overview of University Hall Management System Statistics',
              style: AppTextStyles.bodyLarge(
                context,
              ).copyWith(color: const Color(0xff7E7E7E)),
            ),
            72.h.ph,
            const DashboardSummary(),
            56.h.ph,
            BuildingOccupancySection(onBuildingPressed: onPressed),
            44.h.ph,
          ],
        ),
      ),
    );
  }
}
