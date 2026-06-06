import 'package:flutter/material.dart';
import 'package:whatsapp/core/widgets/header.dart';
import 'package:whatsapp/core/widgets/sidebar.dart';
import 'package:whatsapp/features/all_faculties/data/models/all_faculties_model/all_faculties_model.dart';
import 'package:whatsapp/features/all_faculties/presentation/views/all_faculties_view.dart';
import 'package:whatsapp/features/all_faculties/presentation/views/faculty_detail_view.dart';
import 'package:whatsapp/features/all_halls/presentation/views/all_halls_views.dart';
import 'package:whatsapp/features/college_halls/presentation/views/assigned_college_halls_view.dart';
import 'package:whatsapp/features/college_halls/presentation/views/primary_college_halls_view.dart';
import 'package:whatsapp/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:whatsapp/features/dashboard/presentation/screens/hall_occupancy_by_time_screen.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/faculty_admin_body.dart';
import 'package:whatsapp/features/hall_details/presentation/views/hall_details_view.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/university_requests_container.dart';

import '../home/presentation/views/widgets/home_admin_view_body.dart';

class MainLayoutUniversityAdmin extends StatefulWidget {
  const MainLayoutUniversityAdmin({super.key});

  @override
  State<MainLayoutUniversityAdmin> createState() =>
      _MainLayoutUniversityAdminState();
}

class _MainLayoutUniversityAdminState extends State<MainLayoutUniversityAdmin> {
  int _currentIndex = 0;
  bool _isSidebarVisible = true;
  late Widget _currentBody;
  final int _requestCount = 5;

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
          _currentBody = HomeAdminViewBody(onQuickAccessTap: _onQuickAccessTap);
          break;

        case 1:
          _currentBody = AllFacultiesView(
            onViewFaculty: (AllFacultiesModel faculty, bool isPrimary) {
              setState(() {
                if (isPrimary) {
                  _currentBody = PrimaryCollegeHallsView(
                    facultyName: faculty.name ?? 'Unknown Faculty',
                    facultyId: faculty.id ?? 1,
                    onView: (hallInfo) {},
                    onBack: () => _updateBodyFromIndex(1),
                  );
                } else {
                  _currentBody = AssignedCollegeHallsView(
                    facultyName: faculty.name ?? 'Unknown Faculty',
                    facultyId: faculty.id ?? 1,
                    onView: (hallInfo) {},
                    onBack: () => _updateBodyFromIndex(1),
                  );
                }
              });
            },
            onViewFacultyDetail: (AllFacultiesModel faculty) {
              setState(() {
                _currentBody = FacultyDetailView(
                  facultyId: faculty.id ?? 1,
                  facultyName: faculty.name ?? 'Unknown Faculty',
                  onBack: () => _updateBodyFromIndex(1),
                );
              });
            },
          );
          break;

        case 2:
          _currentBody = AllHallsView(
            onView: (hallInfo) {
              setState(() {
                _currentBody = HallDetailsView(hallInfo: hallInfo);
              });
            },
          );
          break;

        case 3:
          _currentBody = const FacultyAdminViewBody();
          break;

        case 4:
          _currentBody = const UniversityRequestsContainer();
          break;

        case 5:
          _restoreDashboard();
          break;

        default:
          _currentBody = HomeAdminViewBody(onQuickAccessTap: _onQuickAccessTap);
      }
    });
  }

  void _restoreDashboard() {
    _currentBody = DashboardScreen(
      onBuildingPressed: (String buildingName) {
        setState(() {
          _currentBody = HallOccupancyByTimeScreen(
            buildingName: buildingName,
            onBack: () {
              setState(() {
                _restoreDashboard();
              });
            },
          );
        });
      },
    );
  }

  void _onItemSelected(int index) {
    _updateBodyFromIndex(index);
  }

  void _onQuickAccessTap(int index) {
    _updateBodyFromIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) {
        if (didPop) return;

        // If not on home screen, go to home
        if (_currentIndex != 0) {
          _updateBodyFromIndex(0);
        } else {
          // If already on home, show exit dialog
          _showExitDialog(context);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6F7),
        body: Row(
          children: [
            if (_isSidebarVisible)
              SidebarAdmin(
                currentIndex: _currentIndex,
                onItemSelected: _onItemSelected,
                requestCount: _requestCount,
                // Removed onLocaleChange parameter
              ),
            Expanded(
              child: Column(
                children: [
                  Header(
                    onMenuTap: () {
                      setState(() => _isSidebarVisible = !_isSidebarVisible);
                    },
                    isMenuOpen: _isSidebarVisible,
                  ),
                  Expanded(child: _currentBody),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Exit App'),
            content: const Text('Do you want to exit the application?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  // Exit app
                },
                child: const Text('Exit'),
              ),
            ],
          ),
    );
  }
}
