import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class RequestManager with ChangeNotifier {
  static final RequestManager _instance = RequestManager._internal();
  factory RequestManager() => _instance;
  RequestManager._internal();

  final List<Map<String, dynamic>> _requests = [
    {
      'id': '1',
      'title': 'Request Hall for Computer Science Class',
      'status': 'Accepted',
      'statusColor': Colors.green,
      'borderColor': Color(0xFF00A63E),
      'capacity': '100',
      'type': 'Lecture Hall',
      'time': '10:30 - 12:10',
      'day': 'Sunday',
      'date': 'Oct 20, 2025',
      'assignedHall': '6202',
      'showAssigned': true,
    },
    {
      'id': '2',
      'title': 'Request Hall for Physics Lab',
      'status': 'Rejected',
      'statusColor': Colors.red,
      'borderColor': Color(0xFFDD0008),
      'capacity': '50',
      'type': 'Lab',
      'time': '8:00 - 9:40',
      'day': 'Monday',
      'date': 'Oct 20, 2025',
      'message': 'Sorry, no halls available matching your requirements',
      'showAssigned': false,
    },
  ];

  List<Map<String, dynamic>> get requests => _requests;

  void addRequest(Map<String, dynamic> newRequest) {
    _requests.insert(0, newRequest);
    notifyListeners();
  }

  List<Map<String, dynamic>> getPendingRequests() {
    return _requests
        .where((request) => request['status'] == 'Pending')
        .toList();
  }

  List<Map<String, dynamic>> getAcceptedRequests() {
    return _requests
        .where((request) => request['status'] == 'Accepted')
        .toList();
  }

  List<Map<String, dynamic>> getRejectedRequests() {
    return _requests
        .where((request) => request['status'] == 'Rejected')
        .toList();
  }
}
