import 'package:flutter/material.dart';
import 'package:university_hall_system/core/utils/colors/routers/routers.dart';
import 'package:university_hall_system/core/utils/routers/routes.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'University Hall System',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: Routes.login,
      onGenerateRoute: Routers.generateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}
