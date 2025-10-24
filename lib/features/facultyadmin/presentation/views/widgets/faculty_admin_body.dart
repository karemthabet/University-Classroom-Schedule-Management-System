import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:university_hall_system/features/facultyadmin/presentation/views/add_admin_view.dart';
import 'package:university_hall_system/features/facultyadmin/presentation/views/widgets/add_admin_button.dart';
import 'package:university_hall_system/features/facultyadmin/presentation/views/widgets/edit_admin_dialog.dart';
import 'package:university_hall_system/features/facultyadmin/presentation/views/widgets/faculty_admin_card.dart';
import 'package:university_hall_system/features/facultyadmin/presentation/views/widgets/no_results_widget.dart';


class FacultyAdminViewBody extends StatefulWidget {
  const FacultyAdminViewBody({super.key});

  @override
  State<FacultyAdminViewBody> createState() => _FacultyAdminViewBodyState();
}

class _FacultyAdminViewBodyState extends State<FacultyAdminViewBody> {
  final List<Map<String, dynamic>> _facultyAdmins = [];

  void _addFacultyAdmin() async {
    final newAdmin = await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const AddAdminView(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return child;
        },
        transitionDuration: Duration.zero,
      ),
    );

    if (newAdmin != null) {
      _handleNewAdmin(newAdmin);
    }
  }

  void _handleNewAdmin(Map<String, dynamic> admin) {
    setState(() {
      _facultyAdmins.add(admin);
    });
  }

  void _editFacultyAdmin(
    int index,
    String newName,
    String newUsername,
    String newFaculty,
    bool newStatus,
  ) {
    setState(() {
      _facultyAdmins[index] = {
        'name': newName,
        'username': newUsername,
        'university': newFaculty,
        'isActive': newStatus,
      };
    });
  }

  void _deleteFacultyAdmin(int index) {
    setState(() {
      _facultyAdmins.removeAt(index);
    });
  }

  void _showEditDialog(BuildContext context, int index) {
    final admin = _facultyAdmins[index];

    showDialog(
      context: context,
      builder: (context) => EditAdminDialog(
        currentName: admin['name'],
        currentUsername: admin['username'],
        currentFaculty: admin['university'],
        currentStatus: admin['isActive'],
        onSave: (newName, newUsername, newFaculty, newStatus) {
          _editFacultyAdmin(index, newName, newUsername, newFaculty, newStatus);
          Navigator.of(context).pop();
        },
        onCancel: () => Navigator.of(context).pop(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseTextStyle = GoogleFonts.poppins();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Faculty Admin Accounts',
                    style: baseTextStyle.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF061023),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Create and manage faculty administrator accounts',
                    style: baseTextStyle.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF7E7E7E),
                    ),
                  ),
                ],
              ),
              AddAdminButton(onPressed: _addFacultyAdmin),
            ],
          ),

          const SizedBox(height: 40),

          _facultyAdmins.isEmpty
              ? const Expanded(child: NoResulstWidget())
              : _buildAdminsList(),
        ],
      ),
    );
  }

  Widget _buildAdminsList() {
    return Expanded(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          for (int i = 0; i < _facultyAdmins.length; i++)
            FacultyAdminCard(
              name: _facultyAdmins[i]['name'],
              username: _facultyAdmins[i]['username'],
              university: _facultyAdmins[i]['university'],
              isActive: _facultyAdmins[i]['isActive'],
              onEdit: () => _showEditDialog(context, i),
              onDelete: () => _deleteFacultyAdmin(i),
            ),
        ],
      ),
    );
  }

}
