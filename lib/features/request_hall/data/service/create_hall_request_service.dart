import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_type_model.dart';
import 'package:whatsapp/features/request_hall/data/models/day_model.dart';
import 'package:whatsapp/features/request_hall/data/models/time_slot_model.dart';
import 'package:whatsapp/features/request_hall/data/models/hall_request_model.dart';

class CreateHallRequestService {
  final ApiService _apiService;


  CreateHallRequestService(this._apiService);

  Future<List<HallTypeModel>> getAllTypes() async {
    final token = await SecureStorageService.getAccessToken();
    try {
      final response = await _apiService.get(
        'api/Types/GetAllTypes',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response is List) {
        return response.map((json) => HallTypeModel.fromJson(json)).toList();
      } else {
        throw Exception('Invalid response format for hall types');
      }
    } catch (e) {
      throw Exception('Error fetching hall types: $e');
    }
  }

  Future<List<DayModel>> getAllDays() async {
    final token = await SecureStorageService.getAccessToken();

    try {
      final response = await _apiService.get(
        'api/Days/GetAllDays',
        headers: {'Authorization': 'Bearer $token'},
        
      );

      if (response is List) {
        return response.map((json) => DayModel.fromJson(json)).toList();
      } else {
        throw Exception('Invalid response format for days');
      }
    } catch (e) {
      throw Exception('Error fetching days: $e');
    }
  }

  Future<List<TimeSlotModel>> getAllSlots() async {
   final token = await SecureStorageService.getAccessToken();
    try {
      final response = await _apiService.get(
        'api/Slots/GetAllSlots',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response is List) {
        return response.map((json) => TimeSlotModel.fromJson(json)).toList();
      } else {
        throw Exception('Invalid response format for time slots');
      }
    } catch (e) {
      throw Exception('Error fetching time slots: $e');
    }
  }

  Future<bool> createHallRequest(HallRequestModel request) async {
      final token = await SecureStorageService.getAccessToken();

    try {
      await _apiService.post(
        'api/Requests/CreateRequest',
        data: request.toJson(),
        headers: {'Authorization': 'Bearer $token'},
      );
      
      return true;
    } catch (e) {
      throw Exception('Error creating request: $e');
    }
  }
}