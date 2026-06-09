// lib/features/requests/data/services/request_service.dart
import 'package:dio/dio.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/errors/custom_exception.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_request_model.dart';
import 'package:whatsapp/features/requests/data/models/requeste_model.dart';
import 'package:whatsapp/features/requests/data/models/available_hall_model.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/request_hall/data/models/day_model.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'package:whatsapp/features/requests/data/models/exam_request_model.dart';
import 'package:whatsapp/features/requests/data/models/exam_request_status_model.dart';

class RequestsService {
  final ApiService _apiService;

  RequestsService(this._apiService);

  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await SecureStorageService.getAccessToken();
    return {'Authorization': 'Bearer $token'};
  }

  /// ✅ Validate response for errors (same as your working version)
  void _validateResponse(dynamic result) {
    if (result is Map<String, dynamic>) {
      final hasError = result.containsKey('error');
      final isDataMissing =
          !result.containsKey('data') || result['data'] == null;

      if (hasError && isDataMissing) {
        final errorMessage = result['error'] ?? 'Unknown server error';
        throw CustomException(
          message: errorMessage,
          statusCode:
              result['status'] as int? ?? result['statusCode'] as int? ?? 400,
        );
      }

      // ✅ Also check if 'data' field itself contains an error string
      _validateStringResponse(result['data']);
    }

    // ✅ Handle plain string responses that indicate errors
    _validateStringResponse(result);
  }

  /// ✅ Check if a plain string response indicates a backend error
  void _validateStringResponse(dynamic value) {
    if (value is String) {
      final lower = value.toLowerCase();
      if (lower.contains('invalid') ||
          lower.contains('error') ||
          lower.contains('failed') ||
          lower.contains('not found') ||
          lower.contains('unauthorized')) {
        throw CustomException(
          message: value,
          statusCode: 400,
        );
      }
    }
  }

  /// Extract error message from any exception
  String _extractErrorMessage(dynamic error) {
    if (error is CustomException) {
      return error.message;
    }

    if (error is Exception) {
      String errorMsg = error.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring('Exception: '.length);
      }
      return errorMsg;
    }

    return error.toString();
  }

  /// Check if error is 404
  bool _is404Error(dynamic error) {
    if (error is CustomException) {
      return error.statusCode == 404;
    }

    final errorString = error.toString().toLowerCase();
    return errorString.contains('404') || errorString.contains('not found');
  }

  // ==========================================
  // CREATE REQUEST
  // ==========================================
  Future<bool> createHallRequest(HallRequestModel request) async {
    final token = await SecureStorageService.getAccessToken();

    try {
      final result = await _apiService.post(
        'api/Requests/CreateRequest',
        data: request.toJson(),
        headers: {'Authorization': 'Bearer $token'},
      );

      _validateResponse(result); // ✅ Validate response
      return true;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // CREATE EXAM REQUEST
  // ==========================================
  Future<bool> createExamRequest(ExamRequestModel request) async {
    final token = await SecureStorageService.getAccessToken();

    try {
      final result = await _apiService.post(
        'api/ExamRequests/CreateRequestForExam',
        data: request.toJson(),
        headers: {'Authorization': 'Bearer $token'},
      );

      _validateResponse(result);
      return true;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // UNIVERSITY ADMIN - GET ALL EXAM REQUESTS
  // ==========================================
  Future<List<ExamRequestStatusModel>> getAllExamRequests() async {
    final token = await SecureStorageService.getAccessToken();
    try {
      final result = await _apiService.get(
        'api/ExamRequests/GetAllRequest',
        headers: {'Authorization': 'Bearer $token'},
      );
      if (result is List) {
        return result
            .map((json) => ExamRequestStatusModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<List<ExamRequestStatusModel>> getPendingExamRequests() async {
    final token = await SecureStorageService.getAccessToken();
    try {
      final result = await _apiService.get(
        'api/ExamRequests/GetAllPendingRequests',
        headers: {'Authorization': 'Bearer $token'},
      );
      if (result is List) {
        return result
            .map((json) => ExamRequestStatusModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<List<ExamRequestStatusModel>> getApprovedExamRequests() async {
    final token = await SecureStorageService.getAccessToken();
    try {
      final result = await _apiService.get(
        'api/ExamRequests/GetAllApprovedRequests',
        headers: {'Authorization': 'Bearer $token'},
      );
      if (result is List) {
        return result
            .map((json) => ExamRequestStatusModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<List<ExamRequestStatusModel>> getRejectedExamRequests() async {
    final token = await SecureStorageService.getAccessToken();
    try {
      final result = await _apiService.get(
        'api/ExamRequests/GetAllRejectedRequests',
        headers: {'Authorization': 'Bearer $token'},
      );
      if (result is List) {
        return result
            .map((json) => ExamRequestStatusModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // UNIVERSITY ADMIN - EXAM REQUEST ACTIONS
  // ==========================================
  Future<bool> createExamSchedule({
    required int courseId,
    required int levelId,
    required int examType,
    required String examDate,
    required String dayName,
    required String startTime,
    required String endTime,
    required int registeredStudentsCount,
    required List<int> hallIds,
  }) async {
    final token = await SecureStorageService.getAccessToken();
    try {
      await _apiService.post(
        'api/ExamSchedules/CreateExamSchedule',
        data: {
          'courseId': courseId,
          'levelId': levelId,
          'examType': examType,
          'examDate': examDate,
          'dayName': dayName,
          'startTime': startTime,
          'endTime': endTime,
          'registeredStudentsCount': registeredStudentsCount,
          'hallIds': hallIds,
        },
        headers: {'Authorization': 'Bearer $token'},
      );
      return true;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<bool> approveExamRequest({
    required int requestId,
    required List<int> hallIds,
  }) async {
    final token = await SecureStorageService.getAccessToken();
    try {
      await _apiService.post(
        'api/ExamRequests/ApproveRequest?requestId=$requestId',
        data: {'hallIds': hallIds},
        headers: {'Authorization': 'Bearer $token'},
      );
      return true;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<bool> rejectExamRequest({
    required int requestId,
    required String reason,
  }) async {
    final token = await SecureStorageService.getAccessToken();
    try {
      await _apiService.post(
        'api/ExamRequests/RejectRequest?requestId=$requestId&reason=${Uri.encodeComponent(reason)}',
        headers: {'Authorization': 'Bearer $token'},
        data: {},
      );
      return true;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<List<Map<String, dynamic>>> getAvailableHallsForExamRequest(
    int requestId,
  ) async {
    final token = await SecureStorageService.getAccessToken();
    try {
      final result = await _apiService.get(
        'api/ExamRequests/GetAvailableHallForSpecificRequest?requestId=$requestId',
        headers: {'Authorization': 'Bearer $token'},
      );
      if (result is List) {
        return List<Map<String, dynamic>>.from(result);
      }
      return [];
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // GET EXAM REQUESTS BY STATUS (For Faculty Admin)
  // ==========================================

  Future<List<ExamRequestStatusModel>> getExamRequestsByStatus(
    int status,
  ) async {
    final token = await SecureStorageService.getAccessToken();

    try {
      final result = await _apiService.get(
        'api/ExamRequests/GetByStatus',
        queryParameters: {'status': status},
        headers: {'Authorization': 'Bearer $token'},
      );

      if (result is List) {
        return result
            .map((json) => ExamRequestStatusModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // FACULTY ADMIN - GET EXAM REQUESTS
  // ==========================================
  Future<List<ExamRequestStatusModel>>
  getPendingExamRequestsForFaculty() async {
    final token = await SecureStorageService.getAccessToken();
    try {
      final result = await _apiService.get(
        'api/ExamRequests/GetAllPendingRequestsForFaculty',
        headers: {'Authorization': 'Bearer $token'},
      );
      if (result is List) {
        return result
            .map((json) => ExamRequestStatusModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<List<ExamRequestStatusModel>>
  getApprovedExamRequestsForFaculty() async {
    final token = await SecureStorageService.getAccessToken();
    try {
      final result = await _apiService.get(
        'api/ExamRequests/GetAllApprovedRequestsForFaculty',
        headers: {'Authorization': 'Bearer $token'},
      );
      if (result is List) {
        return result
            .map((json) => ExamRequestStatusModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  Future<List<ExamRequestStatusModel>>
  getRejectedExamRequestsForFaculty() async {
    final token = await SecureStorageService.getAccessToken();
    try {
      final result = await _apiService.get(
        'api/ExamRequests/GetAllRejectedRequestsForFaculty',
        headers: {'Authorization': 'Bearer $token'},
      );
      if (result is List) {
        return result
            .map((json) => ExamRequestStatusModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // DELETE EXAM REQUEST
  // ==========================================
  Future<bool> deleteExamRequest(int requestId) async {
    final token = await SecureStorageService.getAccessToken();

    try {
      await _apiService.delete(
        'api/ExamRequests/DeleteRequest?id=$requestId',
        headers: {'Authorization': 'Bearer $token'},
      );

      return true;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // DELETE ALL EXAM REQUESTS
  // ==========================================
  Future<bool> deleteAllExamRequests() async {
    final token = await SecureStorageService.getAccessToken();

    try {
      final result = await _apiService.delete(
        'api/ExamRequests/DeleteAllRequests',
        headers: {'Authorization': 'Bearer $token'},
      );

      _validateResponse(result); // ✅ Validate response for string errors
      return true;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // UPDATE EXAM REQUEST
  // ==========================================
  Future<bool> updateExamRequest({
    required int requestId,
    required ExamRequestModel request,
  }) async {
    final token = await SecureStorageService.getAccessToken();

    try {
      await _apiService.put(
        'api/ExamRequests/UpdateRequest?id=$requestId',
        data: request.toJson(),
        headers: {'Authorization': 'Bearer $token'},
      );

      return true;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // GET ALL REQUESTS
  // ==========================================
  Future<List<RequestModel>> getAllRequests() async {
    try {
      final headers = await _getAuthHeaders();
      final result = await _apiService.get(
        'api/Requests/GetAllRequests',
        headers: headers,
      );

      _validateResponse(result); // ✅ Validate response

      if (result is List) {
        return result.map((json) => RequestModel.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      if (_is404Error(e)) {
        return [];
      }
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // GET PENDING REQUESTS
  // ==========================================
  Future<List<RequestModel>> getPendingRequests() async {
    try {
      final headers = await _getAuthHeaders();
      final result = await _apiService.get(
        'api/Requests/GetAllPendingRequests',
        headers: headers,
      );

      _validateResponse(result); // ✅ Validate response

      if (result is List) {
        return result.map((json) => RequestModel.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      if (_is404Error(e)) {
        return [];
      }
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // GET APPROVED REQUESTS
  // ==========================================
  Future<List<RequestModel>> getApprovedRequests() async {
    try {
      final headers = await _getAuthHeaders();
      final result = await _apiService.get(
        'api/Requests/GetAllApprovedRequests',
        headers: headers,
      );

      _validateResponse(result); // ✅ Validate response

      if (result is List) {
        return result.map((json) => RequestModel.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      if (_is404Error(e)) {
        return [];
      }
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // GET REJECTED REQUESTS
  // ==========================================
  Future<List<RequestModel>> getRejectedRequests() async {
    try {
      final headers = await _getAuthHeaders();
      final result = await _apiService.get(
        'api/Requests/GetAllRejectedRequests',
        headers: headers,
      );

      _validateResponse(result); // ✅ Validate response

      if (result is List) {
        return result.map((json) => RequestModel.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      if (_is404Error(e)) {
        return [];
      }
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // GET AVAILABLE HALLS
  // ==========================================
  Future<List<AvailableHallModel>> getAvailableHallsForRequest(
    int requestId,
  ) async {
    try {
      final headers = await _getAuthHeaders();
      final result = await _apiService.get(
        'api/Halls/GetAvailableHallsForRequest?requestId=$requestId',
        headers: headers,
      );

      _validateResponse(result); // ✅ Validate response

      if (result is List) {
        return result.map((json) => AvailableHallModel.fromJson(json)).toList();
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

  // ==========================================
  Future<bool> approveRequest({
    required int requestId,
    required int hallId,
  }) async {
    try {
      print(
        '🚀 Starting approveRequest - requestId: $requestId, hallId: $hallId',
      );

      // Get token
      final token = await SecureStorageService.getAccessToken();

      // Create Dio instance
      final dio = Dio();

      // Make the request
      final response = await dio.patch(
        '${ApiBase.baseURL}api/Requests/ApproveRequest?hallId=$hallId&requestId=$requestId',
        data: {},
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      print('📦 Response status: ${response.statusCode}');
      print('📦 Response data: ${response.data}');

      // ✅ Check if response contains error
      if (response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;

        // Check for error field
        if (data['error'] != null && data['error'].toString().isNotEmpty) {
          print('❌ Found error in response: ${data['error']}');
          throw CustomException(
            message: data['error'].toString(),
            statusCode:
                data['statusCode'] as int? ?? response.statusCode ?? 400,
          );
        }

        // Check for statusCode >= 400
        if (data['statusCode'] != null && data['statusCode'] >= 400) {
          print('❌ Status code indicates error: ${data['statusCode']}');
          throw CustomException(
            message:
                data['error']?.toString() ??
                data['message']?.toString() ??
                'Request failed',
            statusCode: data['statusCode'] as int,
          );
        }
      }

      print('✅ approveRequest completed successfully');
      return true;
    } on CustomException {
      print('❌ CustomException caught, rethrowing');
      rethrow; // ✅ Re-throw CustomException as is
    } on DioException catch (e) {
      print('❌ DioException caught: ${e.type}');
      print('❌ Response: ${e.response?.data}');

      // Extract error message from response
      String errorMessage = 'An error occurred';

      if (e.response?.data is Map<String, dynamic>) {
        final data = e.response!.data as Map<String, dynamic>;
        errorMessage =
            data['error']?.toString() ??
            data['message']?.toString() ??
            'Request failed';
      } else if (e.response?.data is String) {
        errorMessage = e.response!.data as String;
      } else if (e.message != null) {
        errorMessage = e.message!;
      }

      throw CustomException(
        message: errorMessage,
        statusCode: e.response?.statusCode ?? 400,
      );
    } catch (e) {
      print('❌ Unexpected error: $e');
      throw CustomException(
        message: 'An unexpected error occurred: ${e.toString()}',
        statusCode: 500,
      );
    }
  }

  // REJECT REQUEST ✅
  // ==========================================
  Future<bool> rejectRequest(
    int requestId, {
    required String rejectionReason,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      final result = await _apiService.patch(
        'api/Requests/RejectRequest?requestId=$requestId',
        data: {'reason': rejectionReason},
        headers: headers,
      );

      _validateResponse(result); // ✅ Validate response

      return true;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // UPDATE REQUEST
  // ==========================================
  Future<bool> updateRequest({
    required int requestId,
    required HallRequestModel request,
  }) async {
    try {
      final headers = await _getAuthHeaders();
      final result = await _apiService.put(
        'api/Requests/UpdateRequest?requestId=$requestId',
        data: request.toJson(),
        headers: headers,
      );

      _validateResponse(result); // ✅ Validate response

      return true;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // DELETE REQUEST
  // ==========================================
  Future<bool> deleteRequest(int requestId) async {
    try {
      final headers = await _getAuthHeaders();
      final result = await _apiService.delete(
        'api/Requests/DeleteRequest?requestId=$requestId',
        headers: headers,
      );

      _validateResponse(result); // ✅ Validate response

      return true;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // DELETE ALL STUDY REQUESTS
  // ==========================================
  Future<bool> deleteAllRequests() async {
    try {
      final headers = await _getAuthHeaders();
      final result = await _apiService.delete(
        'api/Requests/DeleteAllRequests',
        headers: headers,
      );

      _validateResponse(result); // ✅ Validate response (catches string errors like 'Invalid faculty ID')

      return true;
    } catch (e) {
      throw Exception(_extractErrorMessage(e));
    }
  }

  // ==========================================
  // GET ALL TYPES
  // ==========================================
  Future<List<HallTypeModel>> getAllTypes() async {
    try {
      final headers = await _getAuthHeaders();
      final result = await _apiService.get(
        'api/Types/GetAllTypes',
        headers: headers,
      );

      _validateResponse(result); // ✅ Validate response

      if (result is List) {
        return result.map((json) => HallTypeModel.fromJson(json)).toList();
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

  // ==========================================
  // GET ALL DAYS
  // ==========================================
  Future<List<DayModel>> getAllDays() async {
    try {
      final headers = await _getAuthHeaders();
      final result = await _apiService.get(
        'api/Days/GetAllDays',
        headers: headers,
      );

      _validateResponse(result); // ✅ Validate response

      if (result is List) {
        return result.map((json) => DayModel.fromJson(json)).toList();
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

  // ==========================================
  // GET ALL SLOTS
  // ==========================================
  Future<List<TimeSlotModel>> getAllSlots() async {
    try {
      final headers = await _getAuthHeaders();
      final result = await _apiService.get(
        'api/Slots/GetAllSlots',
        headers: headers,
      );

      _validateResponse(result); // ✅ Validate response

      if (result is List) {
        return result.map((json) => TimeSlotModel.fromJson(json)).toList();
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
