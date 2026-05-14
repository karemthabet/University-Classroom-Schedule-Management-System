import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/faculty_admin/data/models/update_hall.dart';
import 'package:whatsapp/features/college_halls/data/models/paginated_halls_response.dart';

abstract class CollegeHallsRepo {
  Future<Either<ServerFailure, PaginatedHallsResponse>> getAllHalls({
    required int pageNumber,
    required int pageSize,
  });

  Future<Either<ServerFailure, PaginatedHallsResponse>>
  getHallsByPrimaryFacultyIdAsync({
    required int facultyId,
    required int pageNumber,
    required int pageSize,
  });

  Future<Either<ServerFailure, List<CollegeHall>>>
  getAssignHallsForFacultyIdAsync({required int facultyId});

  Future<Either<ServerFailure, PaginatedHallsResponse>>
  getHallsByCollegeWithFilters({
    required Map<String, dynamic> queryParams,
    required int pageNumber,
    required int pageSize,
  });

  Future<Either<ServerFailure, List<CollegeHall>>> searchHalls({
    required String name,
    bool? isPrimary,
    int? facultyId,
  });

  Future<Either<ServerFailure, CollegeHall>> createHall({
    required String number,
    required int capacityOfStudy,
    required int hallTypeId,
    required int primaryFacultyId,
  });

  Future<Either<ServerFailure, CollegeHall>> updateHall({
    required int id,
    required UpdateHallModel updateHall,
  });

  Future<Either<ServerFailure, List<CollegeHall>>> getAssignedHallsInExamMode();

  Future<Either<ServerFailure, void>> deleteHall({required int id});
}
