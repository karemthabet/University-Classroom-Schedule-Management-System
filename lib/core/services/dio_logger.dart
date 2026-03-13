import 'package:dio/dio.dart';
import 'package:whatsapp/core/helper/app_logger.dart';

/// 🔍 DioLogger: مسؤول عن طباعة تفاصيل الطلبات (Request/Response/Error)
/// بشكل منسق وجميل داخل الـ console.
class DioLogger extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final method = options.method;
    final url = options.uri.toString();
    final headers = options.headers;
    final body = options.data;

    AppLogger.info('🌐 [REQUEST] $method → $url');
    if (headers.isNotEmpty) {
      AppLogger.debug('🧾 Headers: $headers');
    }
    if (body != null && body.toString().isNotEmpty) {
      AppLogger.debug('📤 Body: $body');
    }
    AppLogger.log('──────────────────────────────────────────────');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final statusCode = response.statusCode;
    final statusMessage = response.statusMessage;
    final data = response.data;

    AppLogger.success(
      '✅ [RESPONSE] ${response.requestOptions.method} → ${response.requestOptions.uri}',
    );
    AppLogger.info('📊 Status: $statusCode $statusMessage');

    // إذا السيرفر رجع HTML بدل JSON (مثلاً redirect أو error من السيرفر)
    if (data is String && data.contains('<!DOCTYPE html>')) {
      AppLogger.warning(
        '⚠️ Response contains HTML (possible redirect or server issue)',
      );
    } else {
      // طباعة معلومات مختصرة عن الـ response بدلاً من البيانات الكاملة
      if (data is List) {
        AppLogger.info('📦 Data: List with ${data.length} items');
      } else if (data is Map) {
        AppLogger.info(
          '📦 Data: Map with ${data.keys.length} keys: ${data.keys.join(', ')}',
        );
      } else {
        AppLogger.info('📦 Data type: ${data.runtimeType}');
      }
    }

    AppLogger.log('──────────────────────────────────────────────\n');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.error(
      '❌ [ERROR] ${err.requestOptions.method} → ${err.requestOptions.uri}',
    );
    AppLogger.error('🚨 Message: ${err.message}');
    if (err.response != null) {
      AppLogger.error('📊 Status: ${err.response?.statusCode}');

      // طباعة معلومات مختصرة عن الخطأ بدلاً من البيانات الكاملة
      final errorData = err.response?.data;
      if (errorData is Map && errorData.containsKey('message')) {
        AppLogger.error('📦 Error: ${errorData['message']}');
      } else if (errorData is Map && errorData.containsKey('error')) {
        AppLogger.error('📦 Error: ${errorData['error']}');
      } else {
        AppLogger.error('📦 Error Data Type: ${errorData.runtimeType}');
      }
    }
    AppLogger.log('──────────────────────────────────────────────\n');
    handler.next(err);
  }
}
