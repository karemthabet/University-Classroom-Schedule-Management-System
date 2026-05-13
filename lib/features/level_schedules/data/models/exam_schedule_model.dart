
class ExamScheduleModel {
  final int id;
  final int facultyId;
  final String facultyName;
  final int courseId;
  final String courseName;
  final int levelId;
  final String levelName;
  final int examType; // 0 for Mid, 1 for Final
  final DateTime examDate;
  final String dayName;
  final String startTime;
  final String endTime;
  final int registeredStudentsCount;
  final int totalEffectiveCapacity;
  final DateTime createdAt;
  final String userName;
  final int? examRequestId;
  final List<ExamHallModel> halls;

  ExamScheduleModel({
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
    required this.totalEffectiveCapacity,
    required this.createdAt,
    required this.userName,
    this.examRequestId,
    required this.halls,
  });

  factory ExamScheduleModel.fromJson(Map<String, dynamic> json) {
    return ExamScheduleModel(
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
      totalEffectiveCapacity: json['totalEffectiveCapacity'],
      createdAt: DateTime.parse(json['createdAt']),
      userName: json['userName'],
      examRequestId: json['examRequestId'],
      halls: (json['halls'] as List?)
              ?.map((e) => ExamHallModel.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class ExamHallModel {
  final int hallId;
  final String hallName;
  final int hallCapacity;
  final int effectiveCapacity;

  ExamHallModel({
    required this.hallId,
    required this.hallName,
    required this.hallCapacity,
    required this.effectiveCapacity,
  });

  factory ExamHallModel.fromJson(Map<String, dynamic> json) {
    return ExamHallModel(
      hallId: json['hallId'],
      hallName: json['hallName'],
      hallCapacity: json['hallCapacity'],
      effectiveCapacity: json['effectiveCapacity'],
    );
  }
}
