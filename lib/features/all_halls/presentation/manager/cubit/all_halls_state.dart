import 'package:whatsapp/features/all_halls/data/models/all_halls_model.dart';

abstract class AllHallsState {}

class AllHallsInitial extends AllHallsState {}

class AllHallsLoading extends AllHallsState {}

class AllHallsSuccess extends AllHallsState {
  final AllHallsModel allHalls;

  AllHallsSuccess(this.allHalls);
}

class AllHallsFailure extends AllHallsState {
  final String errorMessage;

  AllHallsFailure(this.errorMessage);
}
