import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/features/dashboard/data/repositories/dashboard_repository.dart';
import 'package:whatsapp/features/dashboard/presentation/cubit/dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final DashboardRepository repository;

  DashboardCubit({required this.repository}) : super(DashboardInitial());

  Future<void> loadDashboardData({int dayId = 3}) async {
    try {
      emit(DashboardLoading());

      // Load both dashboard data and building occupancy
      final dashboardData = await repository.getDashboardData();
      final buildingOccupancy = await repository.getBuildingOccupancy(dayId);

      emit(
        DashboardLoaded(
          dashboardData: dashboardData,
          buildingOccupancy: buildingOccupancy,
          selectedDayId: dayId,
        ),
      );
    } catch (e) {
      final errorMsg = _parseErrorMessage(e);
      emit(DashboardError(errorMsg));
    }
  }

  Future<void> changeDaySelection(int dayId) async {
    final currentState = state;
    if (currentState is DashboardLoaded) {
      try {
        // Emit loading state with current data
        emit(
          DashboardLoaded(
            dashboardData: currentState.dashboardData,
            buildingOccupancy: currentState.buildingOccupancy,
            selectedDayId: dayId,
            isLoadingBuildings: true,
          ),
        );

        // Fetch new building occupancy data
        final buildingOccupancy = await repository.getBuildingOccupancy(dayId);

        // Emit loaded state with new data
        emit(
          DashboardLoaded(
            dashboardData: currentState.dashboardData,
            buildingOccupancy: buildingOccupancy,
            selectedDayId: dayId,
            isLoadingBuildings: false,
          ),
        );
      } catch (e) {
        final errorMsg = _parseErrorMessage(e);
        // On error, restore previous state and store the error message
        emit(
          DashboardLoaded(
            dashboardData: currentState.dashboardData,
            buildingOccupancy: currentState.buildingOccupancy,
            selectedDayId: currentState.selectedDayId,
            isLoadingBuildings: false,
            buildingOccupancyError: errorMsg,
          ),
        );
      }
    }
  }

  /// Parses the error to return a user-friendly message.
  /// Server 500 errors often indicate a backend data/enum mismatch.
  String _parseErrorMessage(Object e) {
    final raw = e.toString();
    if (raw.contains('500') || raw.contains('Server error')) {
      return 'Error retrieving building occupancy data';
    }
    return raw;
  }
}
