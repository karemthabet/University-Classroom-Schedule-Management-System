import 'package:flutter/material.dart';
import 'package:university_hall_system/features/login/presentation/views/login_view.dart';
import 'package:university_hall_system/features/home/presentation/views/home_view.dart';
import 'package:university_hall_system/routers/routes.dart';

class Router {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.login:
        return MaterialPageRoute(builder: (_) => const LoginView());
      case Routes.home:
        return MaterialPageRoute(builder: (_) => const HomeView());

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Page not found'))),
        );
    }
  }
}
