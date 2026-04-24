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
}
