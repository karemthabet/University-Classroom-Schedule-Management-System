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

  Future<void> updateUser({
    required String userId,
    required UpdateUserRequestModel updateUser,
  }) async {
    emit(UsersListLoading());

    try {
      final result = await createAccountRepo.updateUser(
        userId: userId,
        updateUser: updateUser,
      );

      result.fold(
        (failure) {
          emit(UsersListError(failure.errMessage));
        },
        (_) {
          // Reload users after successful update
          getUsers();
        },
      );
    } catch (e) {
      emit(UsersListError('Failed to update user: ${e.toString()}'));
    }
  }

  Future<void> deleteUser(String userId) async {
    // Keep current state and show loading in UI
    final currentState = state;

    try {
      final result = await createAccountRepo.deleteUser(userId: userId);

      result.fold(
        (failure) {
          emit(UsersListError(failure.errMessage));
          // Restore previous state after showing error
          Future.delayed(const Duration(seconds: 2), () {
            if (currentState is UsersListLoaded) {
              emit(currentState);
            }
          });
        },
        (_) {
          // Reload users after successful delete
          getUsers();
        },
      );
    } catch (e) {
      emit(UsersListError('Failed to delete user: ${e.toString()}'));
      // Restore previous state after showing error
      Future.delayed(const Duration(seconds: 2), () {
        if (currentState is UsersListLoaded) {
          emit(currentState);
        }
      });
    }
  }

  Future<void> lockAccount(String userId) async {
    // Keep current state and show loading in UI
    final currentState = state;

    try {
      final result = await createAccountRepo.lockAccount(userId: userId);

      result.fold(
        (failure) {
          emit(UsersListError(failure.errMessage));
          // Restore previous state after showing error
          Future.delayed(const Duration(seconds: 2), () {
            if (currentState is UsersListLoaded) {
              emit(currentState);
            }
          });
        },
        (_) {
          // Reload users after successful lock
          getUsers();
        },
      );
    } catch (e) {
      emit(UsersListError('Failed to lock account: ${e.toString()}'));
      // Restore previous state after showing error
      Future.delayed(const Duration(seconds: 2), () {
        if (currentState is UsersListLoaded) {
          emit(currentState);
        }
      });
    }
  }

  Future<void> refreshUsers() async {
    await getUsers();
  }

  void reset() {
    emit(UsersListInitial());
  }
}