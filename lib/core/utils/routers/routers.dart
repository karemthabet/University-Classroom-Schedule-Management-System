import 'package:flutter/material.dart';
import 'package:whatsapp/core/utils/routers/routes_name.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/add_admin_view.dart';
import 'package:whatsapp/features/login/presentation/views/login_view.dart';
import 'package:whatsapp/features/main_layouts/layout.dart';

class Routers {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.login:
        return MaterialPageRoute(builder: (_) => const LoginView());
      case Routes.home:
      case Routes.facultyadmin:
      case Routes.requests: // Add this case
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
