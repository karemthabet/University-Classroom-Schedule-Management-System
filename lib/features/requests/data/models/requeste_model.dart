import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';

class RequestModel {
  final int id;
  final String createdAt;
  final String purpose;
  final int status; // 0 = Pending, 1 = Assigned, 2 = Cancelled/Rejected
  final String userName;
  final String instName;
  final String subjectName;
  final String hallTypeName;
  final String dayName;
  final List<TimeSlotModel> timeSlots;
  final int slotCount;
  final int capacity;
  final int reservationType;
  final List<int> departmentIds;
  final List<String> departmentNames;
  final String facultyName;
  final String? assignedHallNumber;
  final String? rejectionReason;
  final int courseId;
  final int instructorId;
  final int levelId;
  final List<int> groupIds;
  final List<String> groupNames;

  RequestModel({
    required this.id,
    required this.createdAt,
    required this.purpose,
    required this.status,
    required this.userName,
    required this.instName,
    required this.subjectName,
    required this.hallTypeName,
    required this.dayName,
    required this.timeSlots,
    required this.slotCount,
    required this.capacity,
    required this.reservationType,
    required this.departmentIds,
    required this.departmentNames,
    required this.facultyName,
    this.assignedHallNumber,
    this.rejectionReason,
    required this.courseId,
    required this.instructorId,
    required this.levelId,
    required this.groupIds,
    required this.groupNames,
  });

  // ========== Getters ==========
  bool get isPending => status == 0;
  bool get isAssigned => status == 1;
  bool get isCancelled => status == 2;
  bool get isRejected => status == 2;

  String get statusText {
    switch (status) {
      case 0:
        return 'Pending';
      case 1:
        return 'Assigned';
      case 2:
        return 'Rejected';
      default:
        return 'Unknown';
    }
  }

  String get formattedTime {
    if (timeSlots.isEmpty) return 'No Time';
    
    // Sort time slots by ID to ensure correct order
    final sortedSlots = List<TimeSlotModel>.from(timeSlots)
      ..sort((a, b) => a.id.compareTo(b.id));

    final startTimeFormatted = sortedSlots.first.startTimeFormatted;
    final endTimeFormatted = sortedSlots.last.endTimeFormatted;

    return '$startTimeFormatted - $endTimeFormatted';
  }

  String get formattedDate {
    try {
      final dateTime = DateTime.parse(createdAt);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[dateTime.month - 1]} ${dateTime.day}, ${dateTime.year}';
    } catch (e) {
      return createdAt;
    }
  }

  factory RequestModel.fromJson(Map<String, dynamic> json) {
    return RequestModel(
      id: json['id'] ?? 0,
      createdAt: json['createdAt'] ?? '',
      purpose: json['purpose'] ?? '',
      status: json['status'] ?? 0,
      userName: json['userName'] ?? '',
      instName: json['instName'] ?? '',
      subjectName: json['subjectName'] ?? '',
      hallTypeName: json['hallTypeName'] ?? '',
      dayName: json['dayName'] ?? '',
      timeSlots: (json['timeSlots'] as List<dynamic>?)
              ?.map((e) => TimeSlotModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      slotCount: json['slotCount'] ?? 0,
      capacity: json['capacity'] ?? 0,
      reservationType: json['reservationType'] ?? 0,
      departmentIds: List<int>.from(json['departmentIds'] ?? []),
      departmentNames: List<String>.from(json['departmentNames'] ?? []),
      facultyName: json['facultyName'] ?? '',
      assignedHallNumber: json['assignedHallNumber'],
      rejectionReason: json['rejectionReason'],
      courseId: json['courseId'] ?? 0,
      instructorId: json['instructorId'] ?? 0,
      levelId: json['levelId'] ?? 0,
      groupIds: List<int>.from(json['groupIds'] ?? []),
      groupNames: List<String>.from(json['groupNames'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt,
      'purpose': purpose,
      'status': status,
      'userName': userName,
      'instName': instName,
      'subjectName': subjectName,
      'hallTypeName': hallTypeName,
      'dayName': dayName,
      'timeSlots': timeSlots.map((e) => e.toJson()).toList(),
      'slotCount': slotCount,
      'capacity': capacity,
      'reservationType': reservationType,
      'departmentIds': departmentIds,
      'departmentNames': departmentNames,
      'facultyName': facultyName,
      'assignedHallNumber': assignedHallNumber,
      'rejectionReason': rejectionReason,
      'courseId': courseId,
      'instructorId': instructorId,
      'levelId': levelId,
      'groupIds': groupIds,
      'groupNames': groupNames,
    };
  }
}
