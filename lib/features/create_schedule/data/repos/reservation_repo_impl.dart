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
    int? courseId,
    int? instructorId,
    int? levelId,
    List<int>? groupIds,
    List<int>? departmentIds,
    int? numberOfStudents,
  }) async {
    try {
      await apiService.post(
        ApiPaths.createReservation,
        data: buildRequest(
          hallId: hallId,
          dayId: dayId,
          startTimeSlotId: startTimeSlotId,
          slotCount: slotCount,
          reservationType: reservationType,
          courseId: courseId,
          instructorId: instructorId,
          levelId: levelId,
          groupIds: groupIds,
          departmentIds: departmentIds,
          numberOfStudents: numberOfStudents,
        ),
      );
      return const Right(null);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }

  Map<String, dynamic> buildRequest({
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
  }) {
    final data = <String, dynamic>{
      if (hallId > 0) 'hallId': hallId,
      if (dayId > 0) 'dayId': dayId,
      if (startTimeSlotId > 0) 'startTimeSlotId': startTimeSlotId,
      if (slotCount > 0) 'slotCount': slotCount,
      'reservationType': reservationType,
    };

    void addInt(String key, int? value) {
      if (value != null && value > 0) data[key] = value;
    }

    void addIntAsString(String key, int? value) {
      if (value != null && value > 0) data[key] = value.toString();
    }

    void addList(String key, List<int>? value) {
      final ids = value?.where((id) => id > 0).toList();
      if (ids != null && ids.isNotEmpty) data[key] = ids;
    }

    switch (reservationType) {
      case 0:
      case 1:
        addInt('courseId', courseId);
        addInt('instructorId', instructorId);
        addInt('levelId', levelId);
        addList('groupIds', groupIds);
        addList('departmentIds', departmentIds);
        addIntAsString('numberOfStudents', numberOfStudents);
        break;
      case 2:
      case 4:
        addInt('instructorId', instructorId);
        addList('departmentIds', departmentIds);
        break;
      case 3:
      case 5:
      case 6:
        break;
    }

    return data;
  }

  @override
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
  }) async {
    try {
      await apiService.post(
        'api/ExamSchedules/CreateExamSchedule',
        data: {
          'courseId': courseId,
          'levelId': levelId,
          'examType': examType,
          'examDate': examDate,
          'dayName': dayName,
          'startTime': startTime,
          'endTime': endTime,
          'registeredStudentsCount': registeredStudentsCount,
          'hallIds': hallIds,
        },
      );
      return const Right(null);
    } catch (e) {
      if (e is Failure) return Left(e);
      return Left(ServerFailure(errMessage: e.toString()));
    }
  }
}
