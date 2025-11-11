class ApiBase {
  static const String user = 'http://systememps.runasp.net/api/';
}

class ApiPaths {
  // Auth
  static const String login = 'Identity/Login';
  static const String createAccount = 'Identity/CreateUser';
}

class ApiEndpoints {
  // Auth
  static String get login => '${ApiBase.user}${ApiPaths.login}';
  static String get createAccount => '${ApiBase.user}${ApiPaths.createAccount}';
}

class ApiCodes {
  static const int success = 200;
}
