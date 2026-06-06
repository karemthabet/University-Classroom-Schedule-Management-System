import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'package:whatsapp/features/faculty_management/data/repos/faculty_management_repo.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';

class FacultyManagementCubit extends Cubit<FacultyManagementState> {
  final FacultyManagementRepo facultyManagementRepo;

  FacultyManagementCubit(this.facultyManagementRepo) : super(
    const FacultyManagementState(),
  );

  // --- Levels ---
  Future<void> fetchLevels() async {
    emit(state.copyWith(isLoading: true, errorMessage: null, successMessage: null));
    final result = await facultyManagementRepo.getLevels();

    await result.fold(
      (failure) async => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage, levels: [])),
      (levels) async {
        final hydratedLevels = await _attachSubjectsToLevels(levels);
        emit(state.copyWith(isLoading: false, levels: hydratedLevels));
      },
    );
  }

  Future<void> fetchLevelsByFacultyId(int facultyId) async {
    emit(state.copyWith(isLoading: true, errorMessage: null, successMessage: null));
    final result = await facultyManagementRepo.getLevelsByFacultyId(facultyId: facultyId);

    await result.fold(
      (failure) async => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage, levels: [])),
      (levels) async {
        final hydratedLevels = await _attachSubjectsToLevels(levels);
        emit(state.copyWith(isLoading: false, levels: hydratedLevels));
      },
    );
  }

  Future<List<LevelModel>> _attachSubjectsToLevels(List<LevelModel> levels) async {
    final hydratedLevels = await Future.wait(levels.map((level) async {
      final result = await facultyManagementRepo.getCoursesByLevel(levelId: level.id);
      return result.fold(
        (_) => level,
        (subjects) => level.copyWith(subjects: subjects),
      );
    }));
    return hydratedLevels;
  }

  Future<void> addLevel(String name, int facultyId) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.createLevel(
      name: name,
      facultyId: facultyId,
    );

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (newLevel) {
        final levels = List<LevelModel>.from(state.levels);
        levels.add(newLevel);
        emit(state.copyWith(
          isLoading: false,
          levels: levels,
          successMessage: 'levelAddedSuccessfully',
        ));
      },
    );
  }

  Future<void> updateLevel(int id, String newName) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.updateLevel(
      id: id,
      name: newName,
    );

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (_) {
        final levels = state.levels.map((l) {
          if (l.id == id) {
            return l.copyWith(name: newName);
          }
          return l;
        }).toList();
        emit(state.copyWith(
          isLoading: false,
          levels: levels,
          successMessage: 'levelUpdatedSuccessfully',
        ));
      },
    );
  }

  Future<void> deleteLevel(int id) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.deleteLevel(id: id);

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (_) {
        final levels = state.levels.where((l) => l.id != id).toList();
        emit(state.copyWith(
          isLoading: false,
          levels: levels,
          successMessage: 'levelDeletedSuccessfully',
        ));
      },
    );
  }

  // --- Subjects per Level ---
  Future<void> fetchCourses(int levelId) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.getCoursesByLevel(levelId: levelId);

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (courses) {
        final levels = state.levels.map((l) {
          if (l.id == levelId) {
            return l.copyWith(subjects: courses);
          }
          return l;
        }).toList();
        emit(state.copyWith(isLoading: false, levels: levels));
      },
    );
  }

  Future<void> addSubject(int levelId, String name) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.createCourse(
      name: name,
      levelId: levelId,
    );

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (newCourse) {
        final levels = state.levels.map((l) {
          if (l.id == levelId) {
            final subjects = List<SubjectModel>.from(l.subjects);
            subjects.add(newCourse);
            return l.copyWith(subjects: subjects);
          }
          return l;
        }).toList();
        emit(state.copyWith(
          isLoading: false,
          levels: levels,
          successMessage: 'subjectAddedSuccessfully',
        ));
      },
    );
  }

  Future<void> updateSubject(int levelId, int subjectId, String newName) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.updateCourse(
      id: subjectId,
      name: newName,
    );

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (_) {
        final levels = state.levels.map((l) {
          if (l.id == levelId) {
            final subjects = l.subjects.map((s) {
              if (s.id == subjectId) {
                return SubjectModel(id: s.id, name: newName);
              }
              return s;
            }).toList();
            return l.copyWith(subjects: subjects);
          }
          return l;
        }).toList();
        emit(state.copyWith(
          isLoading: false,
          levels: levels,
          successMessage: 'subjectUpdatedSuccessfully',
        ));
      },
    );
  }

  Future<void> deleteSubject(int levelId, int subjectId) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.deleteCourse(id: subjectId);

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (_) {
        final levels = state.levels.map((l) {
          if (l.id == levelId) {
            final subjects = l.subjects.where((s) => s.id != subjectId).toList();
            return l.copyWith(subjects: subjects);
          }
          return l;
        }).toList();
        emit(state.copyWith(
          isLoading: false,
          levels: levels,
          successMessage: 'subjectDeletedSuccessfully',
        ));
      },
    );
  }

  // --- Groups per Level ---
  Future<void> fetchGroups(int levelId) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.getGroupsByLevel(levelId: levelId);

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (groups) {
        final levels = state.levels.map((l) {
          if (l.id == levelId) {
            return l.copyWith(groups: groups);
          }
          return l;
        }).toList();
        emit(state.copyWith(isLoading: false, levels: levels));
      },
    );
  }

  Future<void> addGroups(int levelId, List<String> names) async {
    emit(state.copyWith(isLoading: true));
    bool hasError = false;
    String? lastError;

    for (var name in names) {
      final result = await facultyManagementRepo.createGroup(
        name: name,
        levelId: levelId,
      );

      result.fold(
        (failure) {
          hasError = true;
          lastError = failure.errMessage;
        },
        (newGroup) {
          final levels = state.levels.map((l) {
            if (l.id == levelId) {
              final groups = List<GroupModel>.from(l.groups);
              groups.add(newGroup);
              return l.copyWith(groups: groups);
            }
            return l;
          }).toList();
          emit(state.copyWith(levels: levels));
        },
      );
    }

    emit(state.copyWith(
      isLoading: false,
      errorMessage: hasError ? lastError : null,
      successMessage: hasError ? null : 'groupsAddedSuccessfully',
    ));
  }

  Future<void> addGroup(int levelId, String name) async {
    await addGroups(levelId, [name]);
  }

  Future<void> updateGroup(int levelId, int groupId, String newName) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.updateGroup(
      id: groupId,
      name: newName,
      levelId: levelId,
    );

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (_) {
        final levels = state.levels.map((l) {
          if (l.id == levelId) {
            final groups = l.groups.map((g) {
              if (g.id == groupId) {
                return GroupModel(id: g.id, name: newName);
              }
              return g;
            }).toList();
            return l.copyWith(groups: groups);
          }
          return l;
        }).toList();
        emit(state.copyWith(
          isLoading: false,
          levels: levels,
          successMessage: 'groupUpdatedSuccessfully',
        ));
      },
    );
  }

  Future<void> deleteGroup(int levelId, int groupId) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.deleteGroup(id: groupId);

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (_) {
        final levels = state.levels.map((l) {
          if (l.id == levelId) {
            final groups = l.groups.where((g) => g.id != groupId).toList();
            return l.copyWith(groups: groups);
          }
          return l;
        }).toList();
        emit(state.copyWith(
          isLoading: false,
          levels: levels,
          successMessage: 'groupDeletedSuccessfully',
        ));
      },
    );
  }

  // --- Doctors (Instructors) ---
  Future<void> fetchInstructors() async {
    emit(state.copyWith(isLoading: true, errorMessage: null, successMessage: null));
    final result = await facultyManagementRepo.getInstructors();

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage, doctors: [])),
      (instructors) => emit(state.copyWith(isLoading: false, doctors: instructors)),
    );
  }

  Future<void> fetchInstructorsByFacultyId(int facultyId) async {
    emit(state.copyWith(isLoading: true, errorMessage: null, successMessage: null));
    final result = await facultyManagementRepo.getInstructorsByFacultyId(facultyId: facultyId);

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage, doctors: [])),
      (instructors) => emit(state.copyWith(isLoading: false, doctors: instructors)),
    );
  }

  Future<void> addDoctor(String name, int facultyId) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.createInstructor(
      name: name,
      facultyId: facultyId,
    );

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (newInstructor) {
        final doctors = List<DoctorModel>.from(state.doctors);
        doctors.add(newInstructor);
        emit(state.copyWith(
          isLoading: false,
          doctors: doctors,
          successMessage: 'instructorAddedSuccessfully',
        ));
      },
    );
  }

  Future<void> updateDoctor(int id, String name, int facultyId) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.updateInstructor(
      id: id,
      name: name,
      facultyId: facultyId,
    );

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (_) {
        final doctors = state.doctors.map((d) {
          if (d.id == id) {
            return DoctorModel(id: id, name: name);
          }
          return d;
        }).toList();
        emit(state.copyWith(
          isLoading: false,
          doctors: doctors,
          successMessage: 'instructorUpdatedSuccessfully',
        ));
      },
    );
  }

  Future<void> deleteDoctor(int id) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.deleteInstructor(id: id);

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (_) {
        final doctors = state.doctors.where((d) => d.id != id).toList();
        emit(state.copyWith(
          isLoading: false,
          doctors: doctors,
          successMessage: 'instructorDeletedSuccessfully',
        ));
      },
    );
  }

  // --- Departments ---
  Future<void> fetchDepartments() async {
    emit(state.copyWith(isLoading: true, errorMessage: null, successMessage: null));
    final result = await facultyManagementRepo.getDepartments();

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage, departments: [])),
      (departments) => emit(state.copyWith(isLoading: false, departments: departments)),
    );
  }

  Future<void> fetchDepartmentsByFacultyId(int facultyId) async {
    emit(state.copyWith(isLoading: true, errorMessage: null, successMessage: null));
    final result = await facultyManagementRepo.getDepartmentsByFacultyId(facultyId: facultyId);

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage, departments: [])),
      (departments) => emit(state.copyWith(isLoading: false, departments: departments)),
    );
  }

  Future<void> addDepartment(String name, int facultyId) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.createDepartment(
      name: name,
      facultyId: facultyId,
    );

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (newDept) {
        final departments = List<DepartmentModel>.from(state.departments);
        departments.add(newDept);
        emit(state.copyWith(
          isLoading: false,
          departments: departments,
          successMessage: 'departmentAddedSuccessfully',
        ));
      },
    );
  }

  Future<void> updateDepartment(int id, String name, int facultyId) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.updateDepartment(
      id: id,
      name: name,
      facultyId: facultyId,
    );

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (_) {
        final departments = state.departments.map((d) {
          if (d.id == id) {
            return DepartmentModel(id: id, name: name);
          }
          return d;
        }).toList();
        emit(state.copyWith(
          isLoading: false,
          departments: departments,
          successMessage: 'departmentUpdatedSuccessfully',
        ));
      },
    );
  }

  Future<void> deleteDepartment(int id) async {
    emit(state.copyWith(isLoading: true));
    final result = await facultyManagementRepo.deleteDepartment(id: id);

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.errMessage)),
      (_) {
        final departments = state.departments.where((d) => d.id != id).toList();
        emit(state.copyWith(
          isLoading: false,
          departments: departments,
          successMessage: 'departmentDeletedSuccessfully',
        ));
      },
    );
  }
}
