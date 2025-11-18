import 'college_hall.dart';

class CollegeHallsModel {
  int? id;
  String? name;
  String? buildingName;
  int? hallsCount;
  List<CollegeHall>? halls;

  CollegeHallsModel({
    this.id,
    this.name,
    this.buildingName,
    this.hallsCount,
    this.halls,
  });

  factory CollegeHallsModel.fromJson(Map<String, dynamic> json) {
    return CollegeHallsModel(
      id: json['id'] as int?,
      name: json['name'] as String?,
      buildingName: json['buildingName'] as String?,
      hallsCount: json['hallsCount'] as int?,
      halls: (json['halls'] as List<dynamic>?)
          ?.map((e) => CollegeHall.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'buildingName': buildingName,
    'hallsCount': hallsCount,
    'halls': halls?.map((e) => e.toJson()).toList(),
  };
}
