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
    required String doctorName,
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
          'doctorName': doctorName,
          'subjectName': subjectName,
        },
        headers: headers,
      );
      return true;
    } catch (e) {
      throw Exception('Error creating reservation: $e');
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
}

// Reservation Model
class ReservationModel {
  final int id;
  final String userId;
  final String userName;
  final int hallId;
  final String hallName;
  final int timeSlotId;
  final String startTime;
  final String endTime;
  final int dayId;
  final String dayName;
  final String createdAt;
  final int status;
  final String doctorName;
  final String subjectName;

  ReservationModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.hallId,
    required this.hallName,
    required this.timeSlotId,
    required this.startTime,
    required this.endTime,
    required this.dayId,
    required this.dayName,
    required this.createdAt,
    required this.status,
    required this.doctorName,
    required this.subjectName,
  });

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    return ReservationModel(
      id: json['id'] ?? 0,
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      hallId: json['hallId'] ?? 0,
      hallName: json['hallName'] ?? '',
      timeSlotId: json['timeSlotId'] ?? 0,
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      dayId: json['dayId'] ?? 0,
      dayName: json['dayName'] ?? '',
      createdAt: json['createdAt'] ?? '',
      doctorName: json['doctorName'] ?? '',
      subjectName: json['subjectName'] ?? '',
      status: json['status'] ?? 0,
    );
  }

  String get formattedTime {
    final start = _formatTime(startTime);
    final end = _formatTime(endTime);
    return '$start - $end';
  }

  String _formatTime(String time) {
    try {
      final parts = time.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = parts[1];
        return '${hour.toString().padLeft(2, '0')}:$minute';
      }
      return time;
    } catch (e) {
      return time;
    }
  }
}
