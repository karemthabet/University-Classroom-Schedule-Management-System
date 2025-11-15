// lib/features/request_hall/data/models/hall_request_model.dart
class HallRequestModel {
  final String purpose;
  final int hallTypeId;
  final int dayId;
  final int timeSlotId;
  final int capacity;

  HallRequestModel({
    required this.purpose,
    required this.hallTypeId,
    required this.dayId,
    required this.timeSlotId,
    required this.capacity,
  });

  Map<String, dynamic> toJson() {
    return {
      'purpose': purpose,
      'hallTypeId': hallTypeId,
      'dayId': dayId,
      'timeSlotId': timeSlotId,
      'capacity': capacity,
    };
  }
}