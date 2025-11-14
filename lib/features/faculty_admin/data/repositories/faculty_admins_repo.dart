import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import '../models/create_account_request_model.dart';
import '../models/update_user_request_model.dart';
import '../models/user_model.dart';

abstract class FacultyAdminsRepo {
  Future<Either<ServerFailure, void>> createAccount({
    required CreateAccountRequestModel createAccount,
  });

  Future<Either<ServerFailure, List<UserModel>>> getUsers();

  Future<Either<ServerFailure, void>> updateUser({
    required String userId,
    required UpdateUserRequestModel updateUser,
  });

  Future<Either<ServerFailure, void>> deleteUser({
    required String userId,
  });

  Future<Either<ServerFailure, void>> lockAccount({
    required String userId,
  });
}