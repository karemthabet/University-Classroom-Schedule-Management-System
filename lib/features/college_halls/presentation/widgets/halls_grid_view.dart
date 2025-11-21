// features/college_halls/presentation/widgets/halls_grid_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/custom_hall_grid_card.dart';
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
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount:
            MediaQuery.of(context).size.width > 1200
                ? 5
                : MediaQuery.of(context).size.width > 800
                ? 4
                : 3, // 3 على الموبايل، 4 على التابلت، 5 على الديسكتوب
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 1.1, // أجمل نسبة للكارد الصغير
      ),
      itemCount: halls.length,
      itemBuilder: (context, index) {
        final hall = halls[index];
        final hallInfo = HallInfo(
          id: hall.id,
          hallNumber: hall.number ?? 'N/A',
          capacity: hall.capacityOfStudy.toString() ?? 'غير محدد',
          type: hall.hallTypeName ?? 'غير محدد',
          faculty:
              hall.primaryFacultyName ??
              hall.facultyNames.firstOrNull ??
              'غير محدد',
          location: 'Building ?, Floor ?',
        );

        return CustomHallGridCard(
          hallInfo: hallInfo,
          onTap: () => onHallPressed?.call(hallInfo),
        );
      },
    );
  }
}
