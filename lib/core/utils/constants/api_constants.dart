class ApiBase {
  static const String baseURL = 'https://hallsmanagmentsystem.runasp.net/';
}

class ApiPaths {
  // Auth
  static const String login = 'api/Identity/Login';
  static const String createAccount = 'api/Identity/CreateUser';

  // Dashboard
  static const String getDashboardData = 'api/Dashboard/GetDashboardData';
  static const String buildingOccupancy = 'api/Dashboard/BuildingOccupancy';
  static const String buildingOccupancyTime =
      'api/Dashboard/BuildingOccupancyTime';
  
  // Levels
  static const String createLevel = 'api/Levels/Create';
  static const String deleteLevel = 'api/Levels/Delete';
  static const String updateLevel = 'api/Levels/Update';
  static const String getLevelsByFacultyId = 'api/Levels/GetByFacultyId';
}

class ApiEndpoints {
  // Auth
  static String get login => '${ApiBase.baseURL}${ApiPaths.login}';
  static String get createAccount =>
      '${ApiBase.baseURL}${ApiPaths.createAccount}';

  // Dashboard
  static String get getDashboardData =>
      '${ApiBase.baseURL}${ApiPaths.getDashboardData}';
  static String get buildingOccupancy =>
      '${ApiBase.baseURL}${ApiPaths.buildingOccupancy}';
  static String get buildingOccupancyTime =>
      '${ApiBase.baseURL}${ApiPaths.buildingOccupancyTime}';

  // Levels
  static String get createLevel => '${ApiBase.baseURL}${ApiPaths.createLevel}';
  static String get deleteLevel => '${ApiBase.baseURL}${ApiPaths.deleteLevel}';
  static String get updateLevel => '${ApiBase.baseURL}${ApiPaths.updateLevel}';
  static String get getLevelsByFacultyId => '${ApiBase.baseURL}${ApiPaths.getLevelsByFacultyId}';
}

class ApiCodes {
  static const int success = 200;
}
