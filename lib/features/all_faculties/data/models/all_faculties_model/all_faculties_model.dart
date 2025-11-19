import 'hall.dart';

class AllFacultiesModel {

  int? id;
  String? name;
  String? buildingName;
  int? hallsCount;
  int? primaryHallsCount;
  List<Hall>? halls;

  AllFacultiesModel({
    this.id,
    this.name,
    this.buildingName,
    this.hallsCount,
    this.halls,
    this.primaryHallsCount,
  });

  factory AllFacultiesModel.fromJson(Map<String, dynamic> json) {
    return AllFacultiesModel(
      id: json['id'] as int?,
      name: json['name'] as String?,
      buildingName: json['buildingName'] as String?,
      primaryHallsCount: json['primaryHallCount'] as int?,
      hallsCount: json['hallsCount'] as int?,
      halls: (json['halls'] as List<dynamic>?)
          ?.map((e) => Hall.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'buildingName': buildingName,
    'hallsCount': hallsCount,
    'primaryHallCount': primaryHallsCount,
    'halls': halls?.map((e) => e.toJson()).toList(),
  };
}
