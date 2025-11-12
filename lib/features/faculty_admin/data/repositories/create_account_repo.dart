import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/features/faculty_admin/data/models/create_account_request_model.dart';
import 'package:whatsapp/features/faculty_admin/data/models/user_model.dart';

abstract class CreateAccountRepo {
  Future<Either<ServerFailure, void>> createAccount({
    required  CreateAccountRequestModel createAccount,
  });

  Future<Either<ServerFailure, List<UserModel>>> getUsers();
}
