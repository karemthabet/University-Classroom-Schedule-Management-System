class HallTimeOccupancyModel {
  final String hallNumber;
  final int timeSlotId;
  final String startTime;
  final String endTime;
  final double occupancyPercent;

  HallTimeOccupancyModel({
    required this.hallNumber,
    required this.timeSlotId,
    required this.startTime,
    required this.endTime,
    required this.occupancyPercent,
  });

  factory HallTimeOccupancyModel.fromJson(Map<String, dynamic> json) {
    return HallTimeOccupancyModel(
      hallNumber: json['hallNumber'] ?? '',
      timeSlotId: json['timeSlotId'] ?? 0,
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      occupancyPercent: (json['occupancyPercent'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hallNumber': hallNumber,
      'timeSlotId': timeSlotId,
      'startTime': startTime,
      'endTime': endTime,
      'occupancyPercent': occupancyPercent,
    };
  }

  // Format time range for display
  String get timeRange {
    final start = _formatTime(startTime);
    final end = _formatTime(endTime);
    return '$start - $end';
  }

  String _formatTime(String time) {
    try {
      final parts = time.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = parts[1];
        return '$hour:$minute';
      }
      return time;
    } catch (e) {
      return time;
    }
  }
}
