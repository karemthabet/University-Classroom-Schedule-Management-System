import 'package:whatsapp/core/errors/server_failure.dart';

abstract class CreateStates {}

class CreateInitial extends CreateStates {}

class CreateLoading extends CreateStates {}

class CreateSuccess extends CreateStates {
  
}

class CreateFailure extends CreateStates {
  final ServerFailure failure;
  CreateFailure({required this.failure});
}
