import 'package:flutter/material.dart';
import 'package:whatsapp/core/widgets/faculty_admin_sidebar.dart';
import 'package:whatsapp/core/widgets/faculty_admin_header.dart';
import 'package:whatsapp/features/faculty_admin_role/presentation/views/widgets/faculty_admin_role_body.dart';
import 'package:whatsapp/features/all_halls_faculty_admin/presentation/views/widgets/all_halls_faculty_admin_body.dart';
import 'package:whatsapp/features/hall_details_faculty_admin/presentation/views/widgets/hall_details_faculty_admin_body.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/create_schedule_view.dart';
import 'package:whatsapp/features/create_schedule/presentation/views/schedules_view.dart';
import 'package:whatsapp/features/request_hall/presentation/views/request_hall_view.dart';
import 'package:whatsapp/features/request_hall/presentation/views/request_status_view.dart';

class MainLayoutFacultyAdmin extends StatefulWidget {
  const MainLayoutFacultyAdmin({super.key});

  @override
  State<MainLayoutFacultyAdmin> createState() => _MainLayoutFacultyAdminState();
}

class _MainLayoutFacultyAdminState extends State<MainLayoutFacultyAdmin> {
  int _currentIndex = 0;
  late Widget _currentBody;
  Map<String, dynamic>? _selectedHall;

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
          _currentBody = FacultyAdminroleBody(
            onQuickAccessTap: _onQuickAccessTap,
          );
          break;
        case 1:
          _currentBody = AllHallsBody(onHallSelected: _navigateToHallDetails);
          break;
        case 2:
          _currentBody = const CreateScheduleView();
          break;
        case 3:
          _currentBody = const SchedulesView();
          break;
        case 4:
          _currentBody = const RequestHallView();
          break;
        case 5:
          _currentBody = const RequestStatusView();
          break;
        default:
          _currentBody = FacultyAdminroleBody(
            onQuickAccessTap: _onQuickAccessTap,
          );
      }
    });
  }

  void _onQuickAccessTap(int index) {
    _updateBodyFromIndex(index);
  }

  void _navigateToHallDetails(Map<String, dynamic> hall) {
    setState(() {
      _selectedHall = hall;
      _currentBody = HallDetailsFacultyAdminBody(hall: hall);
    });
  }

  void _onItemSelected(int index) {
    if (index != _currentIndex) {
      setState(() {
        _currentIndex = index;
        _selectedHall = null;
      });
      _updateBodyFromIndex(index);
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
                Expanded(child: _currentBody),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
