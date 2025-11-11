import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/features/login/data/models/login_request_model.dart';

abstract class LoginRepo {
  Future<Either<ServerFailure, void>> login({
    required  LoginRequestModel loginRequest,
  });
}
