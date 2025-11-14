class ApiBase {
  static const String baseURL = 'https://hallsmanagmentsystem.runasp.net/';
}

class ApiPaths {
  // Auth
  static const String login = 'api/Identity/Login';
  static const String createAccount = 'api/Identity/CreateUser';
}

class ApiEndpoints {
  // Auth
  static String get login => '${ApiBase.baseURL}${ApiPaths.login}';
  static String get createAccount =>
      '${ApiBase.baseURL}${ApiPaths.createAccount}';
}

class ApiCodes {
  static const int success = 200;
}
