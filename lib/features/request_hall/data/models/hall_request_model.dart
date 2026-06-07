// lib/features/request_hall/data/models/hall_request_model.dart
class HallRequestModel {
  final String purpose;
  final int? hallTypeId;
  final int? dayId;
  final int? startTimeSlotId;
  final int? slotCount;
  final int reservationType;
  final int? capacity;
  final List<int>? departmentIds;
  final int? courseId;
  final int? instructorId;
  final int? levelId;
  final List<int>? groupIds;

  HallRequestModel({
    required this.purpose,
    this.hallTypeId,
    this.dayId,
    this.startTimeSlotId,
    this.slotCount,
    required this.reservationType,
    this.capacity,
    this.departmentIds,
    this.courseId,
    this.instructorId,
    this.levelId,
    this.groupIds,
  });

  Map<String, dynamic> toJson() => buildRequest();

  Map<String, dynamic> buildRequest() {
    final data = <String, dynamic>{
      if (purpose.trim().isNotEmpty) 'purpose': purpose.trim(),
      if (hallTypeId != null && hallTypeId! > 0) 'hallTypeId': hallTypeId,
      if (dayId != null && dayId! > 0) 'dayId': dayId,
      if (startTimeSlotId != null && startTimeSlotId! > 0)
        'startTimeSlotId': startTimeSlotId,
      if (slotCount != null && slotCount! > 0) 'slotCount': slotCount,
      'reservationType': reservationType,
    };

    void addInt(String key, int? value) {
      if (value != null && value > 0) data[key] = value;
    }

    void addList(String key, List<int>? value) {
      final ids = value?.where((id) => id > 0).toList();
      if (ids != null && ids.isNotEmpty) data[key] = ids;
    }

    switch (reservationType) {
      case 0:
      case 1:
        addInt('capacity', capacity);
        addInt('courseId', courseId);
        addInt('instructorId', instructorId);
        addInt('levelId', levelId);
        addList('groupIds', groupIds);
        addList('departmentIds', departmentIds);
        break;
      case 2:
      case 3:
      case 4:
        addInt('instructorId', instructorId);
        addList('departmentIds', departmentIds);
        break;
      case 5:
      case 6:
        break;
    }

    return data;
  }
}
