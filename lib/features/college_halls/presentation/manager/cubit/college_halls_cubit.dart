import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/college_halls/data/repositories/college_halls_repo.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_state.dart';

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

  Future<void> fetchCollegeHallsWithFilters({
    required Map<String, dynamic> queryParams,
  }) async {
    emit(CollegeHallsLoading());

    final result = await _repo.fetchHallsByCollegeWithFilters(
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
    bool isPrimary = true, // للتفريق بين Primary و Assigned
  }) async {
    emit(CollegeHallsLoading());

    // ✅ بناء queryParams للبحث مع الفلاتر
    final queryParams = {
      'FacultyId': facultyId,
      'Name': name, // ✅ إضافة Name parameter
    };

    final result = await _repo.fetchHallsByCollegeWithFilters(
      queryParams: queryParams,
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
      (hall) => emit(CollegeHallsSuccess([hall])),
    );
  }

  Future<void> updateHall({
    required int id,
    required String number,
    required int capacityOfStudy,
    required int hallTypeId,
    required int primaryFacultyId,
  }) async {
    emit(CollegeHallsLoading());
    final result = await _repo.updateHall(
      id: id,
      number: number,
      capacityOfStudy: capacityOfStudy,
      hallTypeId: hallTypeId,
      primaryFacultyId: primaryFacultyId,
    );
    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (hall) => emit(CollegeHallsSuccess([hall])),
    );
  }

  Future<void> deleteHall({required int id}) async {
    emit(CollegeHallsLoading());
    final result = await _repo.deleteHall(id: id);
    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (_) => emit(CollegeHallsSuccess([])), 
    );
  }
  Future<void> fetchHalls() async {
    emit(CollegeHallsLoading());
    final result = await _repo.fetchAllHalls();
    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (halls) => emit(CollegeHallsSuccess(halls)),
    );
  }
}
