import 'dart:developer';
import 'dart:math' as AppLogger;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/core/utils/routers/routers.dart';
import 'package:whatsapp/core/utils/routers/routes_name.dart';
import 'package:whatsapp/features/faculty_admin/data/repositories/create_account_repo.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/create_cubit.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/users_list_cubit.dart';

String? globalToken; // نحتفظ بالتوكين هنا

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SecureStorageService.instance.init();
  setupServiceLocator();

  globalToken = await SecureStorageService.getAccessToken();
  log('global token  is = $globalToken');
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => CreateCubit(getIt<CreateAccountRepo>()),
        ),
        BlocProvider(
          create:
              (context) =>
                  UsersListCubit(createAccountRepo: getIt<CreateAccountRepo>()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(1440, 1024),
      builder: (_, __) {
        return MaterialApp(
          title: 'University Hall System',
          theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
          initialRoute: _getInitialRoute(),
          onGenerateRoute: Routers.generateRoute,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }

  String _getInitialRoute() {
    if (globalToken == null || globalToken!.isEmpty) {
      return Routes.login;
    }

    final role = GetStoragePrefs.read(AppConstants.role);

    if (role == 'UniversityAdmin') {
      return Routes.mainLayoutUniversityAdmin;
    } else {
      return Routes.mainLayoutFacultyAdmin;
    }
  }
}
