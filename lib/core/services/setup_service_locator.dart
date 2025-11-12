import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:whatsapp/core/services/api_service.dart';
import 'package:whatsapp/core/services/dio_consumer.dart';
import 'package:whatsapp/features/faculty_admin/data/repositories/create_account_repo.dart';
import 'package:whatsapp/features/faculty_admin/data/repositories/create_account_repo_impl.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/create_cubit.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/users_list_cubit.dart';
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

  getIt.registerLazySingleton<CreateAccountRepo>(
    () => CreateAccountRepoImpl(apiService: getIt<ApiService>()),
  );

  getIt.registerFactory(() => LoginCubit(getIt<LoginRepo>()));
  getIt.registerFactory(() => CreateCubit(getIt<CreateAccountRepo>()));
  getIt.registerFactory(
    () => UsersListCubit(createAccountRepo: getIt<CreateAccountRepo>()),
  );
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
