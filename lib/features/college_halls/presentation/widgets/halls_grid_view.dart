import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/custom_hall_details_card.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

class HallsGridView extends StatelessWidget {
  const HallsGridView({super.key, this.onHallPressed, required this.halls});
  final void Function(HallInfo hallInfo)? onHallPressed;
  final List<CollegeHall> halls;

  @override
  Widget build(BuildContext context) {
    if (halls.isEmpty) {
      return const Center(child: Text('No halls available'));
    }

    return GridView.builder(
      itemCount: halls.length,
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 1.2,
      ),
      itemBuilder: (context, index) {
        final hall = halls[index];
        final hallInfo = HallInfo(
          hallNumber: hall.number ?? 'N/A',
          capacity: hall.capacityOfStudy?.toString() ?? 'N/A',
          type: hall.hallTypeName ?? 'N/A',
          faculty: hall.primaryFacultyName ?? hall.facultyNames?.first ?? 'N/A',
          location:
              'Building N/A, Floor N/A', // Since these are not in the model
        );

        return CustomHallDetailsCard(
          hallInfo: hallInfo,
          onPressed: () {
            if (onHallPressed != null) onHallPressed!(hallInfo);
          },
        );
      },
    );
  }
}
