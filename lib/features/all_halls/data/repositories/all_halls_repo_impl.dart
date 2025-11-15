import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/features/all_halls/data/models/all_halls_model.dart';
import 'package:whatsapp/features/all_halls/data/repositories/all_halls_repo.dart';

class AllHallsRepoImpl implements AllHallsRepo {
  final ApiService apiService;

  AllHallsRepoImpl({required this.apiService});

  @override
  Future<Either<ServerFailure, AllHallsModel>> getAllHalls({
    String? searchQuery,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {};
      if (searchQuery != null && searchQuery.isNotEmpty) {
        queryParams['search'] = searchQuery;
      }

      final response = await apiService.get(
        'api/Faculty/GetAllHalls',
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final allHalls = AllHallsModel.fromJson(response);
      return Right(allHalls);
    } on DioException catch (dioException) {
      return Left(ServerFailure.fromDioException(dioException));
    } catch (e) {
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }
}
