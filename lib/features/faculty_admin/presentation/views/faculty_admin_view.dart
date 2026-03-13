import 'package:flutter/material.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/faculty_admin_body.dart';
import 'package:whatsapp/features/login/presentation/views/widgets/login_header.dart';

import 'package:whatsapp/core/widgets/sidebar.dart';

class FacultyAdminView extends StatefulWidget {
  const FacultyAdminView({super.key});

  @override
  State<FacultyAdminView> createState() => _FacultyAdminViewState();
}

class _FacultyAdminViewState extends State<FacultyAdminView> {
  int _selectedIndex = 3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          SidebarAdmin(
            currentIndex: _selectedIndex,
            onItemSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            // Removed onLocaleChange parameter
          ),
          Expanded(
            child: Column(
              children: [
                LoginHeader(onMenuTap: () {}),
                const Expanded(child: FacultyAdminViewBody()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
