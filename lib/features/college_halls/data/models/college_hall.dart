class CollegeHall {
  int? id;
  String? number;
  int? capacityOfStudy;
  String? hallTypeName;
  String? primaryFacultyName;
  List<String>? facultyNames;
  bool? isOccupied;
  String? status;

  CollegeHall({
    this.id,
    this.number,
    this.capacityOfStudy,
    this.hallTypeName,
    this.primaryFacultyName,
    this.facultyNames,
    this.isOccupied,
    this.status,
  });

  factory CollegeHall.fromJson(Map<String, dynamic> json) {
    // Handle facultyNames as it might be a list of maps or strings
    List<String>? facultyNamesList;
    if (json['facultyNames'] != null) {
      if (json['facultyNames'] is List) {
        facultyNamesList = (json['facultyNames'] as List).map((item) {
          if (item is String) {
            return item;
          } else if (item is Map && item.containsKey('name')) {
            return item['name'].toString();
          } else {
            return item.toString();
          }
        }).toList();
      }
    }

    return CollegeHall(
      id: json['id'] as int?,
      number: json['number'] as String?,
      capacityOfStudy: json['capacityOfStudy'] as int?,
      hallTypeName: json['hallTypeName'] as String?,
      primaryFacultyName: json['primaryFacultyName'] as String?,
      facultyNames: facultyNamesList,
      isOccupied: json['isOccupied'] as bool?,
      status: json['status'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'number': number,
    'capacityOfStudy': capacityOfStudy,
    'hallTypeName': hallTypeName,
    'primaryFacultyName': primaryFacultyName,
    'facultyNames': facultyNames,
    'isOccupied': isOccupied,
    'status': status,
  };
}
