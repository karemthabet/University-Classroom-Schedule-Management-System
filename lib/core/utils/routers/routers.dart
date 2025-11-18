import 'package:flutter/material.dart';
import 'package:whatsapp/core/utils/routers/routes_name.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/faculty_admin_body.dart';
import 'package:whatsapp/features/login/presentation/views/login_view.dart';
import 'package:whatsapp/features/main_layouts/main_layout_faculty_admin.dart';
import 'package:whatsapp/features/main_layouts/main_layout_university_admin.dart';

class Routers {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.login:
        return MaterialPageRoute(builder: (_) => const LoginView());
      case Routes.mainLayoutUniversityAdmin:
        return MaterialPageRoute(
          builder: (_) => const MainLayoutUniversityAdmin(),
        );
      case Routes.mainLayoutFacultyAdmin:
        return MaterialPageRoute(
          builder: (_) => const MainLayoutFacultyAdmin(),
        );
      case Routes.facultyAdminViewBody:
        return MaterialPageRoute(builder: (_) => const FacultyAdminViewBody());

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Page not found'))),
        );
    }
  }
}
