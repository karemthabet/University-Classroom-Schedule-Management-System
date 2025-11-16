// lib/features/requests/data/services/request_service.dart
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_request_model.dart';
import 'package:whatsapp/features/requests/data/models/requeste_model.dart';
import 'package:whatsapp/features/requests/data/models/available_hall_model.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/request_hall/data/models/day_model.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';

class RequestsService {
  final ApiService _apiService;

  RequestsService(this._apiService);

  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await SecureStorageService.getAccessToken();
    return {
      'Authorization': 'Bearer $token',
    };
  }
 Future<bool> createHallRequest(HallRequestModel request) async {
    final token = await SecureStorageService.getAccessToken();

    try {
      await _apiService.post(
        'api/Requests/CreateRequest',
        data: request.toJson(),
        headers: {'Authorization': 'Bearer $token'},
      );

      return true;
    } catch (e) {
      throw Exception('Error creating request: $e');
    }
  }

  Future<List<RequestModel>> getAllRequests() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.get(
        'api/Requests/GetAllRequests',
        headers: headers,
      );

      if (response is List) {
        return response.map((json) => RequestModel.fromJson(json)).toList();
      } else {
        throw Exception('Invalid response format for requests');
      }
    } catch (e) {
      throw Exception('Error fetching requests: $e');
    }
  }

  Future<List<RequestModel>> getPendingRequests() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.get(
        'api/Requests/GetAllPendingRequests',
        headers: headers,
      );

      if (response is List) {
        return response.map((json) => RequestModel.fromJson(json)).toList();
      } else {
        throw Exception('Invalid response format for pending requests');
      }
    } catch (e) {
      throw Exception('Error fetching pending requests: $e');
    }
  }

  Future<List<RequestModel>> getApprovedRequests() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.get(
        'api/Requests/GetAllApprovedRequests',
        headers: headers,
      );

      if (response is List) {
        return response.map((json) => RequestModel.fromJson(json)).toList();
      } else {
        throw Exception('Invalid response format for approved requests');
      }
    } catch (e) {
      throw Exception('Error fetching approved requests: $e');
    }
  }

  Future<List<RequestModel>> getRejectedRequests() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.get(
        'api/Requests/GetAllRejectedRequests',
        headers: headers,
      );

      if (response is List) {
        return response.map((json) => RequestModel.fromJson(json)).toList();
      } else {
        throw Exception('Invalid response format for rejected requests');
      }
    } catch (e) {
      throw Exception('Error fetching rejected requests: $e');
    }
  }

  Future<List<AvailableHallModel>> getAvailableHallsForRequest(
      int requestId) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.get(
        'api/Halls/GetAvailableHallsForRequest?requestId=$requestId',
        headers: headers,
      );

      if (response is List) {
        return response
            .map((json) => AvailableHallModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Invalid response format for available halls');
      }
    } catch (e) {
      throw Exception('Error fetching available halls: $e');
    }
  }

  Future<bool> approveRequest({
    required int requestId,
    required int hallId,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      await _apiService.patch(
        'api/Requests/ApproveRequest?hallId=$hallId&requestId=$requestId',
        data: {},
        headers: headers,
      );
      return true;
    } catch (e) {
      throw Exception('Error approving request: $e');
    }
  }

  Future<bool> rejectRequest(
    int requestId, {
    required String rejectionReason,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      await _apiService.patch(
        'api/Requests/RejectRequest?requestId=$requestId',
        data: {
          'rejectionReason': rejectionReason,
        },
        headers: headers,
      );
      return true;
    } catch (e) {
      throw Exception('Error rejecting request: $e');
    }
  }

  
  Future<bool> updateRequest({
    required int requestId,
    required String purpose,
    required int hallTypeId,
    required int dayId,
    required int timeSlotId,
    required int capacity,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      await _apiService.put(
        'api/Requests/UpdateRequest?requestId=$requestId',
        data: {
          'purpose': purpose,
          'hallTypeId': hallTypeId,
          'dayId': dayId,
          'timeSlotId': timeSlotId,
          'capacity': capacity,
        },
        headers: headers,
      );
      return true;
    } catch (e) {
      throw Exception('Error updating request: $e');
    }
  }

  
  Future<bool> deleteRequest(int requestId) async {
    try {
      final headers = await _getAuthHeaders();
      await _apiService.delete(
        'api/Requests/DeleteRequest?requestId=$requestId',
        headers: headers,
      );
      return true;
    } catch (e) {
      throw Exception('Error deleting request: $e');
    }
  }

  
  Future<List<HallTypeModel>> getAllTypes() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.get(
        'api/Types/GetAllTypes',
        headers: headers,
      );

      if (response is List) {
        return response.map((json) => HallTypeModel.fromJson(json)).toList();
      } else {
        throw Exception('Invalid response format for hall types');
      }
    } catch (e) {
      throw Exception('Error fetching hall types: $e');
    }
  }

  Future<List<DayModel>> getAllDays() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.get(
        'api/Days/GetAllDays',
        headers: headers,
      );

      if (response is List) {
        return response.map((json) => DayModel.fromJson(json)).toList();
      } else {
        throw Exception('Invalid response format for days');
      }
    } catch (e) {
      throw Exception('Error fetching days: $e');
    }
  }

  Future<List<TimeSlotModel>> getAllSlots() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.get(
        'api/Slots/GetAllSlots',
        headers: headers,
      );

      if (response is List) {
        return response.map((json) => TimeSlotModel.fromJson(json)).toList();
      } else {
        throw Exception('Invalid response format for time slots');
      }
    } catch (e) {
      throw Exception('Error fetching time slots: $e');
    }
  }
}