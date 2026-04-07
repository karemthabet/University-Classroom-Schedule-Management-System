// lib/features/create_schedule/presentation/manager/create_schedule_state.dart

enum CreateScheduleStatus { initial, loading, success, failure }

class CreateScheduleState {
  final CreateScheduleStatus status;
  final String? doctorName;
  final String? subjectName;
  final int? hallId;
  final String? day;
  final int? startSlotId;
  final int? duration;
  final List<String> selectedGroups;
  final String? type;
  final String? department;
  final int? level;
  final String? errorMessage;

  const CreateScheduleState({
    this.status = CreateScheduleStatus.initial,
    this.doctorName,
    this.subjectName,
    this.hallId,
    this.day,
    this.startSlotId,
    this.duration,
    this.selectedGroups = const [],
    this.type,
    this.department,
    this.level,
    this.errorMessage,
  });

  CreateScheduleState copyWith({
    CreateScheduleStatus? status,
    String? doctorName,
    String? subjectName,
    int? hallId,
    String? day,
    int? startSlotId,
    int? duration,
    List<String>? selectedGroups,
    String? type,
    String? department,
    int? level,
    String? errorMessage,
  }) {
    return CreateScheduleState(
      status: status ?? this.status,
      doctorName: doctorName ?? this.doctorName,
      subjectName: subjectName ?? this.subjectName,
      hallId: hallId ?? this.hallId,
      day: day ?? this.day,
      startSlotId: startSlotId ?? this.startSlotId,
      duration: duration ?? this.duration,
      selectedGroups: selectedGroups ?? this.selectedGroups,
      type: type ?? this.type,
      department: department ?? this.department,
      level: level ?? this.level,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
