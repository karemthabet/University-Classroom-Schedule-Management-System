import 'package:whatsapp/features/faculty_admin/data/models/user_model.dart';

abstract class FacultyAdminsState {}

class UsersListInitial extends FacultyAdminsState {}

class UsersListLoading extends FacultyAdminsState {}

class UsersListLoaded extends FacultyAdminsState {
  final List<UserModel> users;

  UsersListLoaded(this.users);

  bool get isEmpty => users.isEmpty;
}

class UsersListError extends FacultyAdminsState {
  final String message;

  UsersListError(this.message);
}

// New states for operations
class UsersListProcessing extends FacultyAdminsState {}

class UsersListOperationSuccess extends FacultyAdminsState {
  final String message;

  UsersListOperationSuccess(this.message);
}

class UsersListOperationFailure extends FacultyAdminsState {
  final String message;

  UsersListOperationFailure(this.message);
}
