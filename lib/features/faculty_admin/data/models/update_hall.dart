class UpdateHallModel {
  final String? number;
  final int? capacityOfStudy;
  final int? hallTypeId;
  final int? primaryFacultyId;
  final List<int>? facultyIds;

  UpdateHallModel({
    this.number,
    this.capacityOfStudy,
    this.hallTypeId,
    this.primaryFacultyId,
    this.facultyIds,
  });

  /// ✅ التحقق من وجود تغييرات
  bool get hasChanges {
    return number != null ||
        capacityOfStudy != null ||
        hallTypeId != null ||
        primaryFacultyId != null ||
        (facultyIds != null && facultyIds!.isNotEmpty);
  }

  /// ✅ تحويل للـ JSON - بس اللي مش null
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (number != null) data['number'] = number;
    if (capacityOfStudy != null) data['capacityOfStudy'] = capacityOfStudy;
    if (hallTypeId != null) data['hallTypeId'] = hallTypeId;
    if (primaryFacultyId != null) data['primaryFacultyId'] = primaryFacultyId;
    if (facultyIds != null && facultyIds!.isNotEmpty) {
      data['facultyIds'] = facultyIds;
    }

    return data;
  }

  factory UpdateHallModel.fromJson(Map<String, dynamic> json) {
    return UpdateHallModel(
      number: json['number'] as String?,
      capacityOfStudy: json['capacityOfStudy'] as int?,
      hallTypeId: json['hallTypeId'] as int?,
      primaryFacultyId: json['primaryFacultyId'] as int?,
      facultyIds: json['facultyIds'] != null
          ? List<int>.from(json['facultyIds'] as List)
          : null,
    );
  }

  /// ✅ Helper method للطباعة (للـ debugging)
  @override
  String toString() {
    return 'UpdateHallModel(number: $number, capacityOfStudy: $capacityOfStudy, '
        'hallTypeId: $hallTypeId, primaryFacultyId: $primaryFacultyId, '
        'facultyIds: $facultyIds)';
  }

  /// ✅ Copy method (optional - لو محتاجه مستقبلاً)
  UpdateHallModel copyWith({
    String? number,
    int? capacityOfStudy,
    int? hallTypeId,
    int? primaryFacultyId,
    List<int>? facultyIds,
  }) {
    return UpdateHallModel(
      number: number ?? this.number,
      capacityOfStudy: capacityOfStudy ?? this.capacityOfStudy,
      hallTypeId: hallTypeId ?? this.hallTypeId,
      primaryFacultyId: primaryFacultyId ?? this.primaryFacultyId,
      facultyIds: facultyIds ?? this.facultyIds,
    );
  }
}
