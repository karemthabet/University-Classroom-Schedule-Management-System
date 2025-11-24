class DashboardDataModel {
  final int totalFaculties;
  final int totalHalls;
  final int approvedRequests;
  final int pendingRequests;
  final int rejectedRequests;

  DashboardDataModel({
    required this.totalFaculties,
    required this.totalHalls,
    required this.approvedRequests,
    required this.pendingRequests,
    required this.rejectedRequests,
  });

  factory DashboardDataModel.fromJson(Map<String, dynamic> json) {
    return DashboardDataModel(
      totalFaculties: json['totalFaculties'] ?? 0,
      totalHalls: json['totalHalls'] ?? 0,
      approvedRequests: json['approvedRequests'] ?? 0,
      pendingRequests: json['pendingRequests'] ?? 0,
      rejectedRequests: json['rejectedRequests'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalFaculties': totalFaculties,
      'totalHalls': totalHalls,
      'approvedRequests': approvedRequests,
      'pendingRequests': pendingRequests,
      'rejectedRequests': rejectedRequests,
    };
  }
}
