import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'pending_request_card.dart';
import 'assigned_request_card.dart';
import 'no_results_widget.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/assign_hall_dialog.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/vertical_stats_cards.dart';
import 'package:whatsapp/features/requests/presentation/views/widgets/horizontal_stats_cards.dart'; // ADD THIS IMPORT

class RequestsViewBody extends StatefulWidget {
  final Function(int)? onRequestCountChanged;

  const RequestsViewBody({super.key, this.onRequestCountChanged});

  @override
  State<RequestsViewBody> createState() => _RequestsViewBodyState();
}

class _RequestsViewBodyState extends State<RequestsViewBody> {
  List<Map<String, dynamic>> _requests = [];
  List<Map<String, dynamic>> _assignedRequests = [];
  String _currentFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadSampleData();
  }

  void _loadSampleData() {
    _requests = [
      {
        'id': 1,
        'faculty': 'Faculty of Engineering',
        'date': 'Oct 20, 2025',
        'capacity': 100,
        'type': 'Lecture Hall',
        'time': '10:30 - 12:10',
        'day': 'Sunday',
      },
      {
        'id': 2,
        'faculty': 'Faculty of Medicine',
        'date': 'Oct 21, 2025',
        'capacity': 50,
        'type': 'Lab',
        'time': '09:00 - 11:00',
        'day': 'Monday',
      },
    ];

    _assignedRequests = [
      {
        'id': 3,
        'faculty': 'Faculty of Pharmacy',
        'date': 'Oct 19, 2025',
        'capacity': 80,
        'type': 'Lecture Hall',
        'time': '14:00 - 16:00',
        'day': 'Saturday',
        'assignedHall': '6202',
      },
    ];

    _updateRequestCount();
  }

  void _assignRequest(int requestId, String hallNumber) {
    setState(() {
      final request = _requests.firstWhere((req) => req['id'] == requestId);
      _requests.removeWhere((req) => req['id'] == requestId);
      request['assignedHall'] = hallNumber;
      _assignedRequests.add(request);
      _updateRequestCount();
    });
  }

  void _cancelRequest(int requestId) {
    setState(() {
      _requests.removeWhere((req) => req['id'] == requestId);
      _updateRequestCount();
    });
  }

  void _updateRequestCount() {
    if (widget.onRequestCountChanged != null) {
      widget.onRequestCountChanged!(_requests.length);
    }
  }

  int get totalRequests => _requests.length + _assignedRequests.length;
  int get pendingRequests => _requests.length;
  int get assignedRequests => _assignedRequests.length;

  List<Map<String, dynamic>> get _filteredPendingRequests {
    if (_currentFilter == 'all' || _currentFilter == 'pending') {
      return _requests;
    }
    return [];
  }

  List<Map<String, dynamic>> get _filteredAssignedRequests {
    if (_currentFilter == 'all' || _currentFilter == 'assigned') {
      return _assignedRequests;
    }
    return [];
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 800;
    final baseTextStyle = GoogleFonts.poppins();

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 16 : 40,
          vertical: 40,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Faculty Requests',
                  style: baseTextStyle.copyWith(
                    fontSize: isSmallScreen ? 20 : 24,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF061023),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Manage and assign hall requests from faculties',
                  style: baseTextStyle.copyWith(
                    fontSize: isSmallScreen ? 14 : 16,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF7E7E7E),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),

            if (isSmallScreen)
              VerticalStatsCards(
                isSmallScreen: isSmallScreen,
                totalRequests: totalRequests,
                pendingRequests: pendingRequests,
                assignedRequests: assignedRequests,
                currentFilter: _currentFilter,
                onFilterChanged: (filter) =>
                    setState(() => _currentFilter = filter),
              )
            else
              HorizontalStatsCards(
                isSmallScreen: isSmallScreen,
                totalRequests: totalRequests,
                pendingRequests: pendingRequests,
                assignedRequests: assignedRequests,
                currentFilter: _currentFilter,
                onFilterChanged: (filter) =>
                    setState(() => _currentFilter = filter),
              ),

            const SizedBox(height: 32),

            totalRequests == 0
                ? const NoResultsWidget()
                : _buildRequestsContent(isSmallScreen),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestsContent(bool isSmallScreen) {
    final showPending = _filteredPendingRequests.isNotEmpty;
    final showAssigned = _filteredAssignedRequests.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showPending) ...[
          Text(
            'Pending Requests',
            style: TextStyle(
              fontSize: isSmallScreen ? 18 : 20,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 24),
          ..._filteredPendingRequests.map(
            (request) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: PendingRequestCard(
                faculty: request['faculty'],
                date: request['date'],
                capacity: request['capacity'],
                type: request['type'],
                time: request['time'],
                day: request['day'],
                onAssign: () => _showAssignDialog(request),
                onCancel: () => _cancelRequest(request['id']),
                isSmallScreen: isSmallScreen,
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],

        if (showAssigned) ...[
          Text(
            'Assigned Requests',
            style: TextStyle(
              fontSize: isSmallScreen ? 18 : 20,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 24),
          ..._filteredAssignedRequests.map(
            (request) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: AssignedRequestCard(
                faculty: request['faculty'],
                date: request['date'],
                capacity: request['capacity'],
                type: request['type'],
                time: request['time'],
                day: request['day'],
                assignedHall: request['assignedHall'],
                isSmallScreen: isSmallScreen,
              ),
            ),
          ),
        ],

        if (!showPending && !showAssigned) ...[
          Center(
            child: Text(
              'No requests found for the selected filter',
              style: TextStyle(fontSize: 16, color: const Color(0xFF7E7E7E)),
            ),
          ),
        ],
      ],
    );
  }

  void _showAssignDialog(Map<String, dynamic> request) {
    showDialog(
      context: context,
      builder: (context) => AssignHallDialog(
        faculty: request['faculty'],
        capacity: request['capacity'],
        type: request['type'],
        time: request['time'],
        day: request['day'],
        onAssign: (hallNumber) {
          _assignRequest(request['id'], hallNumber);
        },
      ),
    );
  }
}
