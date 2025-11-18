// ignore_for_file: public_member_api_docs, sort_constructors_first
class CreateAccountRequestModel {
  String userName;
  String password;
  String facultyId;
  CreateAccountRequestModel({
    required this.userName,
    required this.password,
    required this.facultyId,
  });
  Map<String, dynamic> toJson() => {
    'userName': userName,
    'password': password,
    'facultyId': facultyId,
  };
}
