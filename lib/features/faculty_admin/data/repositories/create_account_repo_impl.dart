import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/errors/custom_exception.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/helper/base_repo.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import '../models/create_account_request_model.dart';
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
      final result = await apiService.post(
        ApiEndpoints.createAccount,
        headers: {'Authorization': 'Bearer $token'},
        data: createAccount.toJson(),
      );

      if (result is Map<String, dynamic>) {
        final hasError =
            result.containsKey('error') || result.containsKey('message');
        final isDataMissing =
            !result.containsKey('data') || result['data'] == null;

        if (hasError && isDataMissing) {
          final errorMessage =
              result['error'] ??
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

      return;
    });
  }
}
