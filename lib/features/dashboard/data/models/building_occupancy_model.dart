class BuildingOccupancyModel {
  final String buildingName;
  final int totalHalls;
  final int occupiedHalls;
  final double occupancyRate;

  BuildingOccupancyModel({
    required this.buildingName,
    required this.totalHalls,
    required this.occupiedHalls,
    required this.occupancyRate,
  });

  factory BuildingOccupancyModel.fromJson(Map<String, dynamic> json) {
    return BuildingOccupancyModel(
      buildingName: json['buildingName'] ?? '',
      totalHalls: json['totalHalls'] ?? 0,
      occupiedHalls: json['occupiedHalls'] ?? 0,
      occupancyRate: (json['occupancyRate'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'buildingName': buildingName,
      'totalHalls': totalHalls,
      'occupiedHalls': occupiedHalls,
      'occupancyRate': occupancyRate,
    };
  }

  // Get occupancy percentage (0-100)
  // API already returns percentage, no need to multiply
  double get occupancyPercentage => occupancyRate;
}
