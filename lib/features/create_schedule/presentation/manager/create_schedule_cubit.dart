import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/reservation_repo.dart';
import 'create_schedule_state.dart';

class CreateScheduleCubit extends Cubit<CreateScheduleState> {
  final ReservationRepo reservationRepo;

  CreateScheduleCubit(this.reservationRepo) : super(const CreateScheduleState());

  Future<void> fetchSlots() async {
    emit(state.copyWith(isLoadingSlots: true));
    final result = await reservationRepo.getSlots();
    result.fold(
      (failure) => emit(state.copyWith(isLoadingSlots: false, errorMessage: failure.errMessage)),
      (slots) => emit(state.copyWith(isLoadingSlots: false, slots: slots)),
    );
  }

  void updateInstructorId(int val) => emit(state.copyWith(instructorId: val));
  void updateCourseId(int val) => emit(state.copyWith(courseId: val));
  void updateHallId(int val) => emit(state.copyWith(hallId: val));
  void updateDayId(int val) => emit(state.copyWith(dayId: val));
  void updateStartSlotId(int val) => emit(state.copyWith(startTimeSlotId: val));
  void updateDuration(int val) => emit(state.copyWith(duration: val));
  
  void toggleGroup(int groupId) {
    final groups = List<int>.from(state.selectedGroupIds);
    if (groups.contains(groupId)) {
      groups.remove(groupId);
    } else {
      groups.add(groupId);
    }
    emit(state.copyWith(selectedGroupIds: groups));
  }

  void toggleDepartment(int deptId) {
    final depts = List<int>.from(state.selectedDepartmentIds);
    if (depts.contains(deptId)) {
      depts.remove(deptId);
    } else {
      depts.add(deptId);
    }
    emit(state.copyWith(selectedDepartmentIds: depts));
  }

  void updateType(int val) => emit(state.copyWith(reservationType: val));
  void updateLevel(int val) => emit(state.copyWith(levelId: val));
  void updateCustomStartTime(String val) => emit(state.copyWith(customStartTime: val));
  void updateCustomEndTime(String val) => emit(state.copyWith(customEndTime: val));

  Future<void> createSchedule() async {
    if (_isValid()) {
      emit(state.copyWith(status: CreateScheduleStatus.loading));
      
      final result = await reservationRepo.createReservation(
        hallId: state.hallId!,
        dayId: state.dayId!,
        startTimeSlotId: state.startTimeSlotId!,
        slotCount: state.duration!,
        reservationType: state.reservationType,
        courseId: state.courseId!,
        instructorId: state.instructorId!,
        levelId: state.levelId!,
        groupIds: state.selectedGroupIds,
        departmentIds: state.selectedDepartmentIds,
      );

      result.fold(
        (failure) => emit(state.copyWith(status: CreateScheduleStatus.failure, errorMessage: failure.errMessage)),
        (_) => emit(state.copyWith(status: CreateScheduleStatus.success)),
      );
    } else {
      emit(state.copyWith(
        status: CreateScheduleStatus.failure,
        errorMessage: 'Please fill all required fields correctly.',
      ));
    }
  }

  bool _isValid() {
    final mode = GetStoragePrefs.read<String>('facultyMode') ?? 'study';
    final isExam = mode == 'exam';

    bool baseValid = state.instructorId != null &&
           state.courseId != null &&
           state.hallId != null &&
           state.dayId != null &&
           state.levelId != null &&
           state.selectedGroupIds.isNotEmpty;

    if (isExam) {
      // For exams, we need custom times (or slots) and we don't need departments
      return baseValid && 
             (state.startTimeSlotId != null || (state.customStartTime != null && state.customEndTime != null));
    } else {
      // For study, we need slots and departments
      return baseValid && 
             state.startTimeSlotId != null && 
             state.duration != null &&
             state.selectedDepartmentIds.isNotEmpty;
    }
  }
}
