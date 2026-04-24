import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'reservation_repo.dart';

class ReservationRepoImpl implements ReservationRepo {
  final ApiService apiService;

  ReservationRepoImpl({required this.apiService});

  @override
  Future<Either<Failure, List<TimeSlotModel>>> getSlots() async {
    try {
      final response = await apiService.get(ApiPaths.getAllSlots);
      final List<TimeSlotModel> slots = (response as List)
          .map((e) => TimeSlotModel.fromJson(e))
          .toList();
      return Right(slots);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  @override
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
  }) async {
    try {
      await apiService.post(
        ApiPaths.createReservation,
        data: {
          'hallId': hallId,
          'dayId': dayId,
          'startTimeSlotId': startTimeSlotId,
          'slotCount': slotCount,
          'reservationType': reservationType,
          'courseId': courseId,
          'instructorId': instructorId,
          'levelId': levelId,
          'groupIds': groupIds,
          'departmentIds': departmentIds,
        },
      );
      return const Right(null);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }
}
