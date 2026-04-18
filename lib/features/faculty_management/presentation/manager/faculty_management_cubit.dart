import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_state.dart';

class FacultyManagementCubit extends Cubit<FacultyManagementState> {
  FacultyManagementCubit() : super(
    FacultyManagementState(
      levels: [
        LevelModel(id: 1, name: "Level 1", subjects: [SubjectModel(id: 101, name: "Introduction to CS")], groups: [GroupModel(id: 201, name: "A"), GroupModel(id: 202, name: "B")]),
        LevelModel(id: 2, name: "Level 2", subjects: [SubjectModel(id: 102, name: "Data Structures")], groups: [GroupModel(id: 203, name: "C"), GroupModel(id: 204, name: "D")]),
        LevelModel(id: 3, name: "Level 3", subjects: [SubjectModel(id: 103, name: "Database Systems")], groups: [GroupModel(id: 205, name: "E"), GroupModel(id: 206, name: "F")]),
        LevelModel(id: 4, name: "Level 4", subjects: [SubjectModel(id: 104, name: "Artificial Intelligence")], groups: [GroupModel(id: 207, name: "G"), GroupModel(id: 208, name: "H")]),
      ],
      doctors: [
        DoctorModel(id: 1, name: "Dr. Ahmed Hassan", department: "CS"),
        DoctorModel(id: 2, name: "Dr. Sarah Ali", department: "AI"),
        DoctorModel(id: 3, name: "Dr. Mohamed Khaled", department: "IS"),
      ],
      departments: [
        DepartmentModel(id: 1, name: "Computer Science (CS)"),
        DepartmentModel(id: 2, name: "Artificial Intelligence (AI)"),
        DepartmentModel(id: 3, name: "Information Systems (IS)"),
      ],
    ),
  );

  // --- Levels ---
  void addLevel(String name) {
    final levels = List<LevelModel>.from(state.levels);
    levels.add(LevelModel(id: DateTime.now().millisecondsSinceEpoch, name: name));
    emit(state.copyWith(levels: levels, successMessage: "Level added successfully"));
  }

  void updateLevel(int id, String newName) {
    final levels = state.levels.map((l) {
      if (l.id == id) {
        return l.copyWith(name: newName);
      }
      return l;
    }).toList();
    emit(state.copyWith(levels: levels, successMessage: "Level updated successfully"));
  }

  void deleteLevel(int id) {
    final levels = state.levels.where((l) => l.id != id).toList();
    emit(state.copyWith(levels: levels, successMessage: "Level deleted successfully"));
  }

  // --- Subjects per Level ---
  void addSubject(int levelId, String name) {
    final levels = state.levels.map((l) {
      if (l.id == levelId) {
        final subjects = List<SubjectModel>.from(l.subjects);
        subjects.add(SubjectModel(id: DateTime.now().millisecondsSinceEpoch, name: name));
        return l.copyWith(subjects: subjects);
      }
      return l;
    }).toList();
    emit(state.copyWith(levels: levels, successMessage: "Subject added successfully"));
  }

  void updateSubject(int levelId, int subjectId, String newName) {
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
    emit(state.copyWith(levels: levels, successMessage: "Subject updated successfully"));
  }

  void deleteSubject(int levelId, int subjectId) {
    final levels = state.levels.map((l) {
      if (l.id == levelId) {
        final subjects = l.subjects.where((s) => s.id != subjectId).toList();
        return l.copyWith(subjects: subjects);
      }
      return l;
    }).toList();
    emit(state.copyWith(levels: levels, successMessage: "Subject deleted successfully"));
  }

  // --- Groups per Level ---
  void addGroups(int levelId, List<String> names) {
    final levels = state.levels.map((l) {
      if (l.id == levelId) {
        final groups = List<GroupModel>.from(l.groups);
        for (var name in names) {
          groups.add(GroupModel(id: DateTime.now().millisecondsSinceEpoch + names.indexOf(name), name: name));
        }
        return l.copyWith(groups: groups);
      }
      return l;
    }).toList();
    emit(state.copyWith(levels: levels, successMessage: "Groups added successfully"));
  }

  void addGroup(int levelId, String name) {
    addGroups(levelId, [name]);
  }

  void updateGroup(int levelId, int groupId, String newName) {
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
    emit(state.copyWith(levels: levels, successMessage: "Group updated successfully"));
  }

  void deleteGroup(int levelId, int groupId) {
    final levels = state.levels.map((l) {
      if (l.id == levelId) {
        final groups = l.groups.where((g) => g.id != groupId).toList();
        return l.copyWith(groups: groups);
      }
      return l;
    }).toList();
    emit(state.copyWith(levels: levels, successMessage: "Group deleted successfully"));
  }

  // --- Doctors ---
  void addDoctor(String name, String? department) {
    final doctors = List<DoctorModel>.from(state.doctors);
    doctors.add(DoctorModel(id: DateTime.now().millisecondsSinceEpoch, name: name, department: department));
    emit(state.copyWith(doctors: doctors, successMessage: "Doctor added successfully"));
  }

  void updateDoctor(int id, String name, String? department) {
    final doctors = state.doctors.map((d) {
      if (d.id == id) {
        return DoctorModel(id: id, name: name, department: department);
      }
      return d;
    }).toList();
    emit(state.copyWith(doctors: doctors, successMessage: "Doctor updated successfully"));
  }

  void deleteDoctor(int id) {
    final doctors = state.doctors.where((d) => d.id != id).toList();
    emit(state.copyWith(doctors: doctors, successMessage: "Doctor deleted successfully"));
  }

  // --- Departments ---
  void addDepartment(String name) {
    final departments = List<DepartmentModel>.from(state.departments);
    departments.add(DepartmentModel(id: DateTime.now().millisecondsSinceEpoch, name: name));
    emit(state.copyWith(departments: departments, successMessage: "Department added successfully"));
  }

  void updateDepartment(int id, String name) {
    final departments = state.departments.map((d) {
      if (d.id == id) {
        return DepartmentModel(id: id, name: name);
      }
      return d;
    }).toList();
    emit(state.copyWith(departments: departments, successMessage: "Department updated successfully"));
  }

  void deleteDepartment(int id) {
    final departments = state.departments.where((d) => d.id != id).toList();
    emit(state.copyWith(departments: departments, successMessage: "Department deleted successfully"));
  }
}
