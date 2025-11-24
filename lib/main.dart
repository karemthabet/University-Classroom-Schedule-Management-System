import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/features/all_faculties/presentation/manager/cubit/all_faculties_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/dashboard/presentation/cubit/building_occupancy_time_cubit.dart';
import 'package:whatsapp/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:whatsapp/features/faculty_admin/data/repositories/faculty_admins_repo.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/create_cubit.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/faculty_admins_cubit.dart';
import 'package:whatsapp/my_app.dart';

String? globalToken;
String? globalRole;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SecureStorageService.instance.init();
  setupServiceLocator();

  globalToken = await SecureStorageService.getAccessToken();
  globalRole = GetStoragePrefs.getRole();

  log('global token  is = $globalToken');
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => CreateCubit(getIt<FacultyAdminsRepo>()),
        ),
        BlocProvider(
          create:
              (context) => FacultyAdminsCubit(
                createAccountRepo: getIt<FacultyAdminsRepo>(),
              ),
        ),
        BlocProvider(create: (context) => getIt<AllFacultiesCubit>()),
        BlocProvider(create: (context) => getIt<CollegeHallsCubit>()),
        BlocProvider(create: (context) => getIt<DashboardCubit>()),
        BlocProvider(create: (context) => getIt<BuildingOccupancyTimeCubit>()),
      ],
      child: const MyApp(),
    ),
  );
}
