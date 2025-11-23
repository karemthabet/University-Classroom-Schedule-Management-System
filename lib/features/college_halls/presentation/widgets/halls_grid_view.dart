import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/custom_hall_grid_primary_card.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

class HallsGridViewPrimary extends StatelessWidget {
  const HallsGridViewPrimary({
    super.key,
    this.onHallPressed,
    required this.halls,
    this.facultyId,
  });

  final void Function(HallInfo hallInfo)? onHallPressed;
  final List<CollegeHall> halls;
  final int? facultyId;

  @override
  Widget build(BuildContext context) {
    if (halls.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.meeting_room_outlined,
              size: 80.sp,
              color: Colors.grey[400],
            ),
            16.h.ph,
            Text(
              'No halls available',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            8.h.ph,
            Text(
              'There are no halls available to this faculty yet',
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _getCrossAxisCount(context),
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: _getChildAspectRatio(context),
      ),
      itemCount: halls.length,
      itemBuilder: (context, index) {
        final hall = halls[index];
        final hallInfo = HallInfo(
          id: hall.id,
          hallNumber: hall.number,
          capacity: hall.capacityOfStudy.toString(),
          type: hall.hallTypeName,
          faculty: hall.primaryFacultyName,
          location: 'Building ?, Floor ?',
        );

        return CustomHallGridPrimaryCard(
          hallInfo: hallInfo,
          onTap: () => onHallPressed?.call(hallInfo),
          facultyId: facultyId,
        );
      },
    );
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1400) return 5;
    if (width > 1100) return 4;
    if (width > 800) return 3;
    if (width > 600) return 2;
    return 1;
  }

  double _getChildAspectRatio(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    // Increased aspect ratio to give cards more vertical space and prevent overflow
    if (width > 1400) return 0.7;
    if (width > 1100) return 0.75;
    if (width > 800) return 0.8;
    if (width > 600) return 0.85;
    return 0.9;
  }
}

extension _Spacing on num {
  Widget get ph => SizedBox(height: toDouble());
  Widget get pw => SizedBox(width: toDouble());
}
