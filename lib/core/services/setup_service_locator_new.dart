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
import 'package:whatsapp/features/faculty_admin/data/repositories/faculty_admins_repo.dart';
import 'package:whatsapp/features/faculty_admin/data/repositories/faculty_admins_repo_impl.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/create_cubit.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/faculty_admins_cubit.dart';
import 'package:whatsapp/features/login/data/repositories/login_repo.dart';
import 'package:whatsapp/features/login/data/repositories/login_repo_impl.dart';
import 'package:whatsapp/features/login/presentation/cubit/login_cubit.dart';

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

  getIt.registerFactory(() => LoginCubit(getIt<LoginRepo>()));
  getIt.registerFactory(() => AllFacultiesCubit(getIt<AllFacultiesRepo>()));
  getIt.registerFactory(() => CollegeHallsCubit(getIt<CollegeHallsRepo>()));
  getIt.registerFactory(() => CreateCubit(getIt<FacultyAdminsRepo>()));
  getIt.registerFactory(
    () => FacultyAdminsCubit(createAccountRepo: getIt<FacultyAdminsRepo>()),
  );
}
