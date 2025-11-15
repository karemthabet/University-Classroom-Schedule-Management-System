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
import '../home/presentation/views/widgets/home_view_body.dart';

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
      _tabStacks[1]!.add(
        BlocProvider(
          create: (context) =>
              getIt<CollegeHallsCubit>()
                ..fetchCollegeHalls(facultyId: faculty.id ?? 1),
          child: CollegeHallsView(
            facultyName: faculty.name ?? 'Unknown Faculty',
            facultyId: faculty.id ?? 1,
            onView: (hallInfo) => _navigateToHallDetailsFromFaculties(hallInfo),
          ),
        ),
      );
      _tabTitles[1]!.add(faculty.name ?? 'Unknown Faculty');
    });
  }

  void _navigateToHallDetailsFromFaculties(dynamic hallInfo) {
    setState(() {
      _tabStacks[1]!.add(HallDetailsView(hallInfo: hallInfo));
      _tabTitles[1]!.add('Hall Details');
    });
  }

  void _navigateToHallDetails(dynamic hallInfo) {
    setState(() {
      _tabStacks[2]!.add(HallDetailsView(hallInfo: hallInfo));
      _tabTitles[2]!.add('Hall Details');
    });
  }

  bool _onWillPop() {
    final currentStack = _tabStacks[_currentIndex]!;
    final currentTitles = _tabTitles[_currentIndex]!;

    if (currentStack.length > 1) {
      setState(() {
        currentStack.removeLast();
        currentTitles.removeLast();
      });
      return false; // Don't pop the route
    }
    return true; // Allow popping the route (exit app)
  }

  Widget _getCurrentTabContent() {
    final currentStack = _tabStacks[_currentIndex]!;
    return currentStack.last;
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
    return WillPopScope(
      onWillPop: () async => _onWillPop(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6F7),
        body: Row(
          children: [
            Sidebar(
              currentIndex: _currentIndex,
              onItemSelected: _onItemSelected,
              requestCount: _requestCount,
            ),
            Expanded(
              child: Column(
                children: [
                  Header(onMenuTap: () {}),
                  Expanded(child: _getCurrentTabContent()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
