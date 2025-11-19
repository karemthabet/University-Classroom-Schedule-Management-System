// college_halls_repo.dart
import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';

abstract class CollegeHallsRepo {
  Future<Either<ServerFailure, List<CollegeHall>>> fetchHallsByCollege({
    required int facultyId,
  });
  
  Future<Either<ServerFailure, List<CollegeHall>>> fetchHallsByCollegeWithFilters({
    required int facultyId,
    required Map<String, dynamic> queryParams,
  });
}