import 'package:flutter/material.dart';
import 'package:whatsapp/core/widgets/sidebar.dart';
<<<<<<< HEAD:lib/features/facultyadmin/presentation/views/add_admin_view.dart
import 'package:whatsapp/features/facultyadmin/presentation/views/widgets/add_admin_body.dart';
import 'package:whatsapp/core/widgets/header.dart';

import 'package:whatsapp/core/utils/routers/routes_name.dart';
=======
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/add_admin_body.dart';
import 'package:whatsapp/features/login/presentation/views/widgets/login_header.dart';

import '../../../../core/utils/routers/routes_name.dart';
>>>>>>> all_faculties:lib/features/faculty_admin/presentation/views/add_admin_view.dart

class AddAdminView extends StatefulWidget {
  final Function(Map<String, dynamic>)? onAdminAdded;

  const AddAdminView({super.key, this.onAdminAdded});

  @override
  State<AddAdminView> createState() => _AddAdminViewState();
}

class _AddAdminViewState extends State<AddAdminView> {
  final int _currentIndex = 3;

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
                  child: AddAdminViewBody(onAdminAdded: widget.onAdminAdded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
