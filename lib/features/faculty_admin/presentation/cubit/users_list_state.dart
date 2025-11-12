import 'package:whatsapp/features/faculty_admin/data/models/user_model.dart';

abstract class UsersListState  {

}

class UsersListInitial extends UsersListState {}

class UsersListLoading extends UsersListState {}

class UsersListLoaded extends UsersListState {
  final List<UserModel> users;

   UsersListLoaded(this.users);


  bool get isEmpty => users.isEmpty;
  bool get isNotEmpty => users.isNotEmpty;
}

class UsersListError extends UsersListState {
  final String message;

   UsersListError(this.message);

}