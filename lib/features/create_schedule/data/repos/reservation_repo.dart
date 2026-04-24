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
    required int courseId,
    required int instructorId,
    required int levelId,
    required List<int> groupIds,
    required List<int> departmentIds,
  });
}
