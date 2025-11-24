import 'package:whatsapp/features/dashboard/data/models/building_occupancy_model.dart';
import 'package:whatsapp/features/dashboard/data/models/dashboard_data_model.dart';
import 'package:whatsapp/features/dashboard/data/models/hall_time_occupancy_model.dart';

abstract class DashboardState {}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final DashboardDataModel dashboardData;
  final List<BuildingOccupancyModel> buildingOccupancy;
  final int selectedDayId;
  final bool isLoadingBuildings;

  DashboardLoaded({
    required this.dashboardData,
    required this.buildingOccupancy,
    this.selectedDayId = 3, // Default to Monday
    this.isLoadingBuildings = false,
  });

  DashboardLoaded copyWith({
    DashboardDataModel? dashboardData,
    List<BuildingOccupancyModel>? buildingOccupancy,
    int? selectedDayId,
    bool? isLoadingBuildings,
  }) {
    return DashboardLoaded(
      dashboardData: dashboardData ?? this.dashboardData,
      buildingOccupancy: buildingOccupancy ?? this.buildingOccupancy,
      selectedDayId: selectedDayId ?? this.selectedDayId,
      isLoadingBuildings: isLoadingBuildings ?? this.isLoadingBuildings,
    );
  }
}

class DashboardError extends DashboardState {
  final String message;

  DashboardError(this.message);
}

// Building Occupancy Time States
class BuildingOccupancyTimeState {}

class BuildingOccupancyTimeInitial extends BuildingOccupancyTimeState {}

class BuildingOccupancyTimeLoading extends BuildingOccupancyTimeState {}

class BuildingOccupancyTimeLoaded extends BuildingOccupancyTimeState {
  final List<HallTimeOccupancyModel> hallTimeOccupancy;
  final String buildingName;

  BuildingOccupancyTimeLoaded({
    required this.hallTimeOccupancy,
    required this.buildingName,
  });
}

class BuildingOccupancyTimeError extends BuildingOccupancyTimeState {
  final String message;

  BuildingOccupancyTimeError(this.message);
}
