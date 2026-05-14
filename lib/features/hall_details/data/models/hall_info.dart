class HallInfo {
  final String hallNumber;
  final String capacity;
  final String? examCapacity;
  final String type;
  final String faculty;
  final List<String>? facultyNames;
  final String location;
  final int id;

  HallInfo({
    required this.hallNumber,
    required this.capacity,
    this.examCapacity,
    required this.type,
    required this.faculty,
    this.facultyNames,
    required this.location,
    required this.id,
  });
}
