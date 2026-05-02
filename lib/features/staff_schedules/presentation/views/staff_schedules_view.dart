import 'package:flutter/material.dart';
import 'package:whatsapp/features/staff_schedules/presentation/views/widgets/staff_schedules_body.dart';

class StaffSchedulesView extends StatelessWidget {
  final String? initialSearchQuery;
  const StaffSchedulesView({super.key, this.initialSearchQuery});

  @override
  Widget build(BuildContext context) {
    return StaffSchedulesBody(initialSearchQuery: initialSearchQuery);
  }
}
