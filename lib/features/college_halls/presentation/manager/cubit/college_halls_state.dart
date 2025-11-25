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

class CollegeHallsPaginationSuccess extends CollegeHallsState {
  final List<CollegeHall> halls;
  final int pageNumber;
  final int totalPages;
  final int totalCount;
  final bool hasNextPage;
  final bool isLoadingMore;

  CollegeHallsPaginationSuccess({
    required this.halls,
    required this.pageNumber,
    required this.totalPages,
    required this.totalCount,
    required this.hasNextPage,
    this.isLoadingMore = false,
  });
}
