import 'package:dio/dio.dart';
import 'package:whatsapp/core/errors/custom_exception.dart';
import 'package:whatsapp/core/helper/app_logger.dart';
import 'package:whatsapp/core/services/dio_logger.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import 'package:whatsapp/my_app.dart';
import '../errors/server_failure.dart';
import 'api_service.dart';

class DioConsumer implements ApiService {
  final Dio dio;

  int _retryCount = 0;
  final int _maxRetryCount = 3;

  DioConsumer({required this.dio}) {
    dio.options
      ..baseUrl = ApiBase.baseURL
      ..followRedirects = false
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 15)
      ..validateStatus = (status) => status != null && status < 500;

    dio.interceptors.add(DioLogger());

    // ✅ Retry Interceptor
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException e, ErrorInterceptorHandler handler) async {
          if (_shouldRetry(e) && _retryCount < _maxRetryCount) {
            _retryCount++;
            AppLogger.warning(
              '🔁 Retrying request ($_retryCount/$_maxRetryCount)...',
            );

            await Future.delayed(const Duration(seconds: 2));

            try {
              final response = await dio.fetch(e.requestOptions);
              _retryCount = 0;
              return handler.resolve(response);
            } catch (_) {
              return handler.next(e);
            }
          }
          return handler.next(e);
        },
      ),
    );
  }

  bool _shouldRetry(DioException e) {
    return e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout;
  }

  Future<Map<String, String>> _buildHeaders(
    Map<String, dynamic>? headers,
    bool withToken,
  ) async {
    final finalHeaders = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    // Add Authorization token if required and available
    if (withToken && globalToken != null && globalToken!.isNotEmpty) {
      finalHeaders['Authorization'] = 'Bearer $globalToken';
    }

    if (headers != null) {
      headers.forEach((key, value) {
        finalHeaders[key] = value.toString();
      });
    }

    return finalHeaders;
  }

  void _checkResponseForErrors(dynamic data, int? statusCode) {
    print('Checking response for errors. Status: $statusCode, Data: $data');

    if (data is Map<String, dynamic>) {
      // Check if response has 'error' field and status code is 4xx/5xx
      if ((data['error'] != null && data['error'].toString().isNotEmpty) ||
          (statusCode != null && statusCode >= 400)) {
        throw CustomException(
          message:
              data['error']?.toString() ??
              'Request failed with status $statusCode',
          statusCode: statusCode ?? data['statusCode'] ?? 400,
        );
      }

      // Check if 'statusCode' in response indicates error (400-499)
      if (data['statusCode'] != null &&
          data['statusCode'] >= 400 &&
          data['statusCode'] < 500) {
        throw CustomException(
          message:
              data['error']?.toString() ??
              data['message']?.toString() ??
              'Request failed with status ${data['statusCode']}',
          statusCode: data['statusCode'],
        );
      }
    }

    // If status code is in error range but no error in response body
    if (statusCode != null && statusCode >= 400) {
      throw CustomException(
        message: 'Request failed with status $statusCode',
        statusCode: statusCode,
      );
    }
  }

  /// ✅ GET
  @override
  Future get(
    String endPoint, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool withToken = true,
  }) async {
    try {
      final response = await dio.get(
        endPoint,
        queryParameters: queryParameters,
        options: Options(headers: await _buildHeaders(headers, withToken)),
      );
      _retryCount = 0;
      _checkResponseForErrors(response.data, response.statusCode);
      return response.data;
    } on CustomException {
      rethrow; // ✅ Re-throw CustomException as is
    } on DioException catch (e) {
      final failure = ServerFailure.fromDioException(e);
      throw CustomException(
        message: failure.errMessage,
        statusCode: failure.statusCode,
      );
    }
  }

  /// ✅ POST
  @override
  Future post(
    String endPoint, {
    required Map<String, dynamic> data,
    Map<String, dynamic>? headers,
    bool isFormData = false,
    bool withToken = true,
  }) async {
    try {
      final response = await dio.post(
        endPoint,
        data: isFormData ? FormData.fromMap(data) : data,
        options: Options(
          contentType: isFormData ? 'multipart/form-data' : 'application/json',
          headers: await _buildHeaders(headers, withToken),
          followRedirects: false,
        ),
      );
      _retryCount = 0;
      _checkResponseForErrors(response.data, response.statusCode);
      return response.data;
    } on CustomException {
      rethrow;
    } on DioException catch (e) {
      final failure = ServerFailure.fromDioException(e);
      throw CustomException(
        message: failure.errMessage,
        statusCode: failure.statusCode,
      );
    }
  }

  /// ✅ PUT
  @override
  Future put(
    String endPoint, {
    required Map<String, dynamic> data,
    Map<String, dynamic>? headers,
    bool isFormData = false,
    bool withToken = true,
  }) async {
    try {
      final response = await dio.put(
        endPoint,
        data: isFormData ? FormData.fromMap(data) : data,
        options: Options(headers: await _buildHeaders(headers, withToken)),
      );
      _retryCount = 0;
      _checkResponseForErrors(response.data, response.statusCode);
      return response.data;
    } on CustomException {
      rethrow;
    } on DioException catch (e) {
      final failure = ServerFailure.fromDioException(e);
      throw CustomException(
        message: failure.errMessage,
        statusCode: failure.statusCode,
      );
    }
  }

  /// ✅ PATCH - THE MOST IMPORTANT ONE FOR YOUR CASE
  @override
  @override
  Future patch(
    String endPoint, {
    required Map<String, dynamic> data,
    Map<String, dynamic>? headers,
    bool isFormData = false,
    bool withToken = true,
  }) async {
    try {
      print('🔄 PATCH Request to: $endPoint');
      print('📤 Request data: $data');

      final response = await dio.patch(
        endPoint,
        data: isFormData ? FormData.fromMap(data) : data,
        options: Options(
          headers: await _buildHeaders(headers, withToken),
          validateStatus: (status) => status! < 500, // تأكد من أن هذا موجود
        ),
      );

      print('✅ PATCH Response status: ${response.statusCode}');
      print('📥 Response data: ${response.data}');
      print('Response headers: ${response.headers}');

      _retryCount = 0;
      _checkResponseForErrors(response.data, response.statusCode);

      return response.data;
    } catch (e, stackTrace) {
      print('❌ Error in PATCH $endPoint: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// ✅ DELETE
  @override
  Future delete(
    String endPoint, {
    Object? data,
    Map<String, dynamic>? headers,
    bool isFormData = false,
    bool withToken = true,
  }) async {
    try {
      final response = await dio.delete(
        endPoint,
        data: isFormData && data is Map<String, dynamic>
            ? FormData.fromMap(data)
            : data,
        options: Options(headers: await _buildHeaders(headers, withToken)),
      );
      _retryCount = 0;
      _checkResponseForErrors(response.data, response.statusCode);
      return response.data;
    } on CustomException {
      rethrow;
    } on DioException catch (e) {
      final failure = ServerFailure.fromDioException(e);
      throw CustomException(
        message: failure.errMessage,
        statusCode: failure.statusCode,
      );
    }
  }
}
