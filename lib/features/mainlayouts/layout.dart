import 'package:flutter/material.dart';
import 'package:university_hall_system/features/facultyadmin/presentation/views/widgets/faculty_admin_body.dart';
import 'package:university_hall_system/features/home/presentation/views/widgets/home_view_body.dart';
import 'package:university_hall_system/features/login/presentation/views/widgets/login_header.dart';
import 'package:university_hall_system/core/widgets/sidebar.dart';


class Layout extends StatefulWidget {
  const Layout({super.key});

  @override
  State<Layout> createState() => _LayoutState();
}

class _LayoutState extends State<Layout> {
  int _currentIndex = 0;
  late Widget _currentBody;

  @override
  void initState() {
    super.initState();
    _updateBodyFromIndex(_currentIndex);
  }

  void _updateBodyFromIndex(int index) {
    setState(() {
      _currentIndex = index;

      switch (index) {
        case 0:
          _currentBody = HomeViewBody(onQuickAccessTap: _onQuickAccessTap);
          break;
        case 1:
          _currentBody = const Center(child: Text('All Faculties Page '));
          break;
        case 2:
          _currentBody = const Center(child: Text('All Halls Page '));
          break;
        case 3:
          _currentBody = const FacultyAdminViewBody();
          break;
        case 4:
          _currentBody = const Center(child: Text('Requests Page '));
          break;
        default:
          _currentBody = HomeViewBody(onQuickAccessTap: _onQuickAccessTap);
      }
    });
  }

  void _onItemSelected(int index) {
    _updateBodyFromIndex(index);
  }

  void _onQuickAccessTap(int index) {
    _updateBodyFromIndex(index);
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
                LoginHeader(onMenuTap: () {}),
                Expanded(child: _currentBody),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
