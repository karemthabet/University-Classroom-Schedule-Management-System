import 'package:whatsapp/features/college_halls/data/models/college_hall.dart';

class AllHallsModel {
  final List<CollegeHall>? halls;
  final int? totalCount;

  AllHallsModel({this.halls, this.totalCount});

  factory AllHallsModel.fromJson(Map<String, dynamic> json) {
    return AllHallsModel(
      halls: json['halls'] != null
          ? (json['halls'] as List)
                .map((hallJson) => CollegeHall.fromJson(hallJson))
                .toList()
          : null,
      totalCount: json['totalCount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'halls': halls?.map((hall) => hall.toJson()).toList(),
      'totalCount': totalCount,
    };
  }
}
