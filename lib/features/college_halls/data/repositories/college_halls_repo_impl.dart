import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/custom_exception.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/helper/base_repo.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';
import 'package:whatsapp/features/college_halls/data/repositories/college_halls_repo.dart';
import 'package:whatsapp/features/faculty_admin/data/models/update_hall.dart';
import 'package:whatsapp/features/college_halls/data/models/paginated_halls_response.dart';

class CollegeHallsRepoImpl extends BaseRepo implements CollegeHallsRepo {
  final ApiService apiService;

  CollegeHallsRepoImpl({required this.apiService});

  @override
  Future<Either<ServerFailure, PaginatedHallsResponse>> getAllHalls({
    required int pageNumber,
    required int pageSize,
  }) {
    return safeCall<PaginatedHallsResponse>(() async {
      final response = await apiService.get(
        'api/Halls/GetAllHalls',
        queryParameters: {'PageNumber': pageNumber, 'PageSize': pageSize},
      );

      if (response is Map<String, dynamic>) {
        return PaginatedHallsResponse.fromJson(response);
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }
    });
  }

  @override
  Future<Either<ServerFailure, PaginatedHallsResponse>>
  getHallsByPrimaryFacultyIdAsync({
    required int facultyId,
    required int pageNumber,
    required int pageSize,
  }) {
    return safeCall<PaginatedHallsResponse>(() async {
      try {
        final response = await apiService.get(
          'api/Halls/GetHallsByPrimaryFacultyIdwithPaginationAsync',
          queryParameters: {
            'facultyId': facultyId,
            'PageNumber': pageNumber,
            'PageSize': pageSize,
          },
        );

        if (response is Map<String, dynamic>) {
          return PaginatedHallsResponse.fromJson(response);
        } else {
          throw Exception('Unexpected response type: ${response.runtimeType}');
        }
      } on CustomException catch (e) {
        if (e.statusCode == 404) {
          return PaginatedHallsResponse(
            items: [],
            pageNumber: pageNumber,
            pageSize: pageSize,
            totalCount: 0,
            totalPages: 0,
            hasPreviousPage: false,
            hasNextPage: false,
          );
        }
        rethrow;
      }
    });
  }

  @override
  Future<Either<ServerFailure, List<CollegeHall>>>
  getAssignHallsForFacultyIdAsync({required int facultyId}) {
    return safeCall<List<CollegeHall>>(() async {
      try {
        final response = await apiService.get(
          'api/Halls/GetAssignHallsForFacultyIdAsync',
          queryParameters: {'facultyId': facultyId},
        );

        if (response is List) {
          if (response.isEmpty) {
            return [];
          }
          return response
              .map((hallJson) => CollegeHall.fromJson(hallJson))
              .toList();
        } else if (response is Map<String, dynamic>) {
          if (response.containsKey('statusCode') &&
              response['statusCode'] == 401) {
            throw Exception('Unauthorized: ${response['error']}');
          }
          if (response.containsKey('items') && response['items'] is List) {
            final items = response['items'] as List;
            return items
                .map((hallJson) => CollegeHall.fromJson(hallJson))
                .toList();
          }
          return [CollegeHall.fromJson(response)];
        } else {
          return [];
        }
      } on CustomException catch (e) {
        if (e.statusCode == 404) {
          return [];
        }
        rethrow;
      }
    });
  }

  @override
  Future<Either<ServerFailure, PaginatedHallsResponse>>
  getHallsByCollegeWithFilters({
    required Map<String, dynamic> queryParams,
    required int pageNumber,
    required int pageSize,
  }) {
    return safeCall<PaginatedHallsResponse>(() async {
      try {
        final cleanParams = Map<String, dynamic>.from(queryParams)
          ..removeWhere((key, value) => value == null)
          ..addAll({'PageNumber': pageNumber, 'PageSize': pageSize});

        final response = await apiService.get(
          'api/Halls/GetFilteredHallswithPagination',
          queryParameters: cleanParams,
        );

        if (response is Map<String, dynamic>) {
          return PaginatedHallsResponse.fromJson(response);
        } else {
          throw Exception('Unexpected response type: ${response.runtimeType}');
        }
      } on CustomException catch (e) {
        if (e.statusCode == 404) {
          return PaginatedHallsResponse(
            items: [],
            pageNumber: pageNumber,
            pageSize: pageSize,
            totalCount: 0,
            totalPages: 0,
            hasPreviousPage: false,
            hasNextPage: false,
          );
        }
        rethrow;
      }
    });
  }

  @override
  Future<Either<ServerFailure, List<CollegeHall>>> searchHalls({
    required String name,
    bool? isPrimary,
    int? facultyId,
  }) {
    return safeCall<List<CollegeHall>>(() async {
      try {
        final queryParams = <String, dynamic>{'name': name};
        if (isPrimary != null) {
          queryParams['Primary'] = isPrimary;
        }
        if (facultyId != null) {
          queryParams['facultyId'] = facultyId;
        }

        final response = await apiService.get(
          'api/Halls/SearchHalls',
          queryParameters: queryParams,
        );

        if (response is List) {
          if (response.isEmpty) {
            return [];
          }
          return response
              .map((hallJson) => CollegeHall.fromJson(hallJson))
              .toList();
        } else if (response is Map<String, dynamic>) {
          if (response.containsKey('statusCode') &&
              response['statusCode'] == 401) {
            throw Exception('Unauthorized: ${response['error']}');
          }
          if (response.containsKey('items') && response['items'] is List) {
            final items = response['items'] as List;
            return items
                .map((hallJson) => CollegeHall.fromJson(hallJson))
                .toList();
          }
          return [CollegeHall.fromJson(response)];
        } else {
          return [];
        }
      } on CustomException catch (e) {
        if (e.statusCode == 404) {
          return [];
        }
        rethrow;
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
    required UpdateHallModel updateHall,
  }) {
    return safeCall<CollegeHall>(() async {
      final response = await apiService.put(
        'api/Halls/UpdateHall?id=$id',
        data: updateHall.toJson(),
      );

      if (response is Map<String, dynamic>) {
        return CollegeHall.fromJson(response);
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }
    });
  }

  @override
  Future<Either<ServerFailure, List<CollegeHall>>> getAssignedHallsInExamMode() {
    return safeCall<List<CollegeHall>>(() async {
      final response = await apiService.get(
        'api/Halls/GetAssignedHallsInExamMode',
      );

      if (response is List) {
        return response
            .map((hallJson) => CollegeHall.fromJson(hallJson))
            .toList();
      } else {
        return [];
      }
    });
  }

  @override
  Future<Either<ServerFailure, void>> deleteHall({required int id}) {
    return safeCall<void>(() async {
      await apiService.delete('api/Halls/DeleteHall/$id');
    });
  }
}
