// college_halls_repo.dart
import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';

abstract class CollegeHallsRepo {
  Future<Either<ServerFailure, List<CollegeHall>>> fetchAllHalls();
  Future<Either<ServerFailure, List<CollegeHall>>>
  getHallsByPrimaryFacultyIdAsync({required int facultyId});
  Future<Either<ServerFailure, List<CollegeHall>>>
  getAssignHallsForFacultyIdAsync({required int facultyId});

  Future<Either<ServerFailure, List<CollegeHall>>>
  fetchHallsByCollegeWithFilters({required Map<String, dynamic> queryParams});

  // ✅ إضافة method للبحث
  Future<Either<ServerFailure, List<CollegeHall>>> searchHalls({
    required String name,
    required int facultyId, // ✅ عشان نفلتر النتائج حسب الكلية
  });
  Future<Either<ServerFailure, CollegeHall>> createHall({
    required String number,
    required int capacityOfStudy,
    required int hallTypeId,
    required int primaryFacultyId,
  });
  Future<Either<ServerFailure, CollegeHall>> updateHall({
    required int id,
    required String number,
    required int capacityOfStudy,
    required int hallTypeId,
    required int primaryFacultyId,
  });
  Future<Either<ServerFailure, void>> deleteHall({required int id});
}
