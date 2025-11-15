// lib/features/request_hall/data/models/hall_type_model.dart
class HallTypeModel {
  final int typeId;
  final String typeName;

  HallTypeModel({
    required this.typeId,
    required this.typeName,
  });

  factory HallTypeModel.fromJson(Map<String, dynamic> json) {
    return HallTypeModel(
      typeId: json['typeId'] as int,
      typeName: json['typeName'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'typeId': typeId,
      'typeName': typeName,
    };
  }
}