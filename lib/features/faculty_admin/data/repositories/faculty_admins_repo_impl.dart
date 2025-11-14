import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/errors/custom_exception.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/helper/base_repo.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import '../models/create_account_request_model.dart';
import '../models/update_user_request_model.dart';
import '../models/user_model.dart';
import 'faculty_admins_repo.dart';

class FacultyAdminsRepoImpl extends BaseRepo implements FacultyAdminsRepo {
  final ApiService apiService;

  FacultyAdminsRepoImpl({required this.apiService});

  static const String _baseUrl =
      'https://hallsmanagmentsystem.runasp.net/api/User';

  @override
  Future<Either<ServerFailure, void>> createAccount({
    required CreateAccountRequestModel createAccount,
  }) {
    return safeCall(() async {
      final token = await _getToken();

      final result = await apiService.post(
        ApiEndpoints.createAccount,
        headers: {'Authorization': 'Bearer $token'},
        data: createAccount.toJson(),
      );

      _validateResponse(result);
      return;
    });
  }

  @override
  Future<Either<ServerFailure, List<UserModel>>> getUsers() {
    return safeCall(() async {
      final token = await _getToken();

      final result = await apiService.get(
        '$_baseUrl/GetAllUsers',
        headers: {'Authorization': 'Bearer $token'},
      );

      return _parseUsersResponse(result);
    });
  }

  @override
  Future<Either<ServerFailure, void>> updateUser({
    required String userId,
    required UpdateUserRequestModel updateUser,
  }) {
    return safeCall(() async {
      final token = await _getToken();

      final result = await apiService.put(
        '$_baseUrl/UpdateUser?userId=$userId',
        headers: {'Authorization': 'Bearer $token'},
        data: updateUser.toJson(),
      );

      _validateResponse(result);
      return;
    });
  }

  @override
  Future<Either<ServerFailure, void>> deleteUser({required String userId}) {
    return safeCall(() async {
      final token = await _getToken();

      final result = await apiService.delete(
        '$_baseUrl/DeleteUser?UserId=$userId',
        headers: {'Authorization': 'Bearer $token'},
      );

      _validateResponse(result);
      return;
    });
  }

  @override
  Future<Either<ServerFailure, void>> lockAccount({required String userId}) {
    return safeCall(() async {
      final token = await _getToken();

      final result = await apiService.patch(
        data: {},
        '$_baseUrl/LockedAccount?UserId=$userId',
        headers: {'Authorization': 'Bearer $token'},
      );

      _validateResponse(result);
      return;
    });
  }

  // Helper Methods
  Future<String> _getToken() async {
    final token = await SecureStorageService.getAccessToken();

    if (token == null) {
      throw CustomException(
        message: 'Authentication token not found',
        statusCode: 401,
      );
    }

    return token;
  }

  void _validateResponse(dynamic result) {
    if (result is Map<String, dynamic>) {
      final hasError =
          result.containsKey('error') || result.containsKey('message');
      final isDataMissing =
          !result.containsKey('data') || result['data'] == null;

      if (hasError && isDataMissing) {
        final errorMessage =
            result['error'] ??
            result['message'] ??
            (result['errors']?.toString() ?? 'Unknown server error');

        throw CustomException(
          message: errorMessage,
          statusCode: result['status'] as int? ?? 400,
        );
      }
    }
  }

  List<UserModel> _parseUsersResponse(dynamic result) {
    try {
      List<dynamic> jsonList;

      if (result is String) {
        jsonList = json.decode(result) as List;
      } else if (result is List) {
        jsonList = result;
      } else if (result is Map<String, dynamic>) {
        if (result.containsKey('data') && result['data'] is List) {
          jsonList = result['data'] as List;
        } else {
          throw CustomException(
            message: 'Unexpected response format from server',
            statusCode: 500,
          );
        }
      } else {
        throw CustomException(
          message: 'Unexpected response format from server',
          statusCode: 500,
        );
      }

      return jsonList
          .map(
            (userJson) => UserModel.fromJson(userJson as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      if (e is CustomException) rethrow;

      throw CustomException(
        message: 'Failed to parse users data: ${e.toString()}',
        statusCode: 500,
      );
    }
  }
}
