import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import 'package:intl/intl.dart';
import '../models/exam_schedule_model.dart';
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
      if (response is List) {
        final List<LevelReservationModel> reservations = response
            .map((e) => LevelReservationModel.fromJson(e))
            .toList();
        return Right(reservations);
      }
      return const Right([]);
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
      if (response is List) {
        final List<LevelReservationModel> reservations = response
            .map((e) => LevelReservationModel.fromJson(e))
            .toList();
        return Right(reservations);
      }
      return const Right([]);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<LevelReservationModel>>> getMidtermSchedules() async {
    try {
      final response = await apiService.get('api/ExamSchedules/GetMidExamSchedule');
      if (response is List) {
        final List<LevelReservationModel> reservations = response
            .map((e) => _mapExamToReservation(ExamScheduleModel.fromJson(e)))
            .toList();
        return Right(reservations);
      }
      return const Right([]);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<LevelReservationModel>>> getMidtermSchedulesByFacultyId(int facultyId) async {
    try {
      final response = await apiService.get('api/ExamSchedules/GetMidExamSchedule', queryParameters: {'facultyId': facultyId});
      if (response is List) {
        final List<LevelReservationModel> reservations = response
            .map((e) => _mapExamToReservation(ExamScheduleModel.fromJson(e)))
            .toList();
        return Right(reservations);
      }
      return const Right([]);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<LevelReservationModel>>> getFinalSchedules() async {
    try {
      final response = await apiService.get('api/ExamSchedules/GetFinalExamSchedule');
      if (response is List) {
        final List<LevelReservationModel> reservations = response
            .map((e) => _mapExamToReservation(ExamScheduleModel.fromJson(e)))
            .toList();
        return Right(reservations);
      }
      return const Right([]);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<LevelReservationModel>>> getFinalSchedulesByFacultyId(int facultyId) async {
    try {
      final response = await apiService.get('api/ExamSchedules/GetFinalExamSchedule', queryParameters: {'facultyId': facultyId});
      if (response is List) {
        final List<LevelReservationModel> reservations = response
            .map((e) => _mapExamToReservation(ExamScheduleModel.fromJson(e)))
            .toList();
        return Right(reservations);
      }
      return const Right([]);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteAllReservationsForLevel(int levelId) async {
    try {
      await apiService.delete(
        'api/Reservation/DeleteAllReservationsForSpecificFacultyAndLevel?levelId=$levelId&confirm=true',
      );
      return const Right(true);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteAllFacultyReservations() async {
    try {
      await apiService.delete(
        'api/Reservation/DeleteAllReservations?confirm=true',
      );
      return const Right(true);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteExamSchedulesByType(int examType) async {
    try {
      await apiService.delete(
        'api/ExamSchedules/DeleteExamSchedulesByType?examType=$examType',
      );
      return const Right(true);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  LevelReservationModel _mapExamToReservation(ExamScheduleModel exam) {
    // Map day name to ID
    int dayId = 1;
    final dayLower = exam.dayName.toLowerCase();
    if (dayLower.contains('sat')) dayId = 1;
    else if (dayLower.contains('sun')) dayId = 2;
    else if (dayLower.contains('mon')) dayId = 3;
    else if (dayLower.contains('tue')) dayId = 4;
    else if (dayLower.contains('wed')) dayId = 5;
    else if (dayLower.contains('thu')) dayId = 6;

    // Format customDate for UI expectation: "Day DD/MM/YYYY"
    final dateFormatted = DateFormat('dd/MM/yyyy').format(exam.examDate);
    final customDate = '${exam.dayName} $dateFormatted';

    // Map startTime to startTimeSlotId for Midterm table grid positioning
    int? startTimeSlotId;
    final String time = exam.startTime.substring(0, 5); // HH:mm
    if (time == "09:00") startTimeSlotId = 1;
    else if (time == "10:25") startTimeSlotId = 2;
    else if (time == "11:50") startTimeSlotId = 3;
    else if (time == "01:15" || time == "13:15") startTimeSlotId = 4;
    else if (time == "02:40" || time == "14:40") startTimeSlotId = 5;

    return LevelReservationModel(
      id: exam.id,
      userId: exam.userName,
      userName: exam.userName,
      hallId: exam.halls.isNotEmpty ? exam.halls.first.hallId : 0,
      hallName: exam.halls.map((h) => h.hallName).join(', '),
      dayId: dayId,
      dayName: exam.dayName,
      timeSlots: [],
      slotCount: 1,
      startTimeSlotId: startTimeSlotId,
      status: 1,
      reservationType: exam.examType == 0 ? 3 : 4, // 0:Mid(3), 1:Final(4)
      departmentNames: [],
      departmentIds: [],
      instName: exam.userName,
      subjectName: exam.courseName,
      levelId: exam.levelId,
      levelName: exam.levelName,
      groupIds: [],
      groupNames: ['General'],
      customDate: customDate,
      customStartTime: _formatTime12h(exam.startTime),
      customEndTime: _formatTime12h(exam.endTime),
      registeredStudentsCount: exam.registeredStudentsCount,
    );
  }

  String _formatTime12h(String timeStr) {
    try {
      // Assuming format is HH:mm:ss or HH:mm
      final parts = timeStr.split(':');
      if (parts.length < 2) return timeStr;
      
      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1]);
      
      String period = hour >= 12 ? 'م' : 'ص';
      hour = hour % 12;
      if (hour == 0) hour = 12;
      
      final String minuteStr = minute.toString().padLeft(2, '0');
      return '$hour:$minuteStr $period';
    } catch (e) {
      return timeStr;
    }
  }
}
