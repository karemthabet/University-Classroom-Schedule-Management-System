import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/faculty_admin/data/models/update_user_request_model.dart';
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

  Future<bool> updateUser({
    required String userId,
    required UpdateUserRequestModel updateUser,
  }) async {
    try {
      final result = await createAccountRepo.updateUser(
        userId: userId,
        updateUser: updateUser,
      );

      return result.fold(
        (failure) {
          emit(UsersListError(failure.errMessage));
          return false;
        },
        (_) {
          // Immediately reload users after successful update
          refreshUsers();
          return true;
        },
      );
    } catch (e) {
      emit(UsersListError('Failed to update user: ${e.toString()}'));
      return false;
    }
  }

  Future<bool> deleteUser(String userId) async {
    try {
      final result = await createAccountRepo.deleteUser(userId: userId);

      return result.fold(
        (failure) {
          emit(UsersListError(failure.errMessage));
          return false;
        },
        (_) {
          // Immediately reload users after successful delete
          refreshUsers();
          return true;
        },
      );
    } catch (e) {
      emit(UsersListError('Failed to delete user: ${e.toString()}'));
      return false;
    }
  }

  Future<bool> lockAccount(String userId) async {
    try {
      final result = await createAccountRepo.lockAccount(userId: userId);

      return result.fold(
        (failure) {
          emit(UsersListError(failure.errMessage));
          return false;
        },
        (_) {
          // Immediately reload users after successful lock
          refreshUsers();
          return true;
        },
      );
    } catch (e) {
      emit(UsersListError('Failed to lock account: ${e.toString()}'));
      return false;
    }
  }

  Future<void> refreshUsers() async {
    await getUsers();
  }

  void reset() {
    emit(UsersListInitial());
  }
}