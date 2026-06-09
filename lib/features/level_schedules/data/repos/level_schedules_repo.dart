import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import '../models/level_reservation_model.dart';

abstract class LevelSchedulesRepo {
  Future<Either<Failure, List<LevelReservationModel>>> getReservationsByFacultyId(int facultyId);
  Future<Either<Failure, List<LevelReservationModel>>> getReservationsByLevelId(int levelId);
  Future<Either<Failure, List<LevelReservationModel>>> getMidtermSchedules();
  Future<Either<Failure, List<LevelReservationModel>>> getFinalSchedules();
  Future<Either<Failure, List<LevelReservationModel>>> getMidtermSchedulesByFacultyId(int facultyId);
  Future<Either<Failure, List<LevelReservationModel>>> getFinalSchedulesByFacultyId(int facultyId);
  Future<Either<Failure, bool>> deleteAllReservationsForLevel(int levelId);
  Future<Either<Failure, bool>> deleteAllFacultyReservations();
  Future<Either<Failure, bool>> deleteExamSchedulesByType(int examType);
}
