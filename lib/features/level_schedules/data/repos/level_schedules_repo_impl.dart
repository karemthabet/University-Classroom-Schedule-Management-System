import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import '../models/level_reservation_model.dart';
import 'level_schedules_repo.dart';

class LevelSchedulesRepoImpl implements LevelSchedulesRepo {
  final ApiService apiService;

  LevelSchedulesRepoImpl({required this.apiService});

  @override
  Future<Either<Failure, List<LevelReservationModel>>> getReservationsByFacultyId(int facultyId) async {
    try {
      final response = await apiService.get(
        ApiPaths.getReservationsByFacultyId,
        queryParameters: {'facultyId': facultyId},
      );
      final List<LevelReservationModel> reservations = (response as List)
          .map((e) => LevelReservationModel.fromJson(e))
          .toList();
      return Right(reservations);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<LevelReservationModel>>> getReservationsByLevelId(int levelId) async {
    try {
      final response = await apiService.get(
        ApiPaths.getReservationsByLevelId,
        queryParameters: {'levelId': levelId},
      );
      final List<LevelReservationModel> reservations = (response as List)
          .map((e) => LevelReservationModel.fromJson(e))
          .toList();
      return Right(reservations);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }
}
