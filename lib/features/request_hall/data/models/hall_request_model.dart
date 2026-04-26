// lib/features/request_hall/data/models/hall_request_model.dart
class HallRequestModel {
  final String purpose;
  final int hallTypeId;
  final int dayId;
  final int startTimeSlotId;
  final int slotCount;
  final int capacity;
  final int reservationType;
  final List<int> departmentIds;
  final int courseId;
  final int instructorId;
  final int levelId;
  final List<int> groupIds;

  HallRequestModel({
    required this.purpose,
    required this.hallTypeId,
    required this.dayId,
    required this.startTimeSlotId,
    required this.slotCount,
    required this.capacity,
    required this.reservationType,
    required this.departmentIds,
    required this.courseId,
    required this.instructorId,
    required this.levelId,
    required this.groupIds,
  });

  Map<String, dynamic> toJson() {
    return {
      'purpose': purpose,
      'hallTypeId': hallTypeId,
      'dayId': dayId,
      'startTimeSlotId': startTimeSlotId,
      'slotCount': slotCount,
      'capacity': capacity,
      'reservationType': reservationType,
      'departmentIds': departmentIds,
      'courseId': courseId,
      'instructorId': instructorId,
      'levelId': levelId,
      'groupIds': groupIds,
    };
  }
}
