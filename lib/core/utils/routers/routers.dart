import 'package:flutter/material.dart';
import 'package:whatsapp/core/utils/routers/routes_name.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/faculty_admin_body.dart';
import 'package:whatsapp/features/login/presentation/views/login_view.dart';
import 'package:whatsapp/features/main_layouts/main_layout_faculty_admin.dart';
import 'package:whatsapp/features/main_layouts/main_layout_university_admin.dart';
import 'package:whatsapp/features/faculty_management/presentation/views/level_details_view.dart';
import 'package:whatsapp/features/faculty_management/data/models/faculty_structure_models.dart';
import 'package:whatsapp/features/faculty_management/presentation/manager/faculty_management_cubit.dart';
import 'package:whatsapp/features/faculty_admin_role/presentation/views/faculty_mode_selection_view.dart';
import 'package:whatsapp/features/login/presentation/views/developers_view.dart';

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
      
      case Routes.levelDetails:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => LevelDetailsView(
            level: args['level'] as LevelModel,
            cubit: args['cubit'] as FacultyManagementCubit,
            isReadOnly: args['isReadOnly'] ?? false,
          ),
        );
      
      case Routes.facultyModeSelection:
        return MaterialPageRoute(
          builder: (_) => const FacultyModeSelectionView(),
        );

      case Routes.developers:
        return MaterialPageRoute(
          builder: (_) => const DevelopersView(),
        );

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Page not found'))),
        );
    }
  }
}
