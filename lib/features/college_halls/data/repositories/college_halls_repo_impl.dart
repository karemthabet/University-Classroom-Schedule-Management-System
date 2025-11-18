import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/helper/base_repo.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/college_halls/data/models/college_halls_model.dart';
import 'package:whatsapp/features/college_halls/data/repositories/college_halls_repo.dart';

class CollegeHallsRepoImpl extends BaseRepo implements CollegeHallsRepo {
  final ApiService apiService;
  
  CollegeHallsRepoImpl({required this.apiService});

  @override
  Future<Either<ServerFailure, CollegeHallsModel>> fetchCollegeHalls({
    required int facultyId,
    String? searchQuery,
    String? hallType,
    String? capacity,
    String? status,
  }) async {
    return safeCall<CollegeHallsModel>(() async {
      // Build query parameters
      final Map<String, dynamic> queryParams = {'id': facultyId};

      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryParams['search'] = searchQuery;
      }
      if (hallType != null && hallType.isNotEmpty && hallType != 'All Types') {
        queryParams['type'] = hallType;
      }
      if (capacity != null && capacity.isNotEmpty && capacity != 'All Capacity') {
        queryParams['capacity'] = capacity;
      }
      if (status != null && status.isNotEmpty && status != 'All State') {
        queryParams['status'] = status;
      }

      final response = await apiService.get(
        'api/Faculty/GetFacultyById',
        queryParameters: queryParams,
      );

      // Handle different response structures
      if (response is Map<String, dynamic>) {
        // Check if it's an error response
        if (response.containsKey('statusCode') && response['statusCode'] == 401) {
          throw Exception('Unauthorized: ${response['error']}');
        }
        return CollegeHallsModel.fromJson(response);
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }
    });
  }

  @override
  Future<Either<ServerFailure, CollegeHallsModel>> fetchCollegeHallsWithFilters({
    required Map<String, dynamic> queryParams,
  }) async {
    return safeCall<CollegeHallsModel>(() async {
      // Build query string
      final StringBuffer queryString = StringBuffer('?');
      
      queryParams.forEach((key, value) {
        if (value != null) {
          queryString.write('$key=$value&');
        }
      });

      // Remove trailing '&'
      String finalQuery = queryString.toString();
      if (finalQuery.endsWith('&')) {
        finalQuery = finalQuery.substring(0, finalQuery.length - 1);
      }

      print('🔍 Fetching halls with query: $finalQuery');

      final response = await apiService.get(
        'api/Halls/GetFilteredHalls$finalQuery',
      );

      if (response is Map<String, dynamic>) {
        if (response.containsKey('statusCode') && response['statusCode'] == 401) {
          throw Exception('Unauthorized: ${response['error']}');
        }
        return CollegeHallsModel.fromJson(response);
      } else if (response is List) {
        // If response is a list directly, wrap it in a CollegeHallsModel
        return CollegeHallsModel(
          id: queryParams['FacultyId'] as int?,
          name: 'Filtered Results',
          halls: response.map((json) => CollegeHall.fromJson(json)).toList(),
        );
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }
    });
  }
}