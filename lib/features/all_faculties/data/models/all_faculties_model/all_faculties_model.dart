import 'hall.dart';

class AllFacultiesModel {
  int? id;
  String? name;
  String? buildingName;
  int? hallsCount;
  List<Hall>? halls;

  AllFacultiesModel({
    this.id,
    this.name,
    this.buildingName,
    this.hallsCount,
    this.halls,
  });

  factory AllFacultiesModel.fromJson(Map<String, dynamic> json) {
    return AllFacultiesModel(
      id: json['id'] as int?,
      name: json['name'] as String?,
      buildingName: json['buildingName'] as String?,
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
    'halls': halls?.map((e) => e.toJson()).toList(),
  };
}
