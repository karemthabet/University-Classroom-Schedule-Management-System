// lib/features/request_hall/data/models/hall_request_model.dart
class HallRequestModel {
  final String purpose;
  final int hallTypeId;
  final int dayId;
  final int timeSlotId;
  final int capacity;
  final String doctorName;
  final String subjectName;

  HallRequestModel({
    required this.purpose,
    required this.hallTypeId,
    required this.dayId,
    required this.timeSlotId,
    required this.capacity,
    required this.doctorName,
    required this.subjectName,
  });

  Map<String, dynamic> toJson() {
    return {
      'purpose': purpose,
      'hallTypeId': hallTypeId,
      'dayId': dayId,
      'timeSlotId': timeSlotId,
      'capacity': capacity,
      'doctorName': doctorName,
      'subjectName': subjectName,
    };
  }
}
