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
}

class ApiCodes {
  static const int success = 200;
}
