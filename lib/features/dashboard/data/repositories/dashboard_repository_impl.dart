import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/utils/constants/api_constants.dart';
import 'package:whatsapp/features/dashboard/data/models/building_occupancy_model.dart';
import 'package:whatsapp/features/dashboard/data/models/dashboard_data_model.dart';
import 'package:whatsapp/features/dashboard/data/models/hall_time_occupancy_model.dart';
import 'package:whatsapp/features/dashboard/data/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final ApiService apiService;

  DashboardRepositoryImpl({required this.apiService});

  @override
  Future<DashboardDataModel> getDashboardData() async {
    try {
      final response = await apiService.get(
        ApiPaths.getDashboardData,
        withToken: true,
      );
      return DashboardDataModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<BuildingOccupancyModel>> getBuildingOccupancy(int dayId) async {
    try {
      final response = await apiService.get(
        ApiPaths.buildingOccupancy,
        queryParameters: {'dayId': dayId},
        withToken: true,
      );

      if (response is List) {
        return response
            .map((json) => BuildingOccupancyModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<HallTimeOccupancyModel>> getBuildingOccupancyTime(
    String buildingName,
  ) async {
    try {
      final response = await apiService.get(
        ApiPaths.buildingOccupancyTime,
        queryParameters: {'buildingName': buildingName},
        withToken: true,
      );

      if (response is List) {
        return response
            .map((json) => HallTimeOccupancyModel.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }
}
