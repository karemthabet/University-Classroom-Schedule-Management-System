import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/login/data/models/login_request_model.dart';
import 'package:whatsapp/features/login/data/repositories/login_repo.dart';
import 'package:whatsapp/features/login/presentation/cubit/login_state.dart';

class LoginCubit extends Cubit<LoginStates> {
  final LoginRepo loginRepo;

  LoginCubit(this.loginRepo) : super(LoginInitial());

  Future<void> login({required LoginRequestModel loginRequest}) async {
    // Emit loading state (to show spinner on UI)
    emit(LoginLoading());

    // Call the repository function
    final result = await loginRepo.login(loginRequest: loginRequest);

    // Handle the result (Either<Failure, void>)
    result.fold(
      (failure) {
        // If error → emit failure state with message
        emit(LoginFailure(failure: failure));
      },
      (_) {
        // If success → emit success state
        emit(LoginSuccess());
      },
    );
  }
}
