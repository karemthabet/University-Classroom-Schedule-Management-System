// lib/features/request_hall/data/models/time_slot_model.dart
class TimeSlotModel {
  final int id;
  final String startTime;
  final String endTime;

  TimeSlotModel({
    required this.id,
    required this.startTime,
    required this.endTime,
  });

  // ========== تنسيق الوقت للعرض ==========
  String get displayTime {
    final start = _formatTime(startTime);
    final end = _formatTime(endTime);
    return '$start - $end';
  }

  String get startTimeFormatted => _formatTime(startTime);

  String _formatTime(String time) {
    // تحويل من "08:00:00" إلى "8:00 AM"
    final parts = time.split(':');
    int hour = int.parse(parts[0]);
    final minute = parts[1];

    final period = hour >= 12 ? 'PM' : 'AM';
    if (hour > 12) hour -= 12;
    if (hour == 0) hour = 12;

    return '$hour:$minute $period';
  }

  factory TimeSlotModel.fromJson(Map<String, dynamic> json) {
    return TimeSlotModel(
      id: json['id'] as int,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'startTime': startTime, 'endTime': endTime};
  }
}
