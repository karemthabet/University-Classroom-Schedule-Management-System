import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/errors/custom_exception.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/helper/base_repo.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import '../models/create_account_request_model.dart';
import '../models/user_model.dart';
import 'create_account_repo.dart';

class CreateAccountRepoImpl extends BaseRepo implements CreateAccountRepo {
  final ApiService apiService;

  CreateAccountRepoImpl({required this.apiService});

  @override
  Future<Either<ServerFailure, void>> createAccount({
    required CreateAccountRequestModel createAccount,
  }) {
    return safeCall(() async {
      final token = await SecureStorageService.getAccessToken();
      
      if (token == null) {
        throw CustomException(
          message: 'Authentication token not found',
          statusCode: 401,
        );
      }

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
      final token = await SecureStorageService.getAccessToken();
      
      if (token == null) {
        throw CustomException(
          message: 'Authentication token not found',
          statusCode: 401,
        );
      }

      final result = await apiService.get(
        'https://hallsmanagmentsystem.runasp.net/api/User/GetAllUsers',
        headers: {'Authorization': 'Bearer $token'},
      );

      return _parseUsersResponse(result);
    });
  }

  void _validateResponse(dynamic result) {
    if (result is Map<String, dynamic>) {
      final hasError = result.containsKey('error') || 
                       result.containsKey('message');
      final isDataMissing = !result.containsKey('data') || 
                            result['data'] == null;

      if (hasError && isDataMissing) {
        final errorMessage = result['error'] ??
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
        // Handle case where response might be wrapped in a data field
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
          .map((userJson) => UserModel.fromJson(userJson as Map<String, dynamic>))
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