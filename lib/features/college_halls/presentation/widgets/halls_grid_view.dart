import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/widgets/empty_state_widget.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/college_halls/presentation/widgets/custom_hall_grid_primary_card.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';
import 'package:whatsapp/l10n/app_localizations.dart';

class HallsGridViewPrimary extends StatelessWidget {
  const HallsGridViewPrimary({
    super.key,
    this.onHallPressed,
    required this.halls,
    this.facultyId,
    this.isReadOnly = false,
  });

  final void Function(HallInfo hallInfo)? onHallPressed;
  final List<CollegeHall> halls;
  final int? facultyId;
  final bool isReadOnly;

  @override
  Widget build(BuildContext context) {
    if (halls.isEmpty) {
      return EmptyStateWidget.noHalls(
        context,
        facultyName: facultyId != null ? 'this faculty' : null,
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
          examCapacity: hall.capacityOfExam?.toString(),
          type: hall.hallTypeName,
          faculty: hall.primaryFacultyName,
          facultyNames: hall.facultyNames,
          location: AppLocalizations.of(context)!.buildingFloor,
        );

        return CustomHallGridPrimaryCard(
          hallInfo: hallInfo,
          onTap: () => onHallPressed?.call(hallInfo),
          facultyId: facultyId,
          isReadOnly: isReadOnly,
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

// Spacing extension removed as it's now in core/widgets/empty_state_widget.dart
