// lib/features/create_schedule/data/services/reservation_service.dart
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/request_hall/data/models/day_model.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';

class ReservationService {
  final ApiService _apiService;

  ReservationService(this._apiService);

  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await SecureStorageService.getAccessToken();
    return {'Authorization': 'Bearer $token'};
  }

  /// Helper method to check if error is 404 (not found)
  bool _is404Error(dynamic error) {
    try {
      final errorResponse = error.response;
      if (errorResponse != null && errorResponse['statusCode'] == 404) {
        return true;
      }
    } catch (_) {}

    final errorString = error.toString().toLowerCase();
    return errorString.contains('404') || errorString.contains('not found');
  }

  // Get all hall types
  Future<List<HallTypeModel>> getAllTypes() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.get(
        'api/Types/GetAllTypes',
        headers: headers,
      );

      if (response is List) {
        return response.map((json) => HallTypeModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      if (_is404Error(e)) {
        return [];
      }
      rethrow;
    }
  }

  // Get all days
  Future<List<DayModel>> getAllDays() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.get(
        'api/Days/GetAllDays',
        headers: headers,
      );

      if (response is List) {
        return response.map((json) => DayModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      if (_is404Error(e)) {
        return [];
      }
      rethrow;
    }
  }

  // Get all time slots
  Future<List<TimeSlotModel>> getAllSlots() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.get(
        'api/Slots/GetAllSlots',
        headers: headers,
      );

      if (response is List) {
        return response.map((json) => TimeSlotModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      if (_is404Error(e)) {
        return [];
      }
      rethrow;
    }
  }

  // Create reservation
  Future<bool> createReservation({
    required int hallId,
    required int timeSlotId,
    required int dayId,
    required String instName,
    required String subjectName,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      await _apiService.post(
        'api/Reservation/CreateReservation',
        data: {
          'hallId': hallId,
          'timeSlotId': timeSlotId,
          'dayId': dayId,
          'instName': instName,
          'subjectName': subjectName,
        },
        headers: headers,
      );
      return true;
    } catch (e) {
      rethrow;
    }
  }

  // Get all reservations
  Future<List<ReservationModel>> getAllReservations() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.get(
        'api/Reservation/GetAllReservations',
        headers: headers,
      );

      if (response is List) {
        return response.map((json) => ReservationModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      if (_is404Error(e)) {
        return [];
      }
      rethrow;
    }
  }

  // Get reservations by hall ID
  Future<List<ReservationModel>> getReservationsByHallId(int hallId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.get(
        'api/Reservation/GetReservationByHallId?Hallid=$hallId',
        headers: headers,
      );

      if (response is List) {
        return response.map((json) => ReservationModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      if (_is404Error(e)) {
        return [];
      }
      rethrow;
    }
  }

  // Get exam schedule by hall ID
  Future<List<ExamScheduleModel>> getExamScheduleByHallId(int hallId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.get(
        'api/ExamSchedules/GetExamScheduleByHallId?hallId=$hallId',
        headers: headers,
      );

      if (response is List) {
        return response.map((json) => ExamScheduleModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      if (_is404Error(e)) {
        return [];
      }
      rethrow;
    }
  }

  // Delete all reservations for a specific level
  Future<bool> deleteAllReservationsForLevel(int levelId) async {
    try {
      final headers = await _getAuthHeaders();
      await _apiService.delete(
        'api/Reservation/DeleteAllReservationsForSpecificFacultyAndLevel?levelId=$levelId&confirm=true',
        headers: headers,
      );
      return true;
    } catch (e) {
      rethrow;
    }
  }

  // Delete all reservations for ALL levels in the faculty
  Future<bool> deleteAllFacultyReservations() async {
    try {
      final headers = await _getAuthHeaders();
      await _apiService.delete(
        'api/Reservation/DeleteAllReservations?confirm=true',
        headers: headers,
      );
      return true;
    } catch (e) {
      rethrow;
    }
  }
}

// Reservation Model
class ReservationModel {
  final int id;
  final String userId;
  final String userName;
  final int hallId;
  final String hallName;
  final List<TimeSlotModel> timeSlots;
  final int slotCount;
  final int dayId;
  final String dayName;
  final int status;
  final int reservationType;
  final List<String> departmentNames;
  final List<int> departmentIds;
  final int instructorId;
  final String instName;
  final int courseId;
  final String subjectName;
  final int levelId;
  final String levelName;
  final List<int> groupIds;
  final List<String> groupNames;
  final String? imageUrl;

  ReservationModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.hallId,
    required this.hallName,
    required this.timeSlots,
    required this.slotCount,
    required this.dayId,
    required this.dayName,
    required this.status,
    required this.reservationType,
    required this.departmentNames,
    required this.departmentIds,
    required this.instructorId,
    required this.instName,
    required this.courseId,
    required this.subjectName,
    required this.levelId,
    required this.levelName,
    required this.groupIds,
    required this.groupNames,
    this.imageUrl,
  });

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    return ReservationModel(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      hallId: json['hallId'] ?? 0,
      hallName: json['hallName'] ?? '',
      timeSlots: (json['timeSlots'] as List?)
              ?.map((x) => TimeSlotModel.fromJson(x))
              .toList() ??
          [],
      slotCount: json['slotCount'] ?? 0,
      dayId: json['dayId'] ?? 0,
      dayName: json['dayName'] ?? '',
      status: json['status'] ?? 0,
      reservationType: json['reservationType'] ?? 0,
      departmentNames: List<String>.from(json['departmentNames'] ?? []),
      departmentIds: List<int>.from(json['departmentIds'] ?? []),
      instructorId: json['instructorId'] ?? 0,
      instName: json['instName'] ?? '',
      courseId: json['courseId'] ?? 0,
      subjectName: json['subjectName'] ?? '',
      levelId: json['levelId'] ?? 0,
      levelName: json['levelName'] ?? '',
      groupIds: List<int>.from(json['groupIds'] ?? []),
      groupNames: List<String>.from(json['groupNames'] ?? []),
      imageUrl: json['imageUrl'] as String?,
    );
  }

  String get formattedTime {
    if (timeSlots.isEmpty) return '';
    final start = timeSlots.first.startTimeFormatted;
    final end = timeSlots.last.endTimeFormatted; // Assuming they are ordered
    return '$start - $end';
  }

  // To maintain compatibility if needed, though we should use timeSlots
  String get startTime => timeSlots.isNotEmpty ? timeSlots.first.startTime : '';
  String get endTime => timeSlots.isNotEmpty ? timeSlots.last.endTime : '';
}

class ExamScheduleModel {
  final int id;
  final int facultyId;
  final String facultyName;
  final int courseId;
  final String courseName;
  final int levelId;
  final String levelName;
  final int examType;
  final String examDate;
  final String dayName;
  final String startTime;
  final String endTime;
  final int registeredStudentsCount;
  final int totalEffectiveCapacity;
  final String createdAt;
  final String userName;
  final int examRequestId;
  final List<ExamHallInfo> halls;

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
    required this.examRequestId,
    required this.halls,
  });

  factory ExamScheduleModel.fromJson(Map<String, dynamic> json) {
    return ExamScheduleModel(
      id: json['id'] ?? 0,
      facultyId: json['facultyId'] ?? 0,
      facultyName: json['facultyName'] ?? '',
      courseId: json['courseId'] ?? 0,
      courseName: json['courseName'] ?? '',
      levelId: json['levelId'] ?? 0,
      levelName: json['levelName'] ?? '',
      examType: json['examType'] ?? 0,
      examDate: json['examDate'] ?? '',
      dayName: json['dayName'] ?? '',
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      registeredStudentsCount: json['registeredStudentsCount'] ?? 0,
      totalEffectiveCapacity: json['totalEffectiveCapacity'] ?? 0,
      createdAt: json['createdAt'] ?? '',
      userName: json['userName'] ?? '',
      examRequestId: json['examRequestId'] ?? 0,
      halls: (json['halls'] as List?)
              ?.map((x) => ExamHallInfo.fromJson(x))
              .toList() ??
          [],
    );
  }
}

class ExamHallInfo {
  final int hallId;
  final String hallName;
  final int hallCapacity;
  final int effectiveCapacity;

  ExamHallInfo({
    required this.hallId,
    required this.hallName,
    required this.hallCapacity,
    required this.effectiveCapacity,
  });

  factory ExamHallInfo.fromJson(Map<String, dynamic> json) {
    return ExamHallInfo(
      hallId: json['hallId'] ?? 0,
      hallName: json['hallName'] ?? '',
      hallCapacity: json['hallCapacity'] ?? 0,
      effectiveCapacity: json['effectiveCapacity'] ?? 0,
    );
  }
}
