import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
<<<<<<< HEAD
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/dio_consumer.dart';
=======

>>>>>>> login/AddNewAdmin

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
<<<<<<< HEAD
  getIt.registerLazySingleton<ApiService>(() => DioConsumer(dio: getIt<Dio>()));
 
=======

>>>>>>> login/AddNewAdmin

  // --- Here you can register any other services ---
  // Example:
  // getIt.registerLazySingleton<LocalStorage>(() => LocalStorage());
  // getIt.registerLazySingleton<UserRepo>(() => UserRepoImpl(api: getIt<ApiService>()));
  // getIt.registerFactory(() => UserCubit(getIt<UserRepo>()));
}

/// Example:
<<<<<<< HEAD
///   final api = sl<ApiService>();
=======
>>>>>>> login/AddNewAdmin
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
