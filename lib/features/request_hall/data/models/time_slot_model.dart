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
  String get endTimeFormatted => _formatTime(endTime);

  String _formatTime(String time) {
    // تحويل من "08:00:00" إلى "8:00 AM" أو "01:20:00" إلى "1:20 PM"
    try {
      final parts = time.split(':');
      int hour = int.parse(parts[0]);
      final minute = parts[1];

      String period = 'AM';
      
      if (hour >= 12) {
        period = 'PM';
        if (hour > 12) hour -= 12;
      } else if (hour >= 1 && hour <= 7) {
        // Heuristic: University classes between 1:00 and 7:00 are PM
        period = 'PM';
      } else if (hour == 0) {
        hour = 12;
        period = 'AM';
      }

      return '$hour:$minute $period';
    } catch (e) {
      return time;
    }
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
