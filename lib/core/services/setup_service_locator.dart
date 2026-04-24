import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/dio_consumer.dart';
import 'package:whatsapp/features/all_faculties/data/repositories/all_faculties_repo.dart';
import 'package:whatsapp/features/all_faculties/data/repositories/all_faculties_repo_impl.dart';
import 'package:whatsapp/features/all_faculties/presentation/manager/cubit/all_faculties_cubit.dart';
import 'package:whatsapp/features/college_halls/data/repositories/college_halls_repo.dart';
import 'package:whatsapp/features/college_halls/data/repositories/college_halls_repo_impl.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/dashboard/data/repositories/dashboard_repository.dart';
import 'package:whatsapp/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:whatsapp/features/dashboard/presentation/cubit/building_occupancy_time_cubit.dart';
import 'package:whatsapp/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:whatsapp/features/faculty_admin/data/repositories/faculty_admins_repo.dart';
import 'package:whatsapp/features/faculty_admin/data/repositories/faculty_admins_repo_impl.dart';
import 'package:whatsapp/features/login/data/repositories/login_repo.dart';
import 'package:whatsapp/features/login/data/repositories/login_repo_impl.dart';
import 'package:whatsapp/features/login/presentation/cubit/login_cubit.dart';
import 'package:whatsapp/features/requests/data/services/request_service.dart';
import 'package:whatsapp/features/faculty_management/data/repos/faculty_management_repo.dart';
import 'package:whatsapp/features/faculty_management/data/repos/faculty_management_repo_impl.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/create_schedule/data/repos/reservation_repo.dart';
import 'package:whatsapp/features/create_schedule/data/repos/reservation_repo_impl.dart';
import 'package:whatsapp/features/create_schedule/presentation/manager/create_schedule_cubit.dart';
import 'package:whatsapp/features/level_schedules/data/repos/level_schedules_repo.dart';
import 'package:whatsapp/features/level_schedules/data/repos/level_schedules_repo_impl.dart';
import 'package:whatsapp/features/level_schedules/presentation/manager/level_schedules_cubit.dart';

/// ✅ Global GetIt instance
final getIt = GetIt.instance;

/// ✅ Setup Service Locator
/// Call this function in `main()`
/// Example:
///   setupServiceLocator();
///   runApp(MyApp());
void setupServiceLocator() {
  // --- Core services ---
  getIt.registerLazySingleton<Dio>(() => Dio());
  getIt.registerLazySingleton<ApiService>(() => DioConsumer(dio: getIt<Dio>()));
  getIt.registerLazySingleton<RequestsService>(
    () => RequestsService(getIt<ApiService>()),
  );

  // --- login services ---
  getIt.registerLazySingleton<LoginRepo>(
    () => LoginRepoImpl(apiService: getIt<ApiService>()),
  );

  getIt.registerLazySingleton<AllFacultiesRepo>(
    () => AllFacultiesRepoImpl(apiService: getIt<ApiService>()),
  );

  getIt.registerLazySingleton<CollegeHallsRepo>(
    () => CollegeHallsRepoImpl(apiService: getIt<ApiService>()),
  );

  getIt.registerLazySingleton<FacultyAdminsRepo>(
    () => FacultyAdminsRepoImpl(apiService: getIt<ApiService>()),
  );
  getIt.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(apiService: getIt<ApiService>()),
  );
  getIt.registerLazySingleton<FacultyManagementRepo>(
    () => FacultyManagementRepoImpl(apiService: getIt<ApiService>()),
  );
  getIt.registerLazySingleton<ReservationRepo>(
    () => ReservationRepoImpl(apiService: getIt<ApiService>()),
  );
  getIt.registerLazySingleton<LevelSchedulesRepo>(
    () => LevelSchedulesRepoImpl(apiService: getIt<ApiService>()),
  );

  getIt.registerFactory(() => LoginCubit(getIt<LoginRepo>()));
  getIt.registerFactory(() => AllFacultiesCubit(getIt<AllFacultiesRepo>()));
  getIt.registerFactory(() => CollegeHallsCubit(getIt<CollegeHallsRepo>()));
  getIt.registerFactory(
    () => DashboardCubit(repository: getIt<DashboardRepository>()),
  );
  getIt.registerFactory(
    () => BuildingOccupancyTimeCubit(repository: getIt<DashboardRepository>()),
  );
  getIt.registerFactory(() => FacultyManagementCubit(getIt<FacultyManagementRepo>()));
  getIt.registerFactory(() => CreateScheduleCubit(getIt<ReservationRepo>()));
  getIt.registerFactory(() => LevelSchedulesCubit(getIt<LevelSchedulesRepo>()));
}

/// Example:
T sl<T extends Object>() => getIt<T>();

/* ===============================
   📌 Usage Examples

1. Initialization in main():
--------------------------------
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupServiceLocator();
  runApp(MyApp());
}

2. Accessing registered services:
--------------------------------
final dio = sl<Dio>();
final api = sl<ApiService>();

3. Registering custom services:
--------------------------------
getIt.registerLazySingleton<AuthRepo>(
  () => AuthRepoImpl(apiService: sl<ApiService>()),
);

getIt.registerFactory(() => AuthCubit(sl<AuthRepo>()));

4. Using inside Cubit/Bloc:
--------------------------------
class MyCubit extends Cubit<MyState> {
  final AuthRepo authRepo;
  MyCubit(this.authRepo) : super(MyInitial());
}

final myCubit = sl<MyCubit>();
*/
