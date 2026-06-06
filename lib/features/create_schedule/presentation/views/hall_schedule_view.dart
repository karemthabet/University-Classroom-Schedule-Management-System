import 'package:flutter/material.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/widgets/hall_schedule_body.dart';
import 'package:whatsapp/features/hall_details/data/models/hall_info.dart';

class HallScheduleView extends StatelessWidget {
  const HallScheduleView({super.key, required this.hallInfo, this.isExamMode});

  final HallInfo hallInfo;
  final bool? isExamMode;

  @override
  Widget build(BuildContext context) {
    return HallScheduleBody(hallInfo: hallInfo, isExamMode: isExamMode);
  }
}
