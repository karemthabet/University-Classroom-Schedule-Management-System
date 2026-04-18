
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
}

class GroupModel {
  final int id;
  final String name;

  GroupModel({required this.id, required this.name});
}

class DoctorModel {
  final int id;
  final String name;
  final String? department;

  DoctorModel({required this.id, required this.name, this.department});
}

class DepartmentModel {
  final int id;
  final String name;

  DepartmentModel({required this.id, required this.name});
}
