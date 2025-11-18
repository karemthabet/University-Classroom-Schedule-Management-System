import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/features/all_halls/data/models/all_halls_model.dart';

abstract class AllHallsRepo {
  Future<Either<ServerFailure, AllHallsModel>> getAllHalls({
    String? searchQuery,
  });
}
