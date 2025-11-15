// lib/features/requests/data/models/request_model.dart
class RequestModel {
  final int id;
  final String createdAt;
  final String purpose;
  final int status; // 0 = Pending, 1 = Assigned, 2 = Cancelled
  final String userName;
  final String hallTypeName;
  final String dayName;
  final String startTime;
  final String endTime;
  final int capacity;
  final String facultyName;
  final String? assignedHallNumber; // لو في assigned hall

  RequestModel({
    required this.id,
    required this.createdAt,
    required this.purpose,
    required this.status,
    required this.userName,
    required this.hallTypeName,
    required this.dayName,
    required this.startTime,
    required this.endTime,
    required this.capacity,
    required this.facultyName,
    this.assignedHallNumber,
  });

  // ========== Getters المفيدة ==========
  bool get isPending => status == 0;
  bool get isAssigned => status == 1;
  bool get isCancelled => status == 2;
  bool get isRejected => status == 2; // Alias for isCancelled for backward compatibility

  String get statusText {
    switch (status) {
      case 0:
        return 'Pending';
      case 1:
        return 'Assigned';
      case 2:
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }

  String get formattedTime {
    final start = _formatTime(startTime);
    final end = _formatTime(endTime);
    return '$start - $end';
  }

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

  String get formattedDate {
    try {
      final dateTime = DateTime.parse(createdAt);
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[dateTime.month - 1]} ${dateTime.day}, ${dateTime.year}';
    } catch (e) {
      return createdAt;
    }
  }

  factory RequestModel.fromJson(Map<String, dynamic> json) {
    return RequestModel(
      id: json['id'] as int,
      createdAt: json['createdAt'] as String,
      purpose: json['purpose'] as String,
      status: json['status'] as int,
      userName: json['userName'] as String,
      hallTypeName: json['hallTypeName'] as String,
      dayName: json['dayName'] as String,
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
      capacity: json['capacity'] as int,
      facultyName: json['facultyName'] as String,
      assignedHallNumber: json['assignedHallNumber'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt,
      'purpose': purpose,
      'status': status,
      'userName': userName,
      'hallTypeName': hallTypeName,
      'dayName': dayName,
      'startTime': startTime,
      'endTime': endTime,
      'capacity': capacity,
      'facultyName': facultyName,
      'assignedHallNumber': assignedHallNumber,
    };
  }
}