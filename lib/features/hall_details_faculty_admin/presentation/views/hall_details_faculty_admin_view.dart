import 'package:flutter/material.dart';
import 'package:whatsapp/core/widgets/faculty_admin_header.dart';
import 'package:whatsapp/core/widgets/faculty_admin_sidebar.dart';
import 'package:whatsapp/features/hall_details_faculty_admin/presentation/views/widgets/hall_details_faculty_admin_body.dart';

class HallDetailsFacultyAdminView extends StatefulWidget {
  final Map<String, dynamic> hall;

  const HallDetailsFacultyAdminView({super.key, required this.hall});

  @override
  State<HallDetailsFacultyAdminView> createState() =>
      _HallDetailsFacultyAdminViewState();
}

class _HallDetailsFacultyAdminViewState
    extends State<HallDetailsFacultyAdminView> {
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
                Expanded(child: HallDetailsFacultyAdminBody(hall: widget.hall)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
