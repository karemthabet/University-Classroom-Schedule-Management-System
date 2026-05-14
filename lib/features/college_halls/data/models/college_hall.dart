class CollegeHall {
  final int id;
  final String number;
  final int capacityOfStudy;
  final int? capacityOfExam;
  final String hallTypeName;
  final String primaryFacultyName;
  final List<String> facultyNames;

  CollegeHall({
    required this.id,
    required this.number,
    required this.capacityOfStudy,
    this.capacityOfExam,
    required this.hallTypeName,
    required this.primaryFacultyName,
    required this.facultyNames,
  });

  factory CollegeHall.fromJson(Map<String, dynamic> json) {
    return CollegeHall(
      id: json['id'] as int,
      number: json['number'] as String,
      capacityOfStudy: json['capacityOfStudy'] as int,
      capacityOfExam: json['capacityOfExam'] as int?,
      hallTypeName: json['hallTypeName'] as String,
      primaryFacultyName: json['primaryFacultyName'] as String,
      facultyNames: (json['facultyNames'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'capacityOfStudy': capacityOfStudy,
      'capacityOfExam': capacityOfExam,
      'hallTypeName': hallTypeName,
      'primaryFacultyName': primaryFacultyName,
      'facultyNames': facultyNames,
    };
  }
}
