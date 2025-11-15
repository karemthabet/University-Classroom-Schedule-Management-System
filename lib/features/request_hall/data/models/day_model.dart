// lib/features/request_hall/data/models/day_model.dart
class DayModel {
  final int id;
  final String name;

  DayModel({
    required this.id,
    required this.name,
  });

  factory DayModel.fromJson(Map<String, dynamic> json) {
    return DayModel(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}