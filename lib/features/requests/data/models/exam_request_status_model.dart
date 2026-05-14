class ExamRequestStatusModel {
  final int id;
  final int facultyId;
  final String facultyName;
  final int courseId;
  final String courseName;
  final int levelId;
  final String levelName;
  final int examType;
  final DateTime examDate;
  final String dayName;
  final String startTime;
  final String endTime;
  final int registeredStudentsCount;
  final int status;
  final String? rejectionReason;
  final DateTime createdAt;
  final String userName;
  final int? examScheduleId;
  final List<AssignedHall>? assignedHalls;

  ExamRequestStatusModel({
    required this.id,
    required this.facultyId,
    required this.facultyName,
    required this.courseId,
    required this.courseName,
    required this.levelId,
    required this.levelName,
    required this.examType,
    required this.examDate,
    required this.dayName,
    required this.startTime,
    required this.endTime,
    required this.registeredStudentsCount,
    required this.status,
    this.rejectionReason,
    required this.createdAt,
    required this.userName,
    this.examScheduleId,
    this.assignedHalls,
  });

  factory ExamRequestStatusModel.fromJson(Map<String, dynamic> json) {
    return ExamRequestStatusModel(
      id: json['id'] ?? 0,
      facultyId: json['facultyId'] ?? 0,
      facultyName: json['facultyName'] ?? '',
      courseId: json['courseId'] ?? 0,
      courseName: json['courseName'] ?? '',
      levelId: json['levelId'] ?? 0,
      levelName: json['levelName'] ?? '',
      examType: json['examType'] ?? 0,
      examDate: json['examDate'] != null ? DateTime.parse(json['examDate']) : DateTime.now(),
      dayName: json['dayName'] ?? '',
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      registeredStudentsCount: json['registeredStudentsCount'] ?? 0,
      status: json['status'] ?? 0,
      rejectionReason: json['rejectionReason'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : DateTime.now(),
      userName: json['userName'] ?? '',
      examScheduleId: json['examScheduleId'],
      assignedHalls: json['assignedHalls'] != null
          ? (json['assignedHalls'] as List)
              .map((e) => AssignedHall.fromJson(e))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'facultyId': facultyId,
      'facultyName': facultyName,
      'courseId': courseId,
      'courseName': courseName,
      'levelId': levelId,
      'levelName': levelName,
      'examType': examType,
      'examDate': examDate.toIso8601String(),
      'dayName': dayName,
      'startTime': startTime,
      'endTime': endTime,
      'registeredStudentsCount': registeredStudentsCount,
      'status': status,
      'rejectionReason': rejectionReason,
      'createdAt': createdAt.toIso8601String(),
      'userName': userName,
      'examScheduleId': examScheduleId,
      'assignedHalls': assignedHalls?.map((e) => e.toJson()).toList(),
    };
  }
}

class AssignedHall {
  final int hallId;
  final String hallName;
  final int hallCapacity;
  final int effectiveCapacity;

  AssignedHall({
    required this.hallId,
    required this.hallName,
    required this.hallCapacity,
    required this.effectiveCapacity,
  });

  factory AssignedHall.fromJson(Map<String, dynamic> json) {
    return AssignedHall(
      hallId: json['hallId'] ?? 0,
      hallName: json['hallName'] ?? '',
      hallCapacity: json['hallCapacity'] ?? 0,
      effectiveCapacity: json['effectiveCapacity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hallId': hallId,
      'hallName': hallName,
      'hallCapacity': hallCapacity,
      'effectiveCapacity': effectiveCapacity,
    };
  }
}
