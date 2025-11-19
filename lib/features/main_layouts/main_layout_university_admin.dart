import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:whatsapp/core/services/setup_service_locator.dart';
import 'package:whatsapp/core/widgets/header.dart';
import 'package:whatsapp/core/widgets/sidebar.dart';
import 'package:whatsapp/features/all_faculties/data/models/all_faculties_model/all_faculties_model.dart';
import 'package:whatsapp/features/all_faculties/presentation/views/all_faculties_view.dart';
import 'package:whatsapp/features/all_halls/presentation/manager/cubit/all_halls_cubit.dart';
import 'package:whatsapp/features/all_halls/presentation/views/all_halls_views.dart';
import 'package:whatsapp/features/college_halls/presentation/manager/cubit/college_halls_cubit.dart';
import 'package:whatsapp/features/college_halls/presentation/views/assigned_college_halls_view.dart';
import 'package:whatsapp/features/college_halls/presentation/views/primary_college_halls_view.dart';
import 'package:whatsapp/features/dashboard/data/models/building_model.dart';
import 'package:whatsapp/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:whatsapp/features/dashboard/presentation/screens/hall_occupancy_by_time_screen.dart';
import 'package:whatsapp/features/faculty_admin/presentation/cubit/faculty_admins_cubit.dart';
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/faculty_admin_body.dart';
import 'package:whatsapp/features/hall_details/presentation/views/hall_details_view.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/requests_view_body.dart';

import '../home/presentation/views/widgets/home_admin_view_body.dart';

class MainLayoutUniversityAdmin extends StatefulWidget {
  const MainLayoutUniversityAdmin({super.key});

  @override
  State<MainLayoutUniversityAdmin> createState() =>
      _MainLayoutUniversityAdminState();
}

class _MainLayoutUniversityAdminState extends State<MainLayoutUniversityAdmin> {
  int _currentIndex = 0;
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
            // ✅ تحديث الـ callback ليستقبل isPrimary
            onViewFaculty: (AllFacultiesModel faculty, bool isPrimary) {
              setState(() {
                if (isPrimary) {
                  // Primary Halls View
                  _currentBody = PrimaryCollegeHallsView(
                    facultyName: faculty.name ?? 'Unknown Faculty',
                    facultyId: faculty.id ?? 1,
                    onView: (hallInfo) {
                      // setState(() {
                      //   _currentBody = HallDetailsView(hallInfo: hallInfo);
                      // });
                    },
                  );
                } else {
                  // Assigned Halls View
                  _currentBody = AssignedCollegeHallsView(
                    facultyName: faculty.name ?? 'Unknown Faculty',
                    facultyId: faculty.id ?? 1,
                    onView: (hallInfo) {
                      // setState(() {
                      //   _currentBody = HallDetailsView(hallInfo: hallInfo);
                      // });
                    },
                  );
                }
              });
            },
          );
          break;
        
        case 2:
          _currentBody = BlocProvider(
            create: (context) => getIt<AllHallsCubit>()..fetchAllHalls(),
            child: AllHallsViews(
              onViewHall: (hallInfo) {
                setState(() {
                  _currentBody = HallDetailsView(hallInfo: hallInfo);
                });
              },
            ),
          );
          break;
        
        case 3:
          _currentBody = const FacultyAdminViewBody();
          break;
        
        case 4:
          _currentBody = const RequestsViewBody();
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
      onPressed: (BuildingModel building) {
        setState(() {
          _currentBody = HallOccupancyByTimeScreen(
            building: building,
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
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F7),
      body: Row(
        children: [
          SidebarAdmin(
            currentIndex: _currentIndex,
            onItemSelected: _onItemSelected,
            requestCount: _requestCount,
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