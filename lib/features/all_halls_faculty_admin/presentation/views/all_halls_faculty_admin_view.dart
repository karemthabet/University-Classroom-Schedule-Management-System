import 'package:flutter/material.dart';
import 'package:whatsapp/features/all_halls_faculty_admin/presentation/views/widgets/all_halls_faculty_admin_body.dart';
import 'package:whatsapp/core/widgets/faculty_admin_header.dart';
import 'package:whatsapp/core/widgets/faculty_admin_sidebar.dart';

class AllHallsFacultyAdminView extends StatefulWidget {
  const AllHallsFacultyAdminView({super.key});

  @override
  State<AllHallsFacultyAdminView> createState() =>
      _AllHallsFacultyAdminViewState();
}

class _AllHallsFacultyAdminViewState extends State<AllHallsFacultyAdminView> {
  int _selectedIndex = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          FacultySidebar(
            currentIndex: _selectedIndex,
            onItemSelected: (index) {
              setState(() => _selectedIndex = index);
            },
          ),

          Expanded(
            child: Column(
              children: [
                Header(onMenuTap: () {}),
                const Expanded(child: AllHallsBody()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
