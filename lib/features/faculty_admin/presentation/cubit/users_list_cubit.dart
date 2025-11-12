import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/faculty_admin/data/repositories/create_account_repo.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/users_list_state.dart';

class UsersListCubit extends Cubit<UsersListState> {
  final CreateAccountRepo createAccountRepo;

  UsersListCubit({required this.createAccountRepo}) 
      : super(UsersListInitial());

  Future<void> getUsers() async {
    emit(UsersListLoading());
    
    try {
      final result = await createAccountRepo.getUsers();
      
      result.fold(
        (failure) {
          emit(UsersListError(failure.errMessage));
        },
        (users) {
          emit(UsersListLoaded(users));
        },
      );
    } catch (e) {
      emit(UsersListError('Failed to load users: ${e.toString()}'));
    }
  }

  Future<void> refreshUsers() async {
    await getUsers();
  }

  void reset() {
    emit(UsersListInitial());
  }
}