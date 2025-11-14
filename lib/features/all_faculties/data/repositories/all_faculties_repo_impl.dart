import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/features/all_faculties/data/models/all_faculties_model/all_faculties_model.dart';
import 'package:whatsapp/features/all_faculties/data/repositories/all_faculties_repo.dart';

class AllFacultiesRepoImpl implements AllFacultiesRepo {
  final ApiService apiService;
  AllFacultiesRepoImpl({required this.apiService});
  @override
  Future<Either<ServerFailure, List<AllFacultiesModel>>>
  fetchAllFaculties() async {
    try {
      final response = await apiService.get('api/Faculty/GetAllFaculties');

      // Log the response for debugging
      debugPrint('API Response: $response');
      debugPrint('Response Type: ${response.runtimeType}');

      List<dynamic> facultiesData;

      // Handle different response structures
      if (response is List) {
        // Direct array response
        facultiesData = response;
        debugPrint(
          'Response is direct List with ${facultiesData.length} items',
        );
      } else if (response is Map<String, dynamic>) {
        // Response wrapped in object
        debugPrint('Response is Map with keys: ${response.keys}');

        // Check if it's an error response
        if (response.containsKey('statusCode') &&
            response['statusCode'] == 401) {
          throw Exception('Unauthorized: ${response['error']}');
        }

        if (response.containsKey('data')) {
          facultiesData = response['data'] as List<dynamic>;
          debugPrint('Found data property with ${facultiesData.length} items');
        } else if (response.containsKey('faculties')) {
          facultiesData = response['faculties'] as List<dynamic>;
          debugPrint(
            'Found faculties property with ${facultiesData.length} items',
          );
        } else {
          // Try to find any List property
          final listProperty = response.values.firstWhere(
            (value) => value is List,
            orElse: () =>
                throw Exception('No List found in response: $response'),
          );
          facultiesData = listProperty as List<dynamic>;
          debugPrint('Found List property with ${facultiesData.length} items');
        }
      } else {
        throw Exception(
          'Unexpected response type: ${response.runtimeType}. Response: $response',
        );
      }

      final List<AllFacultiesModel> faculties = facultiesData
          .map<AllFacultiesModel>((e) {
            debugPrint('Processing faculty: $e');
            return AllFacultiesModel.fromJson(e as Map<String, dynamic>);
          })
          .toList();

      debugPrint('Successfully parsed ${faculties.length} faculties');
      return Right(faculties);
    } catch (e) {
      debugPrint('Error in fetchAllFaculties: $e');
      if (e is DioException) {
        return Left(ServerFailure.fromDioException(e));
      }
      return Left(
        ServerFailure(errMessage: 'Failed to fetch faculties: ${e.toString()}'),
      );
    }
  }
}
