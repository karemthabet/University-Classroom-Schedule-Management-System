import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/features/college_halls/data/models/college_halls_model.dart';

abstract class CollegeHallsRepo {
  Future<Either<ServerFailure, CollegeHallsModel>> fetchCollegeHalls({
    required int facultyId,
    String? searchQuery,
    String? hallType,
    String? capacity,
    String? status,
  });
  Future<Either<ServerFailure, CollegeHallsModel>> fetchCollegeHallsWithFilters({
    required Map<String, dynamic> queryParams,
  });
}

