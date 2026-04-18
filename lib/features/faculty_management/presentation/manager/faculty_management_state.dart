import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';

enum FacultyManagementStatus { initial, loading, success, failure }

class FacultyManagementState {
  final FacultyManagementStatus status;
  final List<LevelModel> levels;
  final List<DoctorModel> doctors;
  final List<DepartmentModel> departments;
  final String? errorMessage;
  final String? successMessage;

  const FacultyManagementState({
    this.status = FacultyManagementStatus.initial,
    this.levels = const [],
    this.doctors = const [],
    this.departments = const [],
    this.errorMessage,
    this.successMessage,
  });

  FacultyManagementState copyWith({
    FacultyManagementStatus? status,
    List<LevelModel>? levels,
    List<DoctorModel>? doctors,
    List<DepartmentModel>? departments,
    String? errorMessage,
    String? successMessage,
  }) {
    return FacultyManagementState(
      status: status ?? this.status,
      levels: levels ?? this.levels,
      doctors: doctors ?? this.doctors,
      departments: departments ?? this.departments,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}
