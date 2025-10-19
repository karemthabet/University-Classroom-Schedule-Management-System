import 'package:dio/dio.dart';

abstract class Failure {
  final String errMessage;
  final int? statusCode;

  Failure({required this.errMessage, this.statusCode});
}

class ServerFailure extends Failure {
  ServerFailure({required super.errMessage, super.statusCode});

 /// Convert DioException to ServerFailure with more descriptive messages
factory ServerFailure.fromDioExcepiton(DioException dioException) {
  final statusCode = dioException.response?.statusCode ?? 0;

  switch (dioException.type) {
    case DioExceptionType.connectionTimeout:
      return ServerFailure(
        errMessage: '⏳ Connection failed: The request timed out while trying to connect to the server. Please try again.',
        statusCode: statusCode,
      );
    case DioExceptionType.sendTimeout:
      return ServerFailure(
        errMessage: '📤 Send failed: The request timed out while sending data to the server.',
        statusCode: statusCode,
      );
    case DioExceptionType.receiveTimeout:
      return ServerFailure(
        errMessage: '📥 Receive failed: The server took too long to respond. Please try again.',
        statusCode: statusCode,
      );
    case DioExceptionType.badResponse:
      return ServerFailure.fromResponse(
        statusCode,
        dioException.response?.data,
      );
    case DioExceptionType.cancel:
      return ServerFailure(
        errMessage: '❌ Request was cancelled before completion. If this was unintended, please try again.',
        statusCode: statusCode,
      );
    case DioExceptionType.connectionError:
      return ServerFailure(
        errMessage: '🌐 Connection error: Please check your internet connection and try again.',
        statusCode: statusCode,
      );
    default:
      return ServerFailure(
        errMessage: '⚠️ Unexpected network error occurred. Please try again later.',
        statusCode: statusCode,
      );
  }
}

  /// convert error backend to ServerFailure
  factory ServerFailure.fromResponse(int statusCode, dynamic response) {
    String message = 'Unexpected error';

    try {
      if (response is Map<String, dynamic>) {
        message =
            response['message'] ??
            response['error'] ??
            _extractFromErrors(response['errors']) ??
            'Unknown server error';
      } else if (response is String) {
        message = 'Server returned non-JSON response: $response';
      }
    } catch (_) {
      message = 'Error parsing server response';
    }

    return ServerFailure(errMessage: message, statusCode: statusCode);
  }
  // extract error message from response
  static String? _extractFromErrors(dynamic errors) {
    if (errors is Map && errors.isNotEmpty) {
      final firstError = errors.values.first;
      if (firstError is List && firstError.isNotEmpty) {
        return firstError.first.toString();
      }
      if (firstError is String) return firstError;
    }
    return null;
  }
}
