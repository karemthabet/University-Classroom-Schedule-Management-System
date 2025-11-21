
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/all_faculties/data/models/all_faculties_model/all_faculties_model.dart';
import 'package:whatsapp/features/all_faculties/data/repositories/all_faculties_repo.dart';

part 'all_faculties_state.dart';

class AllFacultiesCubit extends Cubit<AllFacultiesState> {
  AllFacultiesCubit(this.allFacultiesRepo) : super(AllFacultiesInitial());
  final AllFacultiesRepo allFacultiesRepo;
  Future<void> fetchAllFaculties() async {
    emit(AllFacultiesStateLoading());
    final result = await allFacultiesRepo.fetchAllFaculties();
    result.fold(
      (failure) => emit(AllFacultiesStateFailure(failure.errMessage)),
      (faculties) => emit(AllFacultiesStateSuccess(faculties)),
    );
  }
}
