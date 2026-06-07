import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:intl/intl.dart';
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
  void updateHallId(int val) {
    if (!state.selectedHallIds.contains(val)) {
      emit(state.copyWith(selectedHallIds: [...state.selectedHallIds, val]));
    }
  }

  void toggleHallSelection(int id, String name) {
    final ids = List<int>.from(state.selectedHallIds);
    final names = List<String>.from(state.selectedHallNames);
    if (ids.contains(id)) {
      ids.remove(id);
      names.remove(name);
    } else {
      ids.add(id);
      names.add(name);
    }
    emit(state.copyWith(selectedHallIds: ids, selectedHallNames: names));
  }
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

  void updateType(int val) {
    if (_requiresFullAcademicFields(val)) {
      emit(state.copyWith(reservationType: val));
    } else if (_requiresInstructorOnly(val)) {
      emit(state.copyWith(
        reservationType: val,
        clearCourseId: true,
        clearLevelId: true,
        clearNumberOfStudents: true,
        selectedGroupIds: const [],
      ));
    } else {
      emit(state.copyWith(
        reservationType: val,
        clearCourseId: true,
        clearInstructorId: true,
        clearLevelId: true,
        clearNumberOfStudents: true,
        selectedGroupIds: const [],
        selectedDepartmentIds: const [],
      ));
    }
  }
  void updateLevel(int val) => emit(state.copyWith(levelId: val));
  void updateCustomStartTime(String val) => emit(state.copyWith(customStartTime: val));
  void updateCustomEndTime(String val) => emit(state.copyWith(customEndTime: val));
  void updateCustomDate(String val) {
    emit(state.copyWith(customDate: val));
    try {
      final date = DateTime.parse(val);
      int dayId;
      switch (date.weekday) {
        case DateTime.saturday: dayId = 1; break;
        case DateTime.sunday: dayId = 2; break;
        case DateTime.monday: dayId = 3; break;
        case DateTime.tuesday: dayId = 4; break;
        case DateTime.wednesday: dayId = 5; break;
        case DateTime.thursday: dayId = 6; break;
        case DateTime.friday: dayId = 7; break;
        default: dayId = 1;
      }
      updateDayId(dayId);
    } catch (e) {
      // Ignore parsing errors
    }
  }
  void updateRegisteredStudentsCount(int val) => emit(state.copyWith(registeredStudentsCount: val));
  void updateNumberOfStudents(int val) => emit(state.copyWith(numberOfStudents: val));
  
  void resetReservationType() => emit(state.copyWith(reservationType: -1));

  Future<void> createSchedule() async {
    if (_isValid()) {
      emit(state.copyWith(status: CreateScheduleStatus.loading));

      int? finalStartSlotId = state.startTimeSlotId;
      int? finalSlotCount = state.duration;

      // Handle custom times for Exam Mode
      if (state.customStartTime != null && state.customEndTime != null) {
        // Try to find the slot that matches the custom start time
        // Note: This is a heuristic. We compare formatted times or raw strings.
        try {
          final startSlot = state.slots.firstWhere(
            (s) => s.startTime.startsWith(state.customStartTime!) || s.startTimeFormatted.contains(state.customStartTime!),
          );
          finalStartSlotId = startSlot.id;

          // For slot count, we could try to calculate based on end time, 
          // but for now let's assume 1 slot if not found, or calculate if slots are sequential.
          finalSlotCount = 1; 
          // If we want to be fancy, we find how many slots fit between start and end.
        } catch (e) {
          // If no slot matches exactly, we might have an issue with the API
          // But we'll fallback to whatever is selected or error out.
        }
      }
      
      final isExam = GetStoragePrefs.read<String>(AppConstants.facultyMode) == AppConstants.examMode;

      if (isExam) {
        // Prepare data for Exam Schedule API
        final examDateStr = state.customDate ?? DateTime.now().toIso8601String();
        // Convert yyyy/mm/dd to yyyy-mm-dd if needed, but the repo just passes it.
        // Let's assume the user picks it correctly or we format it.
        
        final result = await reservationRepo.createExamSchedule(
          courseId: state.courseId!,
          levelId: state.levelId!,
          examType: state.reservationType == 3 ? 0 : 1, // 3 -> Midterm(0), 4 -> Final(1)
          examDate: examDateStr,
          dayName: state.dayId != null ? _getDayName(state.dayId!) : DateFormat('EEEE').format(DateTime.now()),
          startTime: state.customStartTime ?? (finalStartSlotId != null ? state.slots.firstWhere((s) => s.id == finalStartSlotId).startTime : '08:00:00'),
          endTime: state.customEndTime ?? '10:00:00',
          registeredStudentsCount: state.registeredStudentsCount ?? 0,
          hallIds: state.selectedHallIds,
        );

        result.fold(
          (failure) => emit(state.copyWith(
            status: CreateScheduleStatus.failure,
            errorMessage: failure.errMessage,
          )),
          (_) => emit(state.copyWith(status: CreateScheduleStatus.success)),
        );
      } else {
        bool overallSuccess = true;
        String? firstError;

        for (final hallId in state.selectedHallIds) {
          final result = await reservationRepo.createReservation(
            hallId: hallId,
            dayId: state.dayId!,
            startTimeSlotId: finalStartSlotId ?? 0,
            slotCount: finalSlotCount ?? 1,
            reservationType: state.reservationType,
            courseId: state.courseId,
            instructorId: state.instructorId,
            levelId: state.levelId,
            groupIds: state.selectedGroupIds,
            departmentIds: state.selectedDepartmentIds,
            numberOfStudents: state.numberOfStudents,
          );

          result.fold(
            (failure) {
              overallSuccess = false;
              firstError ??= failure.errMessage;
            },
            (_) {},
          );
        }

        if (overallSuccess) {
          emit(state.copyWith(status: CreateScheduleStatus.success));
        } else {
          emit(state.copyWith(
            status: CreateScheduleStatus.failure,
            errorMessage: firstError ?? 'Failed to create some reservations',
          ));
        }
      }
    } else {
      emit(state.copyWith(
        status: CreateScheduleStatus.failure,
        errorMessage: 'Please fill all required fields correctly.',
      ));
    }
  }

  bool _isValid() {
    final mode = GetStoragePrefs.read<String>(AppConstants.facultyMode) ?? AppConstants.studyMode;
    final isExam = mode == AppConstants.examMode;

    if (isExam) {
      final baseValid = state.courseId != null &&
          state.selectedHallIds.isNotEmpty &&
          state.dayId != null &&
          state.levelId != null;

      // For exams, we need custom times, date, registered students, and we don't need departments, doctors, or groups
      return baseValid && 
             (state.startTimeSlotId != null || (state.customStartTime != null && state.customEndTime != null)) &&
             state.customDate != null &&
             state.registeredStudentsCount != null;
    } else {
      final baseValid = state.selectedHallIds.isNotEmpty &&
          state.dayId != null &&
          state.startTimeSlotId != null &&
          state.duration != null;

      if (_requiresFullAcademicFields(state.reservationType)) {
        return baseValid &&
            state.courseId != null &&
            state.instructorId != null &&
            state.levelId != null &&
            state.selectedGroupIds.isNotEmpty &&
            state.selectedDepartmentIds.isNotEmpty &&
            state.numberOfStudents != null &&
            state.numberOfStudents! > 0;
      }

      if (_requiresInstructorOnly(state.reservationType)) {
        return baseValid && state.instructorId != null;
      }

      return baseValid;
    }
  }

  bool _requiresFullAcademicFields(int reservationType) =>
      reservationType == 0 || reservationType == 1;

  bool _requiresInstructorOnly(int reservationType) =>
      reservationType == 2 || reservationType == 4 || reservationType == 3;

  String _getDayName(int id) {
    switch (id) {
      case 1: return 'Saturday';
      case 2: return 'Sunday';
      case 3: return 'Monday';
      case 4: return 'Tuesday';
      case 5: return 'Wednesday';
      case 6: return 'Thursday';
      case 7: return 'Friday';
      default: return 'Saturday';
    }
  }
}
