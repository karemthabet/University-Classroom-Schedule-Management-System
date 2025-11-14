import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/core/Cached/get_storage.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/constants/app_constants.dart';
import 'package:whatsapp/features/faculty_admin/data/repositories/create_account_repo.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/create_cubit.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/users_list_cubit.dart';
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
