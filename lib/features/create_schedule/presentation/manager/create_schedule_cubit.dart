import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'create_schedule_state.dart';

class CreateScheduleCubit extends Cubit<CreateScheduleState> {
  CreateScheduleCubit() : super(const CreateScheduleState());

  void updateDoctorName(String val) => emit(state.copyWith(doctorName: val));
  void updateSubjectName(String val) => emit(state.copyWith(subjectName: val));
  void updateHallId(int val) => emit(state.copyWith(hallId: val));
  void updateDay(String val) => emit(state.copyWith(day: val));
  void updateStartSlotId(int val) => emit(state.copyWith(startSlotId: val));
  void updateDuration(int val) => emit(state.copyWith(duration: val));
  
  void toggleGroup(String group) {
    final groups = List<String>.from(state.selectedGroups);
    if (groups.contains(group)) {
      groups.remove(group);
    } else {
      groups.add(group);
    }
    emit(state.copyWith(selectedGroups: groups));
  }

  void updateType(String val) => emit(state.copyWith(type: val));
  void updateDepartment(String val) => emit(state.copyWith(department: val));
  void updateLevel(int val) => emit(state.copyWith(level: val));

  void createSchedule() {
    if (_isValid()) {
      emit(state.copyWith(status: CreateScheduleStatus.loading));
      
      final scheduleData = {
        "doctor_name": state.doctorName,
        "subject_name": state.subjectName,
        "hall_id": state.hallId,
        "day": state.day,
        "start_slot_id": state.startSlotId,
        "duration": state.duration,
        "groups": state.selectedGroups,
        "type": state.type,
        "level": state.level,
        "department": state.department,
      };

      // Logging for demonstration as per instructions
      print("Created Schedule Object: ${jsonEncode(scheduleData)}");
      
      // Simulating API call
      Future.delayed(const Duration(seconds: 1), () {
        emit(state.copyWith(status: CreateScheduleStatus.success));
      });
    } else {
      emit(state.copyWith(
        status: CreateScheduleStatus.failure,
        errorMessage: "All fields are required and at least one group must be selected.",
      ));
    }
  }

  bool _isValid() {
    return state.doctorName != null && state.doctorName!.trim().isNotEmpty &&
           state.subjectName != null && state.subjectName!.trim().isNotEmpty &&
           state.hallId != null &&
           state.day != null &&
           state.startSlotId != null &&
           state.duration != null &&
           state.selectedGroups.isNotEmpty &&
           state.type != null &&
           state.department != null &&
           state.level != null;
  }
}
