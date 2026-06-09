import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';

class LevelReservationModel {
  final int id;
  final String userId;
  final String userName;
  final int hallId;
  final String hallName;
  final int dayId;
  final String dayName;
  final List<TimeSlotModel> timeSlots;
  final int slotCount;
  final int? startTimeSlotId;
  final int status;
  final int reservationType;
  final List<String> departmentNames;
  final List<int> departmentIds;
  final int? instructorId;
  final String instName;
  final int? courseId;
  final String subjectName;
  final int? levelId;
  final String levelName;
  final List<int> groupIds;
  final List<String> groupNames;
  final String? customDate;
  final String? customStartTime;
  final String? customEndTime;
  final int? registeredStudentsCount;
  final String? imageUrl;

  LevelReservationModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.hallId,
    required this.hallName,
    required this.dayId,
    required this.dayName,
    required this.timeSlots,
    required this.slotCount,
    required this.status,
    required this.reservationType,
    required this.departmentNames,
    required this.departmentIds,
    this.instructorId,
    required this.instName,
    this.courseId,
    required this.subjectName,
    this.levelId,
    required this.levelName,
    required this.groupIds,
    required this.groupNames,
    this.startTimeSlotId,
    this.customDate,
    this.customStartTime,
    this.customEndTime,
    this.registeredStudentsCount,
    this.imageUrl,
  });

  factory LevelReservationModel.fromJson(Map<String, dynamic> json) {
    return LevelReservationModel(
      id: json['id'] as int,
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      hallId: json['hallId'] as int,
      hallName: json['hallName'] ?? '',
      dayId: json['dayId'] as int,
      dayName: json['dayName'] ?? '',
      timeSlots: (json['timeSlots'] as List?)
              ?.map((e) => TimeSlotModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      slotCount: json['slotCount'] as int,
      startTimeSlotId: json['startTimeSlotId'] as int?,
      status: json['status'] as int,
      reservationType: json['reservationType'] as int,
      departmentNames: (json['departmentNames'] as List?)
              ?.map((e) => e.toString().trim())
              .toList() ??
          [],
      departmentIds: List<int>.from(json['departmentIds'] ?? []),
      instructorId: json['instructorId'] as int?,
      instName: json['instName'] ?? '',
      courseId: json['courseId'] as int?,
      subjectName: json['subjectName'] ?? '',
      levelId: json['levelId'] as int?,
      levelName: json['levelName'] ?? '',
      groupIds: List<int>.from(json['groupIds'] ?? []),
      groupNames: (json['groupNames'] as List?)
              ?.map((e) => e.toString().trim())
              .toList() ??
          [],
      customDate: json['customDate'] as String?,
      customStartTime: json['customStartTime'] as String?,
      customEndTime: json['customEndTime'] as String?,
      registeredStudentsCount: _parseStudentCount(json),
      imageUrl: json['imageUrl'] as String?,
    );
  }

  static int? _parseStudentCount(Map<String, dynamic> json) {
    // API may return either 'registeredStudentsCount' or 'numberOfStudents'
    // and the value can be int or String
    final raw = json['registeredStudentsCount'] ?? json['numberOfStudents'];
    if (raw == null) return null;
    if (raw is int) return raw;
    if (raw is String) return int.tryParse(raw);
    return null;
  }
}
