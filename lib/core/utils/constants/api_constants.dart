class ApiBase {
  static const String baseURL = 'https://hall.o6uelearning.com/';

  /// Resolves a relative or absolute path against [baseURL].
  static String resolveUrl(String path) {
    final trimmed = path.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final cleanPath = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    return '$baseURL$cleanPath';
  }
}

class ApiPaths {
  // Auth
  static const String login = 'api/Identity/Login';
  static const String createAccount = 'api/Identity/CreateUser';

  // Users
  static const String getAllUsers = 'api/User/GetAllUsers';
  static const String updateUser = 'api/User/UpdateUser';
  static const String deleteUser = 'api/User/DeleteUser';
  static const String lockAccount = 'api/User/LockedAccount';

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
  static const String getCoursesByLevel = 'api/Courses/GetByLevel';
  static const String createCourse = 'api/Courses/CreateCourse';
  static const String updateCourse = 'api/Courses/UpdateCourse';
  static const String deleteCourse = 'api/Courses/DeleteCourse';
  static const String getGroupsByLevel = 'api/Groups/GetByLevel';
  static const String createGroup = 'api/Groups/CreateGroup';
  static const String updateGroup = 'api/Groups/UpdateGroup';
  static const String deleteGroup = 'api/Groups/DeleteGroup';
  static const String getInstructorsByFaculty = 'api/Instructors/GetByFaculty';
  static const String createInstructor = 'api/Instructors/Create';
  static const String updateInstructor = 'api/Instructors/Update';
  static const String deleteInstructor = 'api/Instructors/Delete';
  static const String getDepartmentsByFaculty = 'api/Departments/GetByFaculty';
  static const String createDepartment = 'api/Departments/CreateDepartment';
  static const String updateDepartment = 'api/Departments/UpdateDepartment';
  static const String deleteDepartment = 'api/Departments/DeleteDepartment';
  
  // Reservations & Slots
  static const String createReservation = 'api/Reservation/CreateReservation';
  static const String getAllSlots = 'api/Slots/GetAllSlots';
  static const String getReservationsByFacultyId = 'api/Reservation/GetReservationsByFacultyId';
  static const String getReservationsByLevelId = 'api/Reservation/GetReservationsByLevelId';
  static const String getAllGroupedByInstructor = 'api/Reservation/GetAllGroupedByInstructor';
  static const String getReservationsByInstructorId = 'api/Reservation/GetReservationsByInstructorId';
}

class ApiEndpoints {
  // Auth
  static String get login => '${ApiBase.baseURL}${ApiPaths.login}';
  static String get createAccount =>
      '${ApiBase.baseURL}${ApiPaths.createAccount}';

  // Users
  static String get getAllUsers => '${ApiBase.baseURL}${ApiPaths.getAllUsers}';
  static String get updateUser => '${ApiBase.baseURL}${ApiPaths.updateUser}';
  static String get deleteUser => '${ApiBase.baseURL}${ApiPaths.deleteUser}';
  static String get lockAccount => '${ApiBase.baseURL}${ApiPaths.lockAccount}';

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
  static String get getCoursesByLevel => '${ApiBase.baseURL}${ApiPaths.getCoursesByLevel}';
  static String get createCourse => '${ApiBase.baseURL}${ApiPaths.createCourse}';
  static String get updateCourse => '${ApiBase.baseURL}${ApiPaths.updateCourse}';
  static String get deleteCourse => '${ApiBase.baseURL}${ApiPaths.deleteCourse}';
  static String get getGroupsByLevel => '${ApiBase.baseURL}${ApiPaths.getGroupsByLevel}';
  static String get createGroup => '${ApiBase.baseURL}${ApiPaths.createGroup}';
  static String get updateGroup => '${ApiBase.baseURL}${ApiPaths.updateGroup}';
  static String get deleteGroup => '${ApiBase.baseURL}${ApiPaths.deleteGroup}';
  static String get getInstructorsByFaculty => '${ApiBase.baseURL}${ApiPaths.getInstructorsByFaculty}';
  static String get createInstructor => '${ApiBase.baseURL}${ApiPaths.createInstructor}';
  static String get updateInstructor => '${ApiBase.baseURL}${ApiPaths.updateInstructor}';
  static String get deleteInstructor => '${ApiBase.baseURL}${ApiPaths.deleteInstructor}';
  static String get getDepartmentsByFaculty => '${ApiBase.baseURL}${ApiPaths.getDepartmentsByFaculty}';
  static String get createDepartment => '${ApiBase.baseURL}${ApiPaths.createDepartment}';
  static String get updateDepartment => '${ApiBase.baseURL}${ApiPaths.updateDepartment}';
  static String get deleteDepartment => '${ApiBase.baseURL}${ApiPaths.deleteDepartment}';
  static String get createReservation => '${ApiBase.baseURL}${ApiPaths.createReservation}';
  static String get getAllSlots => '${ApiBase.baseURL}${ApiPaths.getAllSlots}';
}

class ApiCodes {
  static const int success = 200;
}
