import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/college_halls/data/repositories/college_halls_repo.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_state.dart';

class HallsCubit extends Cubit<CollegeHallsState> {
  final CollegeHallsRepo _repo;

  HallsCubit(this._repo) : super(CollegeHallsInitial());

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

  Future<void> searchHalls({
    required String name,
    required int facultyId,
    bool isPrimary = true,
  }) async {
    emit(CollegeHallsLoading());

    final result = await _repo.searchHalls(
      name: name,
      facultyId: facultyId,
      isPrimary: isPrimary,
    );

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
    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (hall) {
        // ✅ بعد الإنشاء، نرجع نجيب البيانات المحدثة
        getHallsByPrimaryFacultyIdAsync(facultyId: primaryFacultyId);
      },
    );
  }

  Future<bool> updateHall({
    required int id,
    required String number,
    required int capacityOfStudy,
    required int hallTypeId,
    required int primaryFacultyId,
  }) async {
    final result = await _repo.updateHall(
      id: id,
      number: number,
      capacityOfStudy: capacityOfStudy,
      hallTypeId: hallTypeId,
      primaryFacultyId: primaryFacultyId,
    );
    
    return result.fold(
      (failure) {
        emit(CollegeHallsFailure(failure.errMessage));
        return false;
      },
      (hall) {
        getHallsByPrimaryFacultyIdAsync(facultyId: primaryFacultyId);
        return true;
      },
    );
  }

  Future<bool> deleteHall({
    required int id,
    required int facultyId,
  }) async {
    final result = await _repo.deleteHall(id: id);
    
    return result.fold(
      (failure) {
        emit(CollegeHallsFailure(failure.errMessage));
        return false;
      },
      (_) {
        // ✅ بعد الحذف، نرجع نجيب البيانات المحدثة
        getHallsByPrimaryFacultyIdAsync(facultyId: facultyId);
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