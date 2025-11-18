import 'package:dartz/dartz.dart';
import 'package:whatsapp/core/errors/server_failure.dart';
import 'package:whatsapp/features/all_faculties/data/models/all_faculties_model/all_faculties_model.dart';

abstract class AllFacultiesRepo {
  Future<Either<ServerFailure, List<AllFacultiesModel>>> fetchAllFaculties();
}
