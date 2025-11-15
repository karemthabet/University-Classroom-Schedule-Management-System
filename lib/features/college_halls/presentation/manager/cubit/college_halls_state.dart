part of 'college_halls_cubit.dart';

@immutable
abstract class CollegeHallsState {
  const CollegeHallsState();
}

class CollegeHallsInitial extends CollegeHallsState {}

class CollegeHallsLoading extends CollegeHallsState {}

class CollegeHallsSuccess extends CollegeHallsState {
  final CollegeHallsModel collegeHalls;
  const CollegeHallsSuccess(this.collegeHalls);
}

class CollegeHallsFailure extends CollegeHallsState {
  final String errorMessage;
  const CollegeHallsFailure(this.errorMessage);
}
