import 'package:flutter/material.dart' hide Router;
import 'package:university_hall_system/routers/routers.dart';
import 'package:university_hall_system/routers/routes.dart';

void main() {
  runApp(const UniversityHallSystemApp());
}

class UniversityHallSystemApp extends StatelessWidget {
  const UniversityHallSystemApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateRoute: Router.generateRoute,
      initialRoute: Routes.login,
    );
  }
}
