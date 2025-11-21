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
  fetchHallsByCollegeWithFilters({required Map<String, dynamic> queryParams}) {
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
  }) {
    return safeCall<List<CollegeHall>>(() async {
      final response = await apiService.get(
        'api/Halls/SearchHalls',
        queryParameters: {'name': name},
      );

      List<CollegeHall> halls = [];

      if (response is List) {
        halls =
            response.map((hallJson) => CollegeHall.fromJson(hallJson)).toList();
      } else if (response is Map<String, dynamic>) {
        if (response.containsKey('statusCode') &&
            response['statusCode'] == 401) {
          throw Exception('Unauthorized: ${response['error']}');
        }
        halls = [CollegeHall.fromJson(response)];
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }

      // ✅ فلترة النتائج حسب facultyId - تأكد من اسم الحقل الصحيح في model
      // لو الحقل اسمه faculty_id أو collegeId أو حاجة تانية، عدّلها هنا
      return halls.where((hall) {
        try {
          return hall.id == facultyId;
        } catch (e) {
          return true;
        }
      }).toList();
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

      List<CollegeHall> halls = [];

      if (response is List) {
        halls =
            response.map((hallJson) => CollegeHall.fromJson(hallJson)).toList();
      } else if (response is Map<String, dynamic>) {
        if (response.containsKey('statusCode') &&
            response['statusCode'] == 401) {
          throw Exception('Unauthorized: ${response['error']}');
        }
        halls = [CollegeHall.fromJson(response)];
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }

      return halls;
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

      List<CollegeHall> halls = [];

      if (response is List) {
        halls =
            response.map((hallJson) => CollegeHall.fromJson(hallJson)).toList();
      } else if (response is Map<String, dynamic>) {
        if (response.containsKey('statusCode') &&
            response['statusCode'] == 401) {
          throw Exception('Unauthorized: ${response['error']}');
        }
        halls = [CollegeHall.fromJson(response)];
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }

      return halls;
    });
  }

  @override
  Future<Either<ServerFailure, void>> deleteHall({required int id}) {
    return safeCall<void>(() async {
      //api/Halls/DeleteHall/382
      await apiService.delete('api/Halls/DeleteHall/$id');
    });
  }

  @override
  Future<Either<ServerFailure, List<CollegeHall>>> fetchAllHalls() {
    return safeCall<List<CollegeHall>>(() async {
      final response = await apiService.get('api/Halls/GetAllHalls');
      List<CollegeHall> halls = [];
      if (response is List) {
        halls =
            response.map((hallJson) => CollegeHall.fromJson(hallJson)).toList();
      } else if (response is Map<String, dynamic>) {
        halls = [CollegeHall.fromJson(response)];
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }
      return halls;
    });
  }
}
