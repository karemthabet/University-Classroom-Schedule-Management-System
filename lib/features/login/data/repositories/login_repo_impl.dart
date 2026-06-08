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
import 'package:whatsapp/my_app.dart';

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

      if (result is Map<String, dynamic>) {
        final error = result['error'];
        final message = result['message'];
        final data = result['data'];

        if (error != null) {
          throw CustomException(
            message: error.toString(),
            statusCode: result['status'] ?? 400,
          );
        }

        if (message != null && data == null) {
          throw CustomException(
            message: message.toString(),
            statusCode: result['status'] ?? 400,
          );
        }
      }

      // Parsing للـ Response
      final loginResponse = loginResponseModelFromJson(json.encode(result));

      final token = loginResponse.token;
      if (token == null || token.isEmpty) {
        throw CustomException(message: 'Token not found', statusCode: 500);
      }

      await SecureStorageService.saveAccessToken(token);

      // Update global token for immediate use
      globalToken = token;

      await GetStoragePrefs.setRole(loginResponse.role ?? '');
      await GetStoragePrefs.write(
        AppConstants.userName,
        loginResponse.profile?.userName,
      );
      await GetStoragePrefs.write(
        AppConstants.facultyId,
        loginResponse.profile?.facultyId,
      );
      await GetStoragePrefs.write(
        AppConstants.facultyName,
        loginResponse.profile?.facultyName,
      );
      await GetStoragePrefs.write(
        AppConstants.facultyLogoUrl,
        loginResponse.profile?.imageUrl,
      );

      AppLogger.success(
        'Login Success: token="$token" role="${loginResponse.role}"',
      );
    });
  }
}
