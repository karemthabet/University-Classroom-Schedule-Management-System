// lib/features/requests/data/services/requests_service.dart
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/features/requests/data/models/requeste_model.dart';
import 'package:whatsapp/features/requests/data/models/available_hall_model.dart';

class RequestsService {
  final ApiService _apiService;

  RequestsService(this._apiService);

  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await SecureStorageService.getAccessToken();
    return {
      'Authorization': 'Bearer $token',
    };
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

  Future<bool> rejectRequest(int requestId) async {
    try {
      final headers = await _getAuthHeaders();
      await _apiService.patch(
        'api/Requests/RejectRequest?requestId=$requestId',
        data: {},
        headers: headers,
      );
      return true;
    } catch (e) {
      throw Exception('Error rejecting request: $e');
    }
  }
}