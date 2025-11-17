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

  /// Helper method to extract error message from API response
  String _extractErrorMessage(dynamic error) {
    try {
      // Try to get error message from response
      final errorResponse = error.response;
      if (errorResponse != null) {
        // Check for 'error' field
        if (errorResponse['error'] is String && errorResponse['error'].isNotEmpty) {
          return errorResponse['error'];
        }
        // Check for 'message' field
        if (errorResponse['message'] is String && errorResponse['message'].isNotEmpty) {
          return errorResponse['message'];
        }
      }
    } catch (_) {
      // If parsing fails, fall through to default message
    }
    
    // Default fallback message
    return 'Unable to load data';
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
      throw Exception(_extractErrorMessage(e));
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
      }
      
      // If response is not a list, return empty list
      return [];
    } catch (e) {
      // If 404, return empty list (this is normal - no requests yet)
      if (_is404Error(e)) {
        return [];
      }
      // For other real errors, rethrow with proper message
      throw Exception(_extractErrorMessage(e));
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
      }
      
      return [];
    } catch (e) {
      if (_is404Error(e)) {
        return [];
      }
      throw Exception(_extractErrorMessage(e));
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
      }
      
      return [];
    } catch (e) {
      if (_is404Error(e)) {
        return [];
      }
      throw Exception(_extractErrorMessage(e));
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
      }
      
      return [];
    } catch (e) {
      if (_is404Error(e)) {
        return [];
      }
      throw Exception(_extractErrorMessage(e));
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
      if (_is404Error(e)) {
        return [];
      }
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<bool> approveRequest({
    required int requestId,
    required int hallId,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.patch(
        'api/Requests/ApproveRequest?hallId=$hallId&requestId=$requestId',
        data: {},
        headers: headers,
      );
      
      // Check if response contains error
      if (response != null && response is Map) {
        if (response['error'] != null || response['statusCode'] == 400) {
          throw Exception(_extractErrorMessage({'response': response}));
        }
      }
      
      return true;
    } catch (e) {
      // Extract and throw the actual error message
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<bool> rejectRequest(
    int requestId, {
    required String rejectionReason,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      final response = await _apiService.patch(
        'api/Requests/RejectRequest?requestId=$requestId',
        data: {
          'reason': rejectionReason,
        },
        headers: headers,
      );
      
      // Check if response contains error
      if (response != null && response is Map) {
        if (response['error'] != null || response['statusCode'] == 400) {
          throw Exception(_extractErrorMessage({'response': response}));
        }
      }
      
      return true;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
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
      throw Exception(_extractErrorMessage(e));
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
      throw Exception(_extractErrorMessage(e));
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
      if (_is404Error(e)) {
        return [];
      }
      throw Exception(_extractErrorMessage(e));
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
      if (_is404Error(e)) {
        return [];
      }
      throw Exception(_extractErrorMessage(e));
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
      if (_is404Error(e)) {
        return [];
      }
      throw Exception(_extractErrorMessage(e));
    }
  }
}