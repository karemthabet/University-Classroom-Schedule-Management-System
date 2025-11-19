// college_halls_state.dart
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';

abstract class CollegeHallsState {}

class CollegeHallsInitial extends CollegeHallsState {}

class CollegeHallsLoading extends CollegeHallsState {}

class CollegeHallsSuccess extends CollegeHallsState {
  final List<CollegeHall> halls;
   CollegeHallsSuccess(this.halls);
}

class CollegeHallsFailure extends CollegeHallsState {
  final String errorMessage;
   CollegeHallsFailure(this.errorMessage);
}