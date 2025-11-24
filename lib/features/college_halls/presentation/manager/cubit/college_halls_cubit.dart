import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/college_halls/data/repositories/college_halls_repo.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_state.dart';
import 'package:whatsapp/features/faculty_admin/data/models/update_hall.dart';

class CollegeHallsCubit extends Cubit<CollegeHallsState> {
  final CollegeHallsRepo _repo;

  CollegeHallsCubit(this._repo) : super(CollegeHallsInitial());

  Future<void> getHallsByPrimaryFacultyIdAsync({required int facultyId}) async {
    emit(CollegeHallsLoading());
    final result = await _repo.getHallsByPrimaryFacultyIdAsync(
      facultyId: facultyId,
    );
    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (halls) => emit(CollegeHallsSuccess(halls)),
    );
  }

  Future<void> getAssignHallsForFacultyIdAsync({required int facultyId}) async {
    emit(CollegeHallsLoading());
    final result = await _repo.getAssignHallsForFacultyIdAsync(
      facultyId: facultyId,
    );
    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (halls) => emit(CollegeHallsSuccess(halls)),
    );
  }

  Future<void> getCollegeHallsWithFilters({
    required Map<String, dynamic> queryParams,
  }) async {
    emit(CollegeHallsLoading());

    final result = await _repo.getHallsByCollegeWithFilters(
      queryParams: queryParams,
    );

    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (halls) => emit(CollegeHallsSuccess(halls)),
    );
  }

  String? _lastSearchQuery;

  Future<void> searchHalls({
    required String name,
    bool? isPrimary,
    int? facultyId,
  }) async {
    _lastSearchQuery = name;
    emit(CollegeHallsLoading());

    final result = await _repo.searchHalls(
      name: name,
      isPrimary: isPrimary,
      facultyId: facultyId,
    );

    // ✅ Ignore result if a newer search has started
    if (_lastSearchQuery != name) return;

    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (halls) => emit(CollegeHallsSuccess(halls)),
    );
  }

  Future<void> createHall({
    required String number,
    required int capacityOfStudy,
    required int hallTypeId,
    required int primaryFacultyId,
  }) async {
    emit(CollegeHallsLoading());
    final result = await _repo.createHall(
      number: number,
      capacityOfStudy: capacityOfStudy,
      hallTypeId: hallTypeId,
      primaryFacultyId: primaryFacultyId,
    );
    result.fold((failure) => emit(CollegeHallsFailure(failure.errMessage)), (
      hall,
    ) {
      emit(CollegeHallsSuccess([hall]));
    });
  }

  Future<bool> updateHall({
    required int id,
    required UpdateHallModel updateHall,
  }) async {
    final result = await _repo.updateHall(id: id, updateHall: updateHall);

    return result.fold(
      (failure) {
        emit(CollegeHallsFailure(failure.errMessage));
        return false;
      },
      (hall) {
        emit(CollegeHallsSuccess([hall]));
        return true;
      },
    );
  }

  Future<bool> deleteHall({required int id, required int facultyId}) async {
    final result = await _repo.deleteHall(id: id);

    return result.fold(
      (failure) {
        emit(CollegeHallsFailure(failure.errMessage));
        return false;
      },
      (_) {
        emit(CollegeHallsSuccess([]));
        return true;
      },
    );
  }

  Future<void> getAllHalls() async {
    emit(CollegeHallsLoading());
    final result = await _repo.getAllHalls();
    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (halls) => emit(CollegeHallsSuccess(halls)),
    );
  }
}
