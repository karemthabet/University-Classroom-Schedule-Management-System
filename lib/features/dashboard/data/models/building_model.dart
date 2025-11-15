import 'package:flutter/material.dart';
import 'package:whatsapp/features/dashboard/data/models/hall_model.dart';

class BuildingModel {
  final String name;
  final Color color;
  final String occupancy;
  final List<String> timeRanges;
  final List<HallModel> halls;

  BuildingModel({
    required this.name,
    required this.color,
    required this.occupancy,
    required this.timeRanges,
    required this.halls,
  });
}
