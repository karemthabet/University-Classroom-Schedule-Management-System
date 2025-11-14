import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/faculty_admin/data/models/update_user_request_model.dart';
import 'package:whatsapp/features/faculty_admin/data/repositories/faculty_admins_repo.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/faculty_admins_state.dart';

class FacultyAdminsCubit extends Cubit<FacultyAdminsState> {
  final FacultyAdminsRepo createAccountRepo;

  FacultyAdminsCubit({required this.createAccountRepo})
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
    emit(UsersListProcessing());

    try {
      final result = await createAccountRepo.updateUser(
        userId: userId,
        updateUser: updateUser,
      );

      result.fold(
        (failure) {
          emit(UsersListOperationFailure(failure.errMessage));
          // Reload users after showing error
          getUsers();
        },
        (_) {
          emit(UsersListOperationSuccess('User updated successfully'));
          // Immediately reload users after successful update
          getUsers();
        },
      );
    } catch (e) {
      emit(UsersListOperationFailure('Failed to update user: ${e.toString()}'));
      getUsers();
    }
  }

  Future<void> deleteUser(String userId) async {
    emit(UsersListProcessing());

    try {
      final result = await createAccountRepo.deleteUser(userId: userId);

      result.fold(
        (failure) {
          emit(UsersListOperationFailure(failure.errMessage));
          getUsers();
        },
        (_) {
          emit(UsersListOperationSuccess('User deleted successfully'));
          getUsers();
        },
      );
    } catch (e) {
      emit(UsersListOperationFailure('Failed to delete user: ${e.toString()}'));
      getUsers();
    }
  }

  Future<void> lockAccount(String userId, bool isCurrentlyActive) async {
    emit(UsersListProcessing());

    try {
      final result = await createAccountRepo.lockAccount(userId: userId);

      result.fold(
        (failure) {
          emit(UsersListOperationFailure(failure.errMessage));
          getUsers();
        },
        (_) {
          final message = isCurrentlyActive
              ? 'Account locked successfully'
              : 'Account unlocked successfully';
          emit(UsersListOperationSuccess(message));
          getUsers();
        },
      );
    } catch (e) {
      emit(
        UsersListOperationFailure('Failed to lock account: ${e.toString()}'),
      );
      getUsers();
    }
  }

  void reset() {
    emit(UsersListInitial());
  }
}
