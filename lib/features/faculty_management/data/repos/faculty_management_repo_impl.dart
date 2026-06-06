import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'faculty_management_repo.dart';

class FacultyManagementRepoImpl implements FacultyManagementRepo {
  final ApiService apiService;

  FacultyManagementRepoImpl({required this.apiService});

  @override
  Future<Either<Failure, LevelModel>> createLevel({
    required String name,
    required int facultyId,
  }) async {
    try {
      final response = await apiService.post(
        ApiPaths.createLevel,
        data: {
          'name': name,
          'facultyId': facultyId,
        },
      );
      return Right(LevelModel.fromJson(response));
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateLevel({
    required int id,
    required String name,
  }) async {
    try {
      await apiService.put(
        '${ApiPaths.updateLevel}?id=$id',
        data: {
          'name': name,
        },
      );
      return const Right(null);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteLevel({
    required int id,
  }) async {
    try {
      await apiService.delete(
        '${ApiPaths.deleteLevel}?id=$id',
      );
      return const Right(null);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<LevelModel>>> getLevels() async {
    try {
      final response = await apiService.get(ApiPaths.getLevelsByFacultyId);
      final List<LevelModel> levels = (response as List)
          .map((e) => LevelModel.fromJson(e))
          .toList();
      return Right(levels);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<LevelModel>>> getLevelsByFacultyId({required int facultyId}) async {
    try {
      final response = await apiService.get(ApiPaths.getLevelsByFacultyId, queryParameters: {'facultyId': facultyId});
      final List<LevelModel> levels = (response as List)
          .map((e) => LevelModel.fromJson(e))
          .toList();
      return Right(levels);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<SubjectModel>>> getCoursesByLevel({
    required int levelId,
  }) async {
    try {
      final response = await apiService.get(
        '${ApiPaths.getCoursesByLevel}?levelId=$levelId',
      );
      final List<SubjectModel> courses = (response as List)
          .map((e) => SubjectModel.fromJson(e))
          .toList();
      return Right(courses);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, SubjectModel>> createCourse({
    required String name,
    required int levelId,
    List<int> instructorIds = const [],
  }) async {
    try {
      final response = await apiService.post(
        ApiPaths.createCourse,
        data: {
          'name': name,
          'levelId': levelId,
          'instructorIds': instructorIds,
        },
      );
      return Right(SubjectModel.fromJson(response));
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateCourse({
    required int id,
    required String name,
  }) async {
    try {
      await apiService.put(
        '${ApiPaths.updateCourse}?id=$id',
        data: {
          'name': name,
        },
      );
      return const Right(null);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCourse({
    required int id,
  }) async {
    try {
      await apiService.delete(
        '${ApiPaths.deleteCourse}?id=$id',
      );
      return const Right(null);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<GroupModel>>> getGroupsByLevel({
    required int levelId,
  }) async {
    try {
      final response = await apiService.get(
        '${ApiPaths.getGroupsByLevel}?levelId=$levelId',
      );
      final List<GroupModel> groups = (response as List)
          .map((e) => GroupModel.fromJson(e))
          .toList();
      return Right(groups);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, GroupModel>> createGroup({
    required String name,
    required int levelId,
  }) async {
    try {
      final response = await apiService.post(
        ApiPaths.createGroup,
        data: {
          'name': name,
          'levelId': levelId,
        },
      );
      return Right(GroupModel.fromJson(response));
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateGroup({
    required int id,
    required String name,
    required int levelId,
  }) async {
    try {
      await apiService.put(
        '${ApiPaths.updateGroup}?id=$id',
        data: {
          'name': name,
          'levelId': levelId,
        },
      );
      return const Right(null);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteGroup({
    required int id,
  }) async {
    try {
      await apiService.delete(
        '${ApiPaths.deleteGroup}?id=$id',
      );
      return const Right(null);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<DoctorModel>>> getInstructors() async {
    try {
      final response = await apiService.get(ApiPaths.getInstructorsByFaculty);
      final List<DoctorModel> instructors = (response as List)
          .map((e) => DoctorModel.fromJson(e))
          .toList();
      return Right(instructors);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<DoctorModel>>> getInstructorsByFacultyId({required int facultyId}) async {
    try {
      final response = await apiService.get(ApiPaths.getInstructorsByFaculty, queryParameters: {'facultyId': facultyId});
      final List<DoctorModel> instructors = (response as List)
          .map((e) => DoctorModel.fromJson(e))
          .toList();
      return Right(instructors);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, DoctorModel>> createInstructor({
    required String name,
    required int facultyId,
  }) async {
    try {
      final response = await apiService.post(
        ApiPaths.createInstructor,
        data: {
          'name': name,
          'facultyId': facultyId,
        },
      );
      return Right(DoctorModel.fromJson(response));
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateInstructor({
    required int id,
    required String name,
    required int facultyId,
  }) async {
    try {
      await apiService.put(
        '${ApiPaths.updateInstructor}?id=$id',
        data: {
          'name': name,
          'facultyId': facultyId,
        },
      );
      return const Right(null);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteInstructor({
    required int id,
  }) async {
    try {
      await apiService.delete(
        '${ApiPaths.deleteInstructor}?id=$id',
      );
      return const Right(null);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<DepartmentModel>>> getDepartments() async {
    try {
      final response = await apiService.get(ApiPaths.getDepartmentsByFaculty);
      final List<DepartmentModel> departments = (response as List)
          .map((e) => DepartmentModel.fromJson(e))
          .toList();
      return Right(departments);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<DepartmentModel>>> getDepartmentsByFacultyId({required int facultyId}) async {
    try {
      final response = await apiService.get(ApiPaths.getDepartmentsByFaculty, queryParameters: {'facultyId': facultyId});
      final List<DepartmentModel> departments = (response as List)
          .map((e) => DepartmentModel.fromJson(e))
          .toList();
      return Right(departments);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, DepartmentModel>> createDepartment({
    required String name,
    required int facultyId,
  }) async {
    try {
      final response = await apiService.post(
        ApiPaths.createDepartment,
        data: {
          'name': name,
          'facultyId': facultyId,
        },
      );
      return Right(DepartmentModel.fromJson(response));
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateDepartment({
    required int id,
    required String name,
    required int facultyId,
  }) async {
    try {
      await apiService.put(
        '${ApiPaths.updateDepartment}?id=$id',
        data: {
          'name': name,
          'facultyId': facultyId,
        },
      );
      return const Right(null);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteDepartment({
    required int id,
  }) async {
    try {
      await apiService.delete(
        '${ApiPaths.deleteDepartment}?id=$id',
      );
      return const Right(null);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }
}
