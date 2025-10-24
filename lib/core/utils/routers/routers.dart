import 'package:flutter/material.dart';
import 'package:university_hall_system/core/utils/routers/routes.dart';
import 'package:university_hall_system/features/facultyadmin/presentation/views/add_admin_view.dart';
import 'package:university_hall_system/features/login/presentation/views/login_view.dart';
import 'package:university_hall_system/features/mainlayouts/layout.dart';


class Routers {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.login:
        return MaterialPageRoute(builder: (_) => const LoginView());
      case Routes.home:
      case Routes.facultyadmin:
        return MaterialPageRoute(builder: (_) => const Layout());
      case Routes.addadmin:
        return MaterialPageRoute(builder: (_) => const AddAdminView());
      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Page not found'))),
        );
    }
  }
}
