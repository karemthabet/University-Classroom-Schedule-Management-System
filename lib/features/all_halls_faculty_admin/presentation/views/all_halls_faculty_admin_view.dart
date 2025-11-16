import 'package:flutter/material.dart';
import 'package:whatsapp/features/all_halls_faculty_admin/presentation/views/widgets/all_halls_faculty_admin_body.dart';
import 'package:whatsapp/core/widgets/faculty_admin_header.dart';

class AllHallsFacultyAdminView extends StatefulWidget {
  const AllHallsFacultyAdminView({super.key});

  @override
  State<AllHallsFacultyAdminView> createState() =>
      _AllHallsFacultyAdminViewState();
}

class _AllHallsFacultyAdminViewState extends State<AllHallsFacultyAdminView> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
        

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
