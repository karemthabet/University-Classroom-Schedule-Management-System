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
  });

  factory ExamRequestStatusModel.fromJson(Map<String, dynamic> json) {
    return ExamRequestStatusModel(
      id: json['id'],
      facultyId: json['facultyId'],
      facultyName: json['facultyName'],
      courseId: json['courseId'],
      courseName: json['courseName'],
      levelId: json['levelId'],
      levelName: json['levelName'],
      examType: json['examType'],
      examDate: DateTime.parse(json['examDate']),
      dayName: json['dayName'],
      startTime: json['startTime'],
      endTime: json['endTime'],
      registeredStudentsCount: json['registeredStudentsCount'],
      status: json['status'],
      rejectionReason: json['rejectionReason'],
      createdAt: DateTime.parse(json['createdAt']),
      userName: json['userName'],
      examScheduleId: json['examScheduleId'],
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
    };
  }
}
