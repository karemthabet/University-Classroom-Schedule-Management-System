import 'package:whatsapp/features/dashboard/data/models/building_occupancy_model.dart';
import 'package:whatsapp/features/dashboard/data/models/dashboard_data_model.dart';
import 'package:whatsapp/features/dashboard/data/models/hall_time_occupancy_model.dart';

abstract class DashboardRepository {
  Future<DashboardDataModel> getDashboardData();
  Future<List<BuildingOccupancyModel>> getBuildingOccupancy(int dayId);
  Future<List<HallTimeOccupancyModel>> getBuildingOccupancyTime(
    String buildingName,
  );
}
