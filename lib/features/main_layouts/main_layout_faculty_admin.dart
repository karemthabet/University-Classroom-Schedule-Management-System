import 'package:flutter/material.dart';
import 'package:whatsapp/core/widgets/faculty_admin_header.dart';
import 'package:whatsapp/core/widgets/faculty_admin_sidebar.dart';
import 'package:whatsapp/features/all_halls_faculty_admin/presentation/views/widgets/all_halls_faculty_admin_body.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/create_schedule_view.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/schedules_view.dart';
import 'package:whatsapp/features/faculty_admin_role/presentation/views/widgets/faculty_admin_role_body.dart';
import 'package:whatsapp/features/hall_details_faculty_admin/presentation/views/widgets/hall_details_faculty_admin_body.dart';
import 'package:whatsapp/features/request_hall/presentation/views/request_hall_view.dart';
import 'package:whatsapp/features/request_hall/presentation/views/request_status_view.dart';

class MainLayoutFacultyAdmin extends StatefulWidget {
  const MainLayoutFacultyAdmin({super.key});

  @override
  State<MainLayoutFacultyAdmin> createState() => _MainLayoutFacultyAdminState();
}

class _MainLayoutFacultyAdminState extends State<MainLayoutFacultyAdmin> {
  int _currentIndex = 0;
  final Map<int, GlobalKey<NavigatorState>> _navigatorKeys = {};

  @override
  void initState() {
    super.initState();
    // Initialize navigator keys for each tab
    for (int i = 0; i < 6; i++) {
      _navigatorKeys[i] = GlobalKey<NavigatorState>();
    }
  }

  Widget _buildTabContent(int index) {
    switch (index) {
      case 0:
        return Navigator(
          key: _navigatorKeys[0],
          onGenerateRoute: (settings) => MaterialPageRoute(
            builder: (context) =>
                FacultyAdminroleBody(onQuickAccessTap: _onQuickAccessTap),
          ),
        );
      case 1:
        return Navigator(
          key: _navigatorKeys[1],
          onGenerateRoute: (settings) => MaterialPageRoute(
            builder: (context) =>
                AllHallsBody(onHallSelected: _navigateToHallDetails),
          ),
        );
      case 2:
        return Navigator(
          key: _navigatorKeys[2],
          onGenerateRoute: (settings) => MaterialPageRoute(
            builder: (context) => const CreateScheduleView(),
          ),
        );
      case 3:
        return Navigator(
          key: _navigatorKeys[3],
          onGenerateRoute: (settings) =>
              MaterialPageRoute(builder: (context) => const SchedulesView()),
        );
      case 4:
        return Navigator(
          key: _navigatorKeys[4],
          onGenerateRoute: (settings) =>
              MaterialPageRoute(builder: (context) => const RequestHallView()),
        );
      case 5:
        return Navigator(
          key: _navigatorKeys[5],
          onGenerateRoute: (settings) => MaterialPageRoute(
            builder: (context) => const RequestStatusView(),
          ),
        );
      default:
        return Navigator(
          key: _navigatorKeys[0],
          onGenerateRoute: (settings) => MaterialPageRoute(
            builder: (context) =>
                FacultyAdminroleBody(onQuickAccessTap: _onQuickAccessTap),
          ),
        );
    }
  }

  void _onQuickAccessTap(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _navigateToHallDetails(Map<String, dynamic> hall) {
    _navigatorKeys[1]?.currentState?.push(
      MaterialPageRoute(
        builder: (context) => HallDetailsFacultyAdminBody(hall: hall),
      ),
    );
  }

  void _onItemSelected(int index) {
    if (index != _currentIndex) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F7),
      body: Row(
        children: [
          FacultySidebar(
            currentIndex: _currentIndex,
            onItemSelected: _onItemSelected,
          ),
          Expanded(
            child: Column(
              children: [
                Header(onMenuTap: () {}),
                Expanded(child: _buildTabContent(_currentIndex)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
