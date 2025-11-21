import 'package:whatsapp/core/errors/server_failure.dart';

abstract class LoginStates {}

class LoginInitial extends LoginStates {}

class LoginLoading extends LoginStates {}

class LoginSuccess extends LoginStates {}

class LoginFailure extends LoginStates {
  final ServerFailure failure;
  LoginFailure({required this.failure});
}
