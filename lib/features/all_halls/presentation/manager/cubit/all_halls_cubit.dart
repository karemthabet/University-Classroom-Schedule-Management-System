import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/all_halls/data/repositories/all_halls_repo.dart';
import 'package:whatsapp/features/all_halls/presentation/manager/cubit/all_halls_state.dart';

class AllHallsCubit extends Cubit<AllHallsState> {
  final AllHallsRepo allHallsRepo;

  AllHallsCubit(this.allHallsRepo) : super(AllHallsInitial());

  Future<void> fetchAllHalls({String? searchQuery}) async {
    emit(AllHallsLoading());
    try {
      final result = await allHallsRepo.getAllHalls(searchQuery: searchQuery);
      result.fold(
        (failure) {
          emit(AllHallsFailure(failure.errMessage));
        },
        (allHalls) {
          emit(AllHallsSuccess(allHalls));
        },
      );
    } catch (e) {
      emit(AllHallsFailure(e.toString()));
    }
  }
}
