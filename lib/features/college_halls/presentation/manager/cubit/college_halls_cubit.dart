import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/college_halls/data/models/college_halls_model.dart';
import 'package:whatsapp/features/college_halls/data/repositories/college_halls_repo.dart';

part 'college_halls_state.dart';

class CollegeHallsCubit extends Cubit<CollegeHallsState> {
  CollegeHallsCubit(this.collegeHallsRepo) : super(CollegeHallsInitial());
  final CollegeHallsRepo collegeHallsRepo;

  Future<void> fetchCollegeHalls({
    required int facultyId,
    String? searchQuery,
    String? hallType,
    String? capacity,
    String? status,
  }) async {
    emit(CollegeHallsLoading());
    final result = await collegeHallsRepo.fetchCollegeHalls(
      facultyId: facultyId,
      searchQuery: searchQuery,
      hallType: hallType,
      capacity: capacity,
      status: status,
    );
    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (collegeHalls) => emit(CollegeHallsSuccess(collegeHalls)),
    );
  }

  void searchHalls({
    required int facultyId,
    String? query,
    String? type,
    String? capacity,
    String? status,
  }) {
    fetchCollegeHalls(
      facultyId: facultyId,
      searchQuery: query,
      hallType: type,
      capacity: capacity,
      status: status,
    );
  }
}
