import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/login/data/models/login_request_model.dart';
import 'package:whatsapp/features/login/data/repositories/login_repo.dart';
import 'package:whatsapp/features/login/presentation/cubit/login_state.dart';

class LoginCubit extends Cubit<LoginStates> {
  final LoginRepo loginRepo;

  LoginCubit(this.loginRepo) : super(LoginInitial());

  Future<void> login({required LoginRequestModel loginRequest}) async {
    emit(LoginLoading());

    final result = await loginRepo.login(loginRequest: loginRequest);

    result.fold(
      (failure) {
        emit(LoginFailure(failure: failure));
      },
      (_) {
        emit(LoginSuccess());
      },
    );
  }
}
