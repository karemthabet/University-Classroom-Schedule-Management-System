import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/level_schedules/data/models/level_reservation_model.dart';
import 'package:whatsapp/features/level_schedules/data/repos/level_schedules_repo.dart';

enum LevelSchedulesStatus { initial, loading, success, failure }

class LevelSchedulesState {
  final LevelSchedulesStatus status;
  final List<LevelReservationModel> reservations;
  final String? errorMessage;
  final String? facultyImageUrl;

  LevelSchedulesState({
    this.status = LevelSchedulesStatus.initial,
    this.reservations = const [],
    this.errorMessage,
    this.facultyImageUrl,
  });

  LevelSchedulesState copyWith({
    LevelSchedulesStatus? status,
    List<LevelReservationModel>? reservations,
    String? errorMessage,
    String? facultyImageUrl,
  }) {
    return LevelSchedulesState(
      status: status ?? this.status,
      reservations: reservations ?? this.reservations,
      errorMessage: errorMessage ?? this.errorMessage,
      facultyImageUrl: facultyImageUrl ?? this.facultyImageUrl,
    );
  }
}

class LevelSchedulesCubit extends Cubit<LevelSchedulesState> {
  final LevelSchedulesRepo levelSchedulesRepo;

  LevelSchedulesCubit(this.levelSchedulesRepo) : super(LevelSchedulesState());

  Future<void> fetchFacultySchedules(int facultyId) async {
    emit(state.copyWith(status: LevelSchedulesStatus.loading));
    final result = await levelSchedulesRepo.getReservationsByFacultyId(facultyId);
    result.fold(
      (failure) => emit(state.copyWith(status: LevelSchedulesStatus.failure, errorMessage: failure.errMessage)),
      (reservations) {
        String? logoUrl;
        for (final r in reservations) {
          if (r.imageUrl != null && r.imageUrl!.isNotEmpty) {
            logoUrl = r.imageUrl;
            break;
          }
        }
        emit(state.copyWith(
          status: LevelSchedulesStatus.success,
          reservations: reservations,
          facultyImageUrl: logoUrl,
        ));
      },
    );
  }

  Future<void> fetchLevelSchedules(int levelId) async {
    emit(state.copyWith(status: LevelSchedulesStatus.loading));
    final result = await levelSchedulesRepo.getReservationsByLevelId(levelId);
    result.fold(
      (failure) => emit(state.copyWith(status: LevelSchedulesStatus.failure, errorMessage: failure.errMessage)),
      (reservations) => emit(state.copyWith(status: LevelSchedulesStatus.success, reservations: reservations)),
    );
  }

  Future<void> fetchMidtermSchedules() async {
    emit(state.copyWith(status: LevelSchedulesStatus.loading));
    final result = await levelSchedulesRepo.getMidtermSchedules();
    result.fold(
      (failure) => emit(state.copyWith(status: LevelSchedulesStatus.failure, errorMessage: failure.errMessage)),
      (reservations) => emit(state.copyWith(status: LevelSchedulesStatus.success, reservations: reservations)),
    );
  }

  Future<void> fetchFinalSchedules() async {
    emit(state.copyWith(status: LevelSchedulesStatus.loading));
    final result = await levelSchedulesRepo.getFinalSchedules();
    result.fold(
      (failure) => emit(state.copyWith(status: LevelSchedulesStatus.failure, errorMessage: failure.errMessage)),
      (reservations) => emit(state.copyWith(status: LevelSchedulesStatus.success, reservations: reservations)),
    );
  }

  Future<void> fetchMidtermSchedulesForFaculty(int facultyId) async {
    emit(state.copyWith(status: LevelSchedulesStatus.loading));
    final result = await levelSchedulesRepo.getMidtermSchedulesByFacultyId(facultyId);
    result.fold(
      (failure) => emit(state.copyWith(status: LevelSchedulesStatus.failure, errorMessage: failure.errMessage)),
      (reservations) => emit(state.copyWith(status: LevelSchedulesStatus.success, reservations: reservations)),
    );
  }

  Future<void> fetchFinalSchedulesForFaculty(int facultyId) async {
    emit(state.copyWith(status: LevelSchedulesStatus.loading));
    final result = await levelSchedulesRepo.getFinalSchedulesByFacultyId(facultyId);
    result.fold(
      (failure) => emit(state.copyWith(status: LevelSchedulesStatus.failure, errorMessage: failure.errMessage)),
      (reservations) => emit(state.copyWith(status: LevelSchedulesStatus.success, reservations: reservations)),
    );
  }

  Future<void> deleteAllReservationsForLevel(int levelId, int facultyId) async {
    emit(state.copyWith(status: LevelSchedulesStatus.loading));
    final result = await levelSchedulesRepo.deleteAllReservationsForLevel(levelId);
    result.fold(
      (failure) => emit(state.copyWith(status: LevelSchedulesStatus.failure, errorMessage: failure.errMessage)),
      (success) => fetchFacultySchedules(facultyId),
    );
  }

  Future<void> deleteAllFacultyReservations(int facultyId) async {
    emit(state.copyWith(status: LevelSchedulesStatus.loading));
    final result = await levelSchedulesRepo.deleteAllFacultyReservations();
    result.fold(
      (failure) => emit(state.copyWith(status: LevelSchedulesStatus.failure, errorMessage: failure.errMessage)),
      (success) => fetchFacultySchedules(facultyId),
    );
  }

  Future<void> deleteExamSchedulesByType(int examType, {int? facultyId}) async {
    emit(state.copyWith(status: LevelSchedulesStatus.loading));
    final result = await levelSchedulesRepo.deleteExamSchedulesByType(examType);
    result.fold(
      (failure) => emit(state.copyWith(status: LevelSchedulesStatus.failure, errorMessage: failure.errMessage)),
      (success) {
        if (examType == 0) {
          if (facultyId != null) {
            fetchMidtermSchedulesForFaculty(facultyId);
          } else {
            fetchMidtermSchedules();
          }
        } else {
          if (facultyId != null) {
            fetchFinalSchedulesForFaculty(facultyId);
          } else {
            fetchFinalSchedules();
          }
        }
      },
    );
  }
}
