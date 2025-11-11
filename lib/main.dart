import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:whatsapp/core/Cached/secure_storage.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/utils/routers/routers.dart';

import 'package:whatsapp/core/utils/routers/routes_name.dart';

//admin
//Admin@123
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SecureStorageService.instance.init();
  setupServiceLocator();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(1440, 1024),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return MaterialApp(
          title: 'University Hall System',
          theme: ThemeData(primarySwatch: Colors.blue),
          initialRoute: Routes.login,
          onGenerateRoute: Routers.generateRoute,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
