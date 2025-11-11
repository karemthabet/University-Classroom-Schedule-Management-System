// ignore_for_file: public_member_api_docs, sort_constructors_first
class LoginRequestModel {
  String userName;
  String password;
  LoginRequestModel({
    required this.userName,
    required this.password,
  });
  Map<String, dynamic> toJson() => {'userName': userName, 'password': password};
}
