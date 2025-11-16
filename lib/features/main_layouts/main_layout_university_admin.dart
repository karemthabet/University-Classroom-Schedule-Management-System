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
import 'package:whatsapp/features/faculty_admin/presentation/views/widgets/faculty_admin_body.dart';
import 'package:whatsapp/features/hall_details/presentation/views/hall_details_view.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/requests_view_body.dart';

import '../college_halls/presentation/views/college_halls_view.dart';
import '../home/presentation/views/widgets/home_admin_view_body.dart';
import 'package:whatsapp/core/widgets/header.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/requests_view_body.dart';

class MainLayoutUniversityAdmin extends StatefulWidget {
  const MainLayoutUniversityAdmin({super.key});

  @override
  State<MainLayoutUniversityAdmin> createState() =>
      _MainLayoutUniversityAdminState();
}

class _MainLayoutUniversityAdminState extends State<MainLayoutUniversityAdmin> {
  int _currentIndex = 0;
  final int _requestCount =
      5; // This should come from your data/state management

  // Navigation stack for each tab
  final Map<int, List<Widget>> _tabStacks = {};
  final Map<int, List<String>> _tabTitles = {};

  @override
  void initState() {
    super.initState();
    // Initialize navigation stacks
    _initializeTabStacks();
  }

  void _initializeTabStacks() {
    // Tab 0: Home
    _tabStacks[0] = [HomeViewBody(onQuickAccessTap: _onQuickAccessTap)];
    _tabTitles[0] = ['Home'];

    // Tab 1: All Faculties
    _tabStacks[1] = [AllFacultiesView(onViewFaculty: _navigateToCollegeHalls)];
    _tabTitles[1] = ['All Faculties'];

    // Tab 2: All Halls
    _tabStacks[2] = [
      BlocProvider(
        create: (context) => getIt<AllHallsCubit>()..fetchAllHalls(),
        child: AllHallsViews(onViewHall: _navigateToHallDetails),
      ),
    ];
    _tabTitles[2] = ['All Halls'];

    // Tab 3: Faculty Admin
    _tabStacks[3] = [const FacultyAdminViewBody()];
    _tabTitles[3] = ['Faculty Admin'];

    // Tab 4: Requests
    _tabStacks[4] = [const RequestsViewBody()];
    _tabTitles[4] = ['Requests'];

    // Tab 5: Dashboard
    _tabStacks[5] = [const Center(child: Text('Dashboard Page '))];
    _tabTitles[5] = ['Dashboard'];
  }

  void _navigateToCollegeHalls(AllFacultiesModel faculty) {
    setState(() {
      _currentIndex = index;

      switch (index) {
        case 0:
          _currentBody = HomeAdminViewBody(onQuickAccessTap: _onQuickAccessTap);
          break;
        case 1:
          _currentBody = AllFacultiesView(
            onViewFaculty: (facultyName) {
              setState(() {
                _currentBody = CollegeHallsView(
                  facultyName: facultyName,
                  onView: (hallInfo) {
                    _currentBody = HallDetailsView(hallInfo: hallInfo);
                  },
                );
              });
            },
          );
          break;
        case 2:
          _currentBody = AllHallsViews(
            onViewHall: (hallInfo) {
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
          _currentBody = const RequestsViewBody();
          break;
        case 5:
          _currentBody = const Center(child: Text('Dashboard Page '));
          break;
        default:
          _currentBody = HomeAdminViewBody(onQuickAccessTap: _onQuickAccessTap);
      }
    });
  }

  void _onItemSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _onQuickAccessTap(int index) {
    setState(() {
      _currentIndex = index;
    });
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
            requestCount: _requestCount, // Pass the request count here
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
