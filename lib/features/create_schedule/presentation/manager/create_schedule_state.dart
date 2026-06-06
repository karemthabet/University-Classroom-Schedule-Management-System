import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';

enum CreateScheduleStatus { initial, loading, success, failure }

class CreateScheduleState {
  final CreateScheduleStatus status;
  final int? instructorId;
  final int? courseId;
  final int? hallId;
  final int? dayId;
  final int? startTimeSlotId;
  final int? duration; // Slot count
  final List<int> selectedGroupIds;
  final List<int> selectedDepartmentIds;
  final int reservationType; // 0 for Lecture, 1 for Section
  final int? levelId;
  final List<TimeSlotModel> slots;
  final String? errorMessage;
  final bool isLoadingSlots;
  final String? customStartTime;
  final String? customEndTime;
  final String? customDate;
  final int? registeredStudentsCount;
  final int? numberOfStudents;
  final List<int> selectedHallIds;
  final List<String> selectedHallNames;

  const CreateScheduleState({
    this.status = CreateScheduleStatus.initial,
    this.instructorId,
    this.courseId,
    this.hallId,
    this.dayId,
    this.startTimeSlotId,
    this.duration,
    this.selectedGroupIds = const [],
    this.selectedDepartmentIds = const [],
    this.reservationType = 0,
    this.levelId,
    this.slots = const [],
    this.errorMessage,
    this.isLoadingSlots = false,
    this.customStartTime,
    this.customEndTime,
    this.customDate,
    this.registeredStudentsCount,
    this.numberOfStudents,
    this.selectedHallIds = const [],
    this.selectedHallNames = const [],
  });

  CreateScheduleState copyWith({
    CreateScheduleStatus? status,
    int? instructorId,
    int? courseId,
    int? hallId,
    int? dayId,
    int? startTimeSlotId,
    int? duration,
    List<int>? selectedGroupIds,
    List<int>? selectedDepartmentIds,
    int? reservationType,
    int? levelId,
    List<TimeSlotModel>? slots,
    String? errorMessage,
    bool? isLoadingSlots,
    String? customStartTime,
    String? customEndTime,
    String? customDate,
    int? registeredStudentsCount,
    int? numberOfStudents,
    List<int>? selectedHallIds,
    List<String>? selectedHallNames,
    bool clearInstructorId = false,
    bool clearCourseId = false,
    bool clearLevelId = false,
    bool clearNumberOfStudents = false,
  }) {
    return CreateScheduleState(
      status: status ?? this.status,
      instructorId: clearInstructorId ? null : instructorId ?? this.instructorId,
      courseId: clearCourseId ? null : courseId ?? this.courseId,
      hallId: hallId ?? this.hallId,
      dayId: dayId ?? this.dayId,
      startTimeSlotId: startTimeSlotId ?? this.startTimeSlotId,
      duration: duration ?? this.duration,
      selectedGroupIds: selectedGroupIds ?? this.selectedGroupIds,
      selectedDepartmentIds: selectedDepartmentIds ?? this.selectedDepartmentIds,
      reservationType: reservationType ?? this.reservationType,
      levelId: clearLevelId ? null : levelId ?? this.levelId,
      slots: slots ?? this.slots,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoadingSlots: isLoadingSlots ?? this.isLoadingSlots,
      customStartTime: customStartTime ?? this.customStartTime,
      customEndTime: customEndTime ?? this.customEndTime,
      customDate: customDate ?? this.customDate,
      registeredStudentsCount: registeredStudentsCount ?? this.registeredStudentsCount,
      numberOfStudents: clearNumberOfStudents ? null : numberOfStudents ?? this.numberOfStudents,
      selectedHallIds: selectedHallIds ?? this.selectedHallIds,
      selectedHallNames: selectedHallNames ?? this.selectedHallNames,
    );
  }
}
