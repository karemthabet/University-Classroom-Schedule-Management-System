import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/helper/base_repo.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/features/all_faculties/data/models/all_faculties_model/all_faculties_model.dart';
import 'package:whatsapp/features/all_faculties/data/repositories/all_faculties_repo.dart';

class AllFacultiesRepoImpl extends BaseRepo implements AllFacultiesRepo {
  final ApiService apiService;
  AllFacultiesRepoImpl({required this.apiService});

  @override
  Future<Either<ServerFailure, List<AllFacultiesModel>>>
  fetchAllFaculties() async {
    return safeCall<List<AllFacultiesModel>>(() async {
      final response = await apiService.get('api/Faculty/GetAllFaculties');

      List<dynamic> facultiesData;

      // Handle different response structures
      if (response is List) {
        facultiesData = response;
      } else if (response is Map<String, dynamic>) {
        // Check if it's an error response
        if (response.containsKey('statusCode') &&
            response['statusCode'] == 401) {
          throw Exception('Unauthorized: ${response['error']}');
        }

        if (response.containsKey('data')) {
          facultiesData = response['data'] as List<dynamic>;
        } else if (response.containsKey('faculties')) {
          facultiesData = response['faculties'] as List<dynamic>;
        } else {
          // Try to find any List property
          final listProperty = response.values.firstWhere(
            (value) => value is List,
            orElse: () => throw Exception('No List found in response'),
          );
          facultiesData = listProperty as List<dynamic>;
        }
      } else {
        throw Exception('Unexpected response type: ${response.runtimeType}');
      }

      final List<AllFacultiesModel> faculties = facultiesData
          .map<AllFacultiesModel>((data) {
            return AllFacultiesModel.fromJson(data as Map<String, dynamic>);
          })
          .toList();

      return faculties;
    });
  }
}
