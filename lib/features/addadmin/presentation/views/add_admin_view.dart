import 'package:flutter/material.dart';
import 'package:university_hall_system/widgets/header.dart';
import 'package:university_hall_system/widgets/sidebar.dart';
import 'package:university_hall_system/features/addadmin/presentation/views/widgets/add_admin_body.dart';
import 'package:university_hall_system/routers/routes.dart';

class AddAdminView extends StatefulWidget {
  final Function(Map<String, dynamic>)? onAdminAdded;

  const AddAdminView({super.key, this.onAdminAdded});

  @override
  State<AddAdminView> createState() => _AddAdminViewState();
}

class _AddAdminViewState extends State<AddAdminView> {
  int _currentIndex = 3;

  void _onItemSelected(int index) {
    if (index == 3) {
      return;
    }

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, Routes.home);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F7),
      body: Row(
        children: [
          Sidebar(currentIndex: _currentIndex, onItemSelected: _onItemSelected),

          Expanded(
            child: Column(
              children: [
                Header(onMenuTap: () {}),

                Expanded(
                  child: AddAdminBody(onAdminAdded: widget.onAdminAdded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
