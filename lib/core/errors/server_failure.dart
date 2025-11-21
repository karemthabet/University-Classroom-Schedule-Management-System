import 'dart:convert';
import 'package:dio/dio.dart';

abstract class Failure {
  final String errMessage;
  final int? statusCode;

  Failure({required this.errMessage, this.statusCode});
}

class ServerFailure extends Failure {
  ServerFailure({required super.errMessage, super.statusCode});

  /// تحويل DioException لرسالة مفهومة
  factory ServerFailure.fromDioException(DioException dio) {
    final code = dio.response?.statusCode ?? 0;

    switch (dio.type) {
      case DioExceptionType.connectionTimeout:
        return ServerFailure(
          errMessage: 'Connection timeout. Please try again.',
          statusCode: code,
        );

      case DioExceptionType.sendTimeout:
        return ServerFailure(
          errMessage: 'Send timeout. Please try again.',
          statusCode: code,
        );

      case DioExceptionType.receiveTimeout:
        return ServerFailure(
          errMessage: 'Server took too long to respond.',
          statusCode: code,
        );

      case DioExceptionType.badResponse:
        return ServerFailure.fromResponse(code, dio.response?.data);

      case DioExceptionType.cancel:
        return ServerFailure(
          errMessage: 'Request was cancelled.',
          statusCode: code,
        );

      case DioExceptionType.connectionError:
        return ServerFailure(
          errMessage: 'No internet connection.',
          statusCode: code,
        );

      default:
        return ServerFailure(
          errMessage: 'Unexpected network error.',
          statusCode: code,
        );
    }
  }

  factory ServerFailure.fromResponse(int statusCode, dynamic response) {
    String message = 'Unexpected server error';

    try {
      if (response is String) {
        try {
          final decoded = jsonDecode(response);
          if (decoded is Map<String, dynamic>) {
            message = _extractMessage(decoded);
          } else {
            message = response;
          }
        } catch (_) {
          message = response;
        }
      } else if (response is Map<String, dynamic>) {
        message = _extractMessage(response);
      }
    } catch (_) {
      message = 'Error parsing response';
    }

    return ServerFailure(errMessage: message, statusCode: statusCode);
  }

  static String _extractMessage(Map<String, dynamic> map) {
    // ✅ Check for 'error' field first (your API uses this)
    if (map['error'] != null && map['error'].toString().isNotEmpty) {
      return map['error'].toString();
    }
    
    // Check for 'message' field
    if (map['message'] != null && map['message'].toString().isNotEmpty) {
      return map['message'].toString();
    }
    
    // Check for 'errors' object
    final errorsMessage = _extractFromErrors(map['errors']);
    if (errorsMessage != null) {
      return errorsMessage;
    }
    
    return 'Unknown server error';
  }

  static String? _extractFromErrors(dynamic errors) {
    if (errors is Map && errors.values.isNotEmpty) {
      final first = errors.values.first;

      if (first is List && first.isNotEmpty) return first.first.toString();
      if (first is String) return first;
    }
    return null;
  }
}