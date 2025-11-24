import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/dashboard/data/repositories/dashboard_repository.dart';
import 'package:whatsapp/features/dashboard/presentation/cubit/dashboard_state.dart';

class BuildingOccupancyTimeCubit extends Cubit<BuildingOccupancyTimeState> {
  final DashboardRepository repository;

  BuildingOccupancyTimeCubit({required this.repository})
    : super(BuildingOccupancyTimeInitial());

  Future<void> loadBuildingOccupancyTime(String buildingName) async {
    try {
      emit(BuildingOccupancyTimeLoading());

      final hallTimeOccupancy = await repository.getBuildingOccupancyTime(
        buildingName,
      );

      emit(
        BuildingOccupancyTimeLoaded(
          hallTimeOccupancy: hallTimeOccupancy,
          buildingName: buildingName,
        ),
      );
    } catch (e) {
      emit(BuildingOccupancyTimeError(e.toString()));
    }
  }
}
