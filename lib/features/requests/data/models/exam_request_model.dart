// lib/features/requests/data/models/exam_request_model.dart

class ExamRequestModel {
  final int courseId;
  final int levelId;
  final int examType; // 0 for midterm, 1 for final
  final DateTime examDate;
  final String dayName;
  final String startTime;
  final String endTime;
  final int registeredStudentsCount;

  ExamRequestModel({
    required this.courseId,
    required this.levelId,
    required this.examType,
    required this.examDate,
    required this.dayName,
    required this.startTime,
    required this.endTime,
    required this.registeredStudentsCount,
  });

  Map<String, dynamic> toJson() {
    return {
      "courseId": courseId,
      "levelId": levelId,
      "examType": examType,
      "examDate": examDate.toIso8601String(),
      "dayName": dayName,
      "startTime": startTime,
      "endTime": endTime,
      "registeredStudentsCount": registeredStudentsCount,
    };
  }

  factory ExamRequestModel.fromJson(Map<String, dynamic> json) {
    return ExamRequestModel(
      courseId: json['courseId'],
      levelId: json['levelId'],
      examType: json['examType'],
      examDate: DateTime.parse(json['examDate']),
      dayName: json['dayName'],
      startTime: json['startTime'],
      endTime: json['endTime'],
      registeredStudentsCount: json['registeredStudentsCount'],
    );
  }
}
