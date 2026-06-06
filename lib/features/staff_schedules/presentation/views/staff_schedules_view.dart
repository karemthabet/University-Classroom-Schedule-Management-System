import 'package:flutter/material.dart';
import 'package:whatsapp/features/staff_schedules/presentation/views/widgets/staff_schedules_body.dart';

class StaffSchedulesView extends StatelessWidget {
  final String? initialSearchQuery;
  final int? facultyId;
  final bool hideHeader;
  const StaffSchedulesView({
    super.key,
    this.initialSearchQuery,
    this.facultyId,
    this.hideHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    return StaffSchedulesBody(
      initialSearchQuery: initialSearchQuery,
      facultyId: facultyId,
      hideHeader: hideHeader,
    );
  }
}
