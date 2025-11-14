import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/faculty_admin/data/models/create_account_request_model.dart';
import 'package:whatsapp/features/faculty_admin/data/repositories/faculty_admins_repo.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/create_state.dart';

class CreateCubit extends Cubit<CreateStates> {
  final FacultyAdminsRepo createAccountRepo;

  CreateCubit(this.createAccountRepo) : super(CreateInitial());

  Future<void> createAccount({
    required CreateAccountRequestModel createAccount,
  }) async {
    emit(CreateLoading());

    final result = await createAccountRepo.createAccount(
      createAccount: createAccount,
    );

    result.fold(
      (failure) {
        emit(CreateFailure(failure: failure));
      },
      (_) {
        emit(CreateSuccess());
      },
    );
  }
}
