class UpdateUserRequestModel {
  final String userName;
  final String password;
  final int facultyId;

  UpdateUserRequestModel({
    required this.userName,
    required this.password,
    required this.facultyId,
  });

  Map<String, dynamic> toJson() {
    return {
      'userName': userName,
      'password': password,
      'facultyId': facultyId,
    };
  }

  factory UpdateUserRequestModel.fromJson(Map<String, dynamic> json) {
    return UpdateUserRequestModel(
      userName: json['userName'] as String,
      password: json['password'] as String,
      facultyId: json['facultyId'] as int,
    );
  }
}