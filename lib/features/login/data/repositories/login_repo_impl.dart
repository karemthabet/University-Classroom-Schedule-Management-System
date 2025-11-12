import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/errors/custom_exception.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/helper/app_logger.dart';
import 'package:whatsapp/core/helper/base_repo.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/login/data/models/login_request_model.dart';
import 'package:whatsapp/features/login/data/models/login_response_model.dart';
import 'package:whatsapp/features/login/data/repositories/login_repo.dart';

class LoginRepoImpl extends BaseRepo implements LoginRepo {
  final ApiService apiService;

  LoginRepoImpl({required this.apiService});

  @override
  Future<Either<ServerFailure, void>> login({
    required LoginRequestModel loginRequest,
  }) {
    return safeCall(() async {
      final result = await apiService.post(
        ApiEndpoints.login,
        withToken: false,
        data: loginRequest.toJson(),
      );

      // ✅ معالجة أي خطأ قادم من السيرفر قبل تحويل البيانات
      if (result is Map<String, dynamic>) {
        final hasError = result.containsKey('error') || result.containsKey('message');
        final isDataMissing = !result.containsKey('data') || result['data'] == null;

        if (hasError && isDataMissing) {
          final errorMessage = result['error'] ??
              result['message'] ??
              (result['errors'] != null
                  ? result['errors'].toString()
                  : 'Unknown server error');

          throw CustomException(
            message: errorMessage,
            statusCode: result['status'] ?? 400,
          );
        }
      }

      // ✅ تحويل الرد إلى Model صالح
      final responseData = loginResponseModelFromJson(json.encode(result));

      final token = responseData.token;
      final role = responseData.role;
      final userName = responseData.profile?.userName;
      final facultyName = responseData.profile?.facultyName;

      if (token == null || token.isEmpty) {
        throw CustomException(
          message: 'Token not found in response',
          statusCode: 500,
        );
      }

      // ✅ تخزين البيانات محليًا
      await SecureStorageService.saveAccessToken(token);
      await GetStoragePrefs.write(AppConstants.role, role);
      await GetStoragePrefs.write(AppConstants.userName, userName);
      await GetStoragePrefs.write(AppConstants.facultyName, facultyName);

      AppLogger.success(
        '✅ Login successful: token="$token" role="$role" userName="$userName" facultyName="$facultyName"',
      );
    });
  }
}
