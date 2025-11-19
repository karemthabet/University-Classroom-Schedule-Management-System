import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/helper/base_repo.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/college_halls/data/repositories/college_halls_repo.dart';

class CollegeHallsRepoImpl extends BaseRepo implements CollegeHallsRepo {
  final ApiService apiService;
  
  CollegeHallsRepoImpl({required this.apiService});

 // college_halls_repo_impl.dart
@override
Future<Either<ServerFailure, List<CollegeHall>>> fetchHallsByCollege({
  required int facultyId,
}) async {
  return safeCall<List<CollegeHall>>(() async {
    final response = await apiService.get(
      'api/Halls/GetHallsByFacultyId?facultyId=$facultyId',
    );

    if (response is List) {
      return response
          .map((hallJson) => CollegeHall.fromJson(hallJson))
          .toList();
    } else if (response is Map<String, dynamic>) {
      if (response.containsKey('statusCode') && response['statusCode'] == 401) {
        throw Exception('Unauthorized: ${response['error']}');
      }
      return [CollegeHall.fromJson(response)];
    } else {
      throw Exception('Unexpected response type: ${response.runtimeType}');
    }
  });
}

  @override
  Future<Either<ServerFailure, List<CollegeHall>>> fetchHallsByCollegeWithFilters({required int facultyId, required Map<String, dynamic> queryParams}) {
    return  safeCall<List<CollegeHall>>(() async {
      final response = await apiService.get(
        'api/Halls/GetHallsByFacultyId?facultyId=$facultyId',
      );
      
      if (response is List) {
        return response
            .map((hallJson) => CollegeHall.fromJson(hallJson))
            .toList();
      } else if (response is Map<String, dynamic>) {
        if (response.containsKey('statusCode') && response['statusCode'] == 401) {
          throw Exception('Unauthorized: ${response['error']}');
        }
        return [CollegeHall.fromJson(response)];
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }
    });
  }
}