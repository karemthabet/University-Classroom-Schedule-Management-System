class Hall {
  int? id;
  String? number;
  int? capacityOfStudy;
  String? hallTypeName;
  String? primaryFacultyName;
  List<String>? facultyNames;

  Hall({
    this.id,
    this.number,
    this.capacityOfStudy,
    this.hallTypeName,
    this.primaryFacultyName,
    this.facultyNames,
  });

  factory Hall.fromJson(Map<String, dynamic> json) => Hall(
    id: json['id'] as int?,
    number: json['number'] as String?,
    capacityOfStudy: json['capacityOfStudy'] as int?,
    hallTypeName: json['hallTypeName'] as String?,
    primaryFacultyName: json['primaryFacultyName'] as String?,
    facultyNames: json['facultyNames'] as List<String>?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'number': number,
    'capacityOfStudy': capacityOfStudy,
    'hallTypeName': hallTypeName,
    'primaryFacultyName': primaryFacultyName,
    'facultyNames': facultyNames,
  };
}
