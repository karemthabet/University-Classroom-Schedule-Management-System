import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';

abstract class FacultyManagementRepo {
  Future<Either<Failure, LevelModel>> createLevel({
    required String name,
    required int facultyId,
  });

  Future<Either<Failure, void>> updateLevel({
    required int id,
    required String name,
  });

  Future<Either<Failure, void>> deleteLevel({
    required int id,
  });

  Future<Either<Failure, List<LevelModel>>> getLevels();

  Future<Either<Failure, List<LevelModel>>> getLevelsByFacultyId({required int facultyId});

  Future<Either<Failure, List<SubjectModel>>> getCoursesByLevel({
    required int levelId,
  });

  Future<Either<Failure, SubjectModel>> createCourse({
    required String name,
    required int levelId,
    List<int> instructorIds = const [],
  });

  Future<Either<Failure, void>> updateCourse({
    required int id,
    required String name,
  });

  Future<Either<Failure, void>> deleteCourse({
    required int id,
  });

  Future<Either<Failure, List<GroupModel>>> getGroupsByLevel({
    required int levelId,
  });

  Future<Either<Failure, GroupModel>> createGroup({
    required String name,
    required int levelId,
  });

  Future<Either<Failure, void>> updateGroup({
    required int id,
    required String name,
    required int levelId,
  });

  Future<Either<Failure, void>> deleteGroup({
    required int id,
  });

  Future<Either<Failure, List<DoctorModel>>> getInstructors();

  Future<Either<Failure, List<DoctorModel>>> getInstructorsByFacultyId({required int facultyId});

  Future<Either<Failure, DoctorModel>> createInstructor({
    required String name,
    required int facultyId,
  });

  Future<Either<Failure, void>> updateInstructor({
    required int id,
    required String name,
    required int facultyId,
  });

  Future<Either<Failure, void>> deleteInstructor({
    required int id,
  });

  Future<Either<Failure, List<DepartmentModel>>> getDepartments();

  Future<Either<Failure, List<DepartmentModel>>> getDepartmentsByFacultyId({required int facultyId});

  Future<Either<Failure, DepartmentModel>> createDepartment({
    required String name,
    required int facultyId,
  });

  Future<Either<Failure, void>> updateDepartment({
    required int id,
    required String name,
    required int facultyId,
  });

  Future<Either<Failure, void>> deleteDepartment({
    required int id,
  });
}
