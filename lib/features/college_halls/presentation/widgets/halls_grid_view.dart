import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/custom_hall_details_card.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

class HallsGridView extends StatelessWidget {
  const HallsGridView({super.key, this.onHallPressed});
  final void Function(HallInfo hallInfo)? onHallPressed;

  @override
  Widget build(BuildContext context) {
    final halls = [
      HallInfo(
        hallNumber: 'A101',
        capacity: '50',
        type: 'Lecture',
        faculty: 'Engineering',
        location: 'Building 2, Floor 1',
      ),
      HallInfo(
        hallNumber: 'B202',
        capacity: '30',
        type: 'Lab',
        faculty: 'Computer Science',
        location: 'Building 3, Floor 2',
      ),
      HallInfo(
        hallNumber: 'C303',
        capacity: '80',
        type: 'Seminar',
        faculty: 'Medicine',
        location: 'Building 1, Floor 3',
      ),
      HallInfo(
        hallNumber: 'D404',
        capacity: '40',
        type: 'Lecture',
        faculty: 'Law',
        location: 'Building 5, Floor 4',
      ),
      HallInfo(
        hallNumber: 'E505',
        capacity: '60',
        type: 'Lab',
        faculty: 'Science',
        location: 'Building 4, Floor 5',
      ),
    ];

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
        return CustomHallDetailsCard(
          hallInfo: halls[index],
          onPressed: () {
            // if (onHallPressed != null) onHallPressed!(halls[index]);
          },
        );
      },
    );
  }
}
