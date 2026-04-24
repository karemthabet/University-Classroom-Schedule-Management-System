
class LevelModel {
  final int id;
  final String name;
  final List<SubjectModel> subjects;
  final List<GroupModel> groups;

  LevelModel({
    required this.id,
    required this.name,
    this.subjects = const [],
    this.groups = const [],
  });

  factory LevelModel.fromJson(Map<String, dynamic> json) {
    return LevelModel(
      id: json['id'],
      name: json['name'],
      subjects: json['subjects'] != null
          ? (json['subjects'] as List)
              .map((e) => SubjectModel.fromJson(e))
              .toList()
          : [],
      groups: json['groups'] != null
          ? (json['groups'] as List)
              .map((e) => GroupModel.fromJson(e))
              .toList()
          : [],
    );
  }

  LevelModel copyWith({
    int? id,
    String? name,
    List<SubjectModel>? subjects,
    List<GroupModel>? groups,
  }) {
    return LevelModel(
      id: id ?? this.id,
      name: name ?? this.name,
      subjects: subjects ?? this.subjects,
      groups: groups ?? this.groups,
    );
  }
}

class SubjectModel {
  final int id;
  final String name;

  SubjectModel({required this.id, required this.name});

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: json['id'],
      name: json['name'],
    );
  }
}

class GroupModel {
  final int id;
  final String name;

  GroupModel({required this.id, required this.name});

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: json['id'],
      name: json['name'],
    );
  }
}

class DoctorModel {
  final int id;
  final String name;
  final String? department;

  DoctorModel({required this.id, required this.name, this.department});

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['id'],
      name: json['name'],
      department: json['department'],
    );
  }
}

class DepartmentModel {
  final int id;
  final String name;

  DepartmentModel({required this.id, required this.name});

  factory DepartmentModel.fromJson(Map<String, dynamic> json) {
    return DepartmentModel(
      id: json['id'],
      name: json['name'],
    );
  }
}
