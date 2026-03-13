// lib/features/requests/data/models/available_hall_model.dart
class AvailableHallModel {
  final int id;
  final String number;
  final int capacityOfStudy;
  final String hallTypeName;
  final String primaryFacultyName;
  final List<String> facultyNames;

  AvailableHallModel({
    required this.id,
    required this.number,
    required this.capacityOfStudy,
    required this.hallTypeName,
    required this.primaryFacultyName,
    required this.facultyNames,
  });

  // ========== عرض أسماء الكليات بشكل مرتب ==========
  String get displayFacultyNames {
    if (facultyNames.isEmpty) return 'No faculties';
    if (facultyNames.length == 1) return facultyNames[0];
    return facultyNames.join(', ');
  }

  // ========== معلومات القاعة الكاملة ==========
  String get displayInfo {
    return 'Hall $number - Capacity: $capacityOfStudy - Type: $hallTypeName';
  }

  factory AvailableHallModel.fromJson(Map<String, dynamic> json) {
    return AvailableHallModel(
      id: json['id'] as int,
      number: json['number'] as String,
      capacityOfStudy: json['capacityOfStudy'] as int,
      hallTypeName: json['hallTypeName'] as String,
      primaryFacultyName: json['primaryFacultyName'] as String? ?? '',
      facultyNames:
          (json['facultyNames'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'capacityOfStudy': capacityOfStudy,
      'hallTypeName': hallTypeName,
      'primaryFacultyName': primaryFacultyName,
      'facultyNames': facultyNames,
    };
  }
}
