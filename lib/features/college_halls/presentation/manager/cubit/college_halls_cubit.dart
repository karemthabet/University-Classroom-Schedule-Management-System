import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/college_halls/data/repositories/college_halls_repo.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_state.dart';
import 'package:whatsapp/features/faculty_admin/data/models/update_hall.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';

class CollegeHallsCubit extends Cubit<CollegeHallsState> {
  final CollegeHallsRepo _repo;

  CollegeHallsCubit(this._repo) : super(CollegeHallsInitial());

  Future<void> getHallsByPrimaryFacultyIdAsync({
    required int facultyId,
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    if (pageNumber == 1) {
      emit(CollegeHallsLoading());
      _allHalls.clear();
    } else {
      if (state is CollegeHallsPaginationSuccess) {
        final currentState = state as CollegeHallsPaginationSuccess;
        emit(
          CollegeHallsPaginationSuccess(
            halls: currentState.halls,
            pageNumber: currentState.pageNumber,
            totalPages: currentState.totalPages,
            totalCount: currentState.totalCount,
            hasNextPage: currentState.hasNextPage,
            isLoadingMore: true,
          ),
        );
      }
    }

    final result = await _repo.getHallsByPrimaryFacultyIdAsync(
      facultyId: facultyId,
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
    result.fold((failure) => emit(CollegeHallsFailure(failure.errMessage)), (
      response,
    ) {
      _currentPage = response.pageNumber;
      if (pageNumber == 1) {
        _allHalls = response.items;
      } else {
        _allHalls.addAll(response.items);
      }

      emit(
        CollegeHallsPaginationSuccess(
          halls: List.from(_allHalls),
          pageNumber: _currentPage,
          totalPages: response.totalPages,
          totalCount: response.totalCount,
          hasNextPage: response.hasNextPage,
          isLoadingMore: false,
        ),
      );
    });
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
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    if (pageNumber == 1) {
      emit(CollegeHallsLoading());
      _allHalls.clear();
    } else {
      // Emit current state with isLoadingMore = true
      if (state is CollegeHallsPaginationSuccess) {
        final currentState = state as CollegeHallsPaginationSuccess;
        emit(
          CollegeHallsPaginationSuccess(
            halls: currentState.halls,
            pageNumber: currentState.pageNumber,
            totalPages: currentState.totalPages,
            totalCount: currentState.totalCount,
            hasNextPage: currentState.hasNextPage,
            isLoadingMore: true,
          ),
        );
      }
    }

    final result = await _repo.getHallsByCollegeWithFilters(
      queryParams: queryParams,
      pageNumber: pageNumber,
      pageSize: pageSize,
    );

    result.fold((failure) => emit(CollegeHallsFailure(failure.errMessage)), (
      response,
    ) {
      _currentPage = response.pageNumber;
      if (pageNumber == 1) {
        _allHalls = response.items;
      } else {
        _allHalls.addAll(response.items);
      }

      emit(
        CollegeHallsPaginationSuccess(
          halls: List.from(_allHalls),
          pageNumber: _currentPage,
          totalPages: response.totalPages,
          totalCount: response.totalCount,
          hasNextPage: response.hasNextPage,
          isLoadingMore: false,
        ),
      );
    });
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

  Future<void> getAssignedHallsInExamMode() async {
    emit(CollegeHallsLoading());
    final result = await _repo.getAssignedHallsInExamMode();
    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (halls) => emit(CollegeHallsSuccess(halls)),
    );
  }

  List<CollegeHall> _allHalls = [];
  int _currentPage = 1;

  Future<void> getAllHalls({int pageNumber = 1, int pageSize = 10}) async {
    if (pageNumber == 1) {
      emit(CollegeHallsLoading());
      _allHalls.clear();
    } else {
      // Emit current state with isLoadingMore = true
      if (state is CollegeHallsPaginationSuccess) {
        final currentState = state as CollegeHallsPaginationSuccess;
        emit(
          CollegeHallsPaginationSuccess(
            halls: currentState.halls,
            pageNumber: currentState.pageNumber,
            totalPages: currentState.totalPages,
            totalCount: currentState.totalCount,
            hasNextPage: currentState.hasNextPage,
            isLoadingMore: true,
          ),
        );
      }
    }

    final result = await _repo.getAllHalls(
      pageNumber: pageNumber,
      pageSize: pageSize,
    );
    result.fold((failure) => emit(CollegeHallsFailure(failure.errMessage)), (
      response,
    ) {
      _currentPage = response.pageNumber;
      if (pageNumber == 1) {
        _allHalls = response.items;
      } else {
        _allHalls.addAll(response.items);
      }

      emit(
        CollegeHallsPaginationSuccess(
          halls: List.from(_allHalls),
          pageNumber: _currentPage,
          totalPages: response.totalPages,
          totalCount: response.totalCount,
          hasNextPage: response.hasNextPage,
          isLoadingMore: false,
        ),
      );
    });
  }
}
