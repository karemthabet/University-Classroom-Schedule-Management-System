import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';

enum FacultyManagementStatus { initial, loading, success, failure }

class FacultyManagementState {
  final FacultyManagementStatus status;
  final bool isLoading;
  final List<LevelModel> levels;
  final List<DoctorModel> doctors;
  final List<DepartmentModel> departments;
  final String? errorMessage;
  final String? successMessage;

  const FacultyManagementState({
    this.status = FacultyManagementStatus.initial,
    this.isLoading = false,
    this.levels = const [],
    this.doctors = const [],
    this.departments = const [],
    this.errorMessage,
    this.successMessage,
  });

  FacultyManagementState copyWith({
    FacultyManagementStatus? status,
    bool? isLoading,
    List<LevelModel>? levels,
    List<DoctorModel>? doctors,
    List<DepartmentModel>? departments,
    String? errorMessage,
    String? successMessage,
  }) {
    return FacultyManagementState(
      status: status ?? this.status,
      isLoading: isLoading ?? false, // Default to false if not provided (stop loading)
      levels: levels ?? this.levels,
      doctors: doctors ?? this.doctors,
      departments: departments ?? this.departments,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}
