import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/features/all_faculties/data/models/all_faculties_model/all_faculties_model.dart';
import 'package:whatsapp/features/all_faculties/data/repositories/all_faculties_repo.dart';

class AllFacultiesRepoImpl implements AllFacultiesRepo {
  final ApiService apiService;
  AllFacultiesRepoImpl({required this.apiService});
  @override
  Future<Either<ServerFailure, List<AllFacultiesModel>>> fetchAllFaculties() async {
    try {
      final response = await apiService.get('api/Faculty/GetAllFaculties');
      final List<AllFacultiesModel> faculties = (response.data as List)
          .map((e) => AllFacultiesModel.fromJson(e))
          .toList();
      return Right(faculties);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioException(e));
      }
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

}
