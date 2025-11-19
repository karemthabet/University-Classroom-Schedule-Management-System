import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/college_halls/data/repositories/college_halls_repo.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_state.dart';


class CollegeHallsCubit extends Cubit<CollegeHallsState> {
  final CollegeHallsRepo _repo;

  CollegeHallsCubit(this._repo) : super(CollegeHallsInitial());

 Future<void> fetchHallsByCollege({required int facultyId}) async {
    emit(CollegeHallsLoading());
    final result = await _repo.fetchHallsByCollege(facultyId: facultyId);
    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (halls) => emit(CollegeHallsSuccess(halls)),
    );
  }

  Future<void> fetchCollegeHallsWithFilters({
    required Map<String, dynamic> queryParams,
    required int facultyId,
  }) async {
    emit(CollegeHallsLoading());

    final result = await _repo.fetchHallsByCollegeWithFilters(
      facultyId: facultyId,
      queryParams: queryParams,
    );

    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (halls) => emit(CollegeHallsSuccess(halls)),
    );
  }
}
