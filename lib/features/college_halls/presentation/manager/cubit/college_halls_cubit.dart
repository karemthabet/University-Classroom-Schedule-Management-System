import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/college_halls/data/models/college_halls_model.dart';
import 'package:whatsapp/features/college_halls/data/repositories/college_halls_repo.dart';

part 'college_halls_state.dart';

class CollegeHallsCubit extends Cubit<CollegeHallsState> {
  final CollegeHallsRepo _repo;

  CollegeHallsCubit(this._repo) : super(CollegeHallsInitial());

  // ✅ Method الأصلي (للتوافق مع الكود القديم)
  Future<void> fetchCollegeHalls({
    required int facultyId,
    String? searchQuery,
    String? hallType,
    String? capacity,
    String? status,
  }) async {
    emit(CollegeHallsLoading());

    final result = await _repo.fetchCollegeHalls(
      facultyId: facultyId,
      searchQuery: searchQuery,
      hallType: hallType,
      capacity: capacity,
      status: status,
    );

    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (halls) => emit(CollegeHallsSuccess(halls)),
    );
  }

  // ✅ Method جديد للفلترة المتقدمة
  Future<void> fetchCollegeHallsWithFilters({
    required Map<String, dynamic> queryParams,
  }) async {
    emit(CollegeHallsLoading());

    final result = await _repo.fetchCollegeHallsWithFilters(
      queryParams: queryParams,
    );

    result.fold(
      (failure) => emit(CollegeHallsFailure(failure.errMessage)),
      (halls) => emit(CollegeHallsSuccess(halls)),
    );
  }
}