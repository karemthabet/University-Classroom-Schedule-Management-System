import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/faculty_admin/data/models/create_account_request_model.dart';
import 'package:whatsapp/features/faculty_admin/data/repositories/create_account_repo.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/create_state.dart';

class CreateCubit extends Cubit<CreateStates> {
  final CreateAccountRepo createAccountRepo;

  CreateCubit(this.createAccountRepo) : super(CreateInitial());

  Future<void> createAccount({required CreateAccountRequestModel createAccount}) async {
    // Emit loading state (to show spinner on UI)
    emit(CreateLoading());

    // Call the repository function
    final result = await createAccountRepo.createAccount(createAccount: createAccount);

    // Handle the result (Either<Failure, void>)
    result.fold(
      (failure) {
        // If error → emit failure state with message
        emit(CreateFailure(failure: failure));
      },
      (_) {
        // If success → emit success state
        emit(CreateSuccess());
      },
    );
  }
}
