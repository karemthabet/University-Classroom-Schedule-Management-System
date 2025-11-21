import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/custom_hall_grid_assign_card.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/custom_hall_grid_primary_card.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

class HallsGridViewAssigned extends StatelessWidget {
  const HallsGridViewAssigned({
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
      return const Center(child: Text('No halls available'));
    }

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount:
            MediaQuery.of(context).size.width > 1200
                ? 5
                : MediaQuery.of(context).size.width > 800
                ? 4
                : 3,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 1.1,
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

        return CustomHallGridAssignCard(
          hallInfo: hallInfo,
          onTap: () => onHallPressed?.call(hallInfo),
          facultyId: facultyId, 
        );
      },
    );
  }
}
