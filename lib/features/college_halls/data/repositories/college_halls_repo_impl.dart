import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/helper/base_repo.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/college_halls/data/repositories/college_halls_repo.dart';

class CollegeHallsRepoImpl extends BaseRepo implements CollegeHallsRepo {
  final ApiService apiService;

  CollegeHallsRepoImpl({required this.apiService});

  @override
  Future<Either<ServerFailure, List<CollegeHall>>>
  getHallsByCollegeWithFilters({required Map<String, dynamic> queryParams}) {
    return safeCall<List<CollegeHall>>(() async {
      final cleanParams = Map<String, dynamic>.from(queryParams)
        ..removeWhere((key, value) => value == null);

      final response = await apiService.get(
        'api/Halls/GetFilteredHalls',
        queryParameters: cleanParams,
      );

      if (response is List) {
        return response
            .map((hallJson) => CollegeHall.fromJson(hallJson))
            .toList();
      } else if (response is Map<String, dynamic>) {
        if (response.containsKey('statusCode') &&
            response['statusCode'] == 401) {
          throw Exception('Unauthorized: ${response['error']}');
        }
        return [CollegeHall.fromJson(response)];
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }
    });
  }

  @override
  Future<Either<ServerFailure, List<CollegeHall>>> searchHalls({
    required String name,
    required int facultyId,
    bool isPrimary = true,
  }) {
    return safeCall<List<CollegeHall>>(() async {
      final queryParams = {
        'Name': name,
        'FacultyId': facultyId,
        'Primary': isPrimary,
      };

      final response = await apiService.get(
        'api/Halls/GetFilteredHalls',
        queryParameters: queryParams,
      );

      if (response is List) {
        return response
            .map((hallJson) => CollegeHall.fromJson(hallJson))
            .toList();
      } else if (response is Map<String, dynamic>) {
        if (response.containsKey('statusCode') &&
            response['statusCode'] == 401) {
          throw Exception('Unauthorized: ${response['error']}');
        }
        return [CollegeHall.fromJson(response)];
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }
    });
  }

  @override
  Future<Either<ServerFailure, CollegeHall>> createHall({
    required String number,
    required int capacityOfStudy,
    required int hallTypeId,
    required int primaryFacultyId,
  }) {
    return safeCall<CollegeHall>(() async {
      final response = await apiService.post(
        'api/Halls/CreateHall',
        data: {
          'number': number,
          'capacityOfStudy': capacityOfStudy,
          'hallTypeId': hallTypeId,
          'primaryFacultyId': primaryFacultyId,
        },
      );

      if (response is Map<String, dynamic>) {
        return CollegeHall.fromJson(response);
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }
    });
  }

  @override
  Future<Either<ServerFailure, CollegeHall>> updateHall({
    required int id,
    required String number,
    required int capacityOfStudy,
    required int hallTypeId,
    required int primaryFacultyId,
  }) {
    return safeCall<CollegeHall>(() async {
      final response = await apiService.put(
        'api/Halls/UpdateHall',
        data: {
          'id': id,
          'number': number,
          'capacityOfStudy': capacityOfStudy,
          'hallTypeId': hallTypeId,
          'primaryFacultyId': primaryFacultyId,
        },
      );

      if (response is Map<String, dynamic>) {
        return CollegeHall.fromJson(response);
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }
    });
  }

  @override
  Future<Either<ServerFailure, List<CollegeHall>>>
  getAssignHallsForFacultyIdAsync({required int facultyId}) {
    return safeCall<List<CollegeHall>>(() async {
      final response = await apiService.get(
        'api/Halls/GetAssignHallsForFacultyIdAsync',
        queryParameters: {'facultyId': facultyId},
      );

      if (response is List) {
        return response
            .map((hallJson) => CollegeHall.fromJson(hallJson))
            .toList();
      } else if (response is Map<String, dynamic>) {
        if (response.containsKey('statusCode') &&
            response['statusCode'] == 401) {
          throw Exception('Unauthorized: ${response['error']}');
        }
        return [CollegeHall.fromJson(response)];
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }
    });
  }

  @override
  Future<Either<ServerFailure, List<CollegeHall>>>
  getHallsByPrimaryFacultyIdAsync({required int facultyId}) {
    return safeCall<List<CollegeHall>>(() async {
      final response = await apiService.get(
        'api/Halls/GetHallsByPrimaryFacultyIdAsync',
        queryParameters: {'facultyId': facultyId},
      );

      if (response is List) {
        return response
            .map((hallJson) => CollegeHall.fromJson(hallJson))
            .toList();
      } else if (response is Map<String, dynamic>) {
        if (response.containsKey('statusCode') &&
            response['statusCode'] == 401) {
          throw Exception('Unauthorized: ${response['error']}');
        }
        return [CollegeHall.fromJson(response)];
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }
    });
  }

  @override
  Future<Either<ServerFailure, void>> deleteHall({required int id}) {
    return safeCall<void>(() async {
      await apiService.delete('api/Halls/DeleteHall/$id');
    });
  }

  @override
  Future<Either<ServerFailure, List<CollegeHall>>> getAllHalls() {
    return safeCall<List<CollegeHall>>(() async {
      final response = await apiService.get('api/Halls/GetAllHalls');
      
      if (response is List) {
        return response
            .map((hallJson) => CollegeHall.fromJson(hallJson))
            .toList();
      } else if (response is Map<String, dynamic>) {
        return [CollegeHall.fromJson(response)];
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }
    });
  }
}