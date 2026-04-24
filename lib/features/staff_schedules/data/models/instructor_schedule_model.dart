import 'package:whatsapp/features/level_schedules/data/models/level_reservation_model.dart';

class InstructorScheduleModel {
  final int instructorId;
  final String instructorName;
  final List<LevelReservationModel> reservations;

  InstructorScheduleModel({
    required this.instructorId,
    required this.instructorName,
    required this.reservations,
  });

  factory InstructorScheduleModel.fromJson(Map<String, dynamic> json) {
    return InstructorScheduleModel(
      instructorId: json['instructorId'] as int,
      instructorName: json['instructorName'] ?? '',
      reservations: (json['reservations'] as List?)
              ?.map((e) => LevelReservationModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
