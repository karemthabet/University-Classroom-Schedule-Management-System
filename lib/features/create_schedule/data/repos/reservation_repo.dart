import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';

abstract class ReservationRepo {
  Future<Either<Failure, List<TimeSlotModel>>> getSlots();
  Future<Either<Failure, void>> createReservation({
    required int hallId,
    required int dayId,
    required int startTimeSlotId,
    required int slotCount,
    required int reservationType,
    int? courseId,
    int? instructorId,
    int? levelId,
    List<int>? groupIds,
    List<int>? departmentIds,
    int? numberOfStudents,
  });

  Future<Either<Failure, void>> createExamSchedule({
    required int courseId,
    required int levelId,
    required int examType,
    required String examDate,
    required String dayName,
    required String startTime,
    required String endTime,
    required int registeredStudentsCount,
    required List<int> hallIds,
  });
}
