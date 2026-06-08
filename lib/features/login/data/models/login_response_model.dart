// To parse this JSON data, do
//
//     final loginResponseModel = loginResponseModelFromJson(jsonString);

import 'dart:convert';

LoginResponseModel loginResponseModelFromJson(String str) =>
    LoginResponseModel.fromJson(json.decode(str));

String loginResponseModelToJson(LoginResponseModel data) =>
    json.encode(data.toJson());

class LoginResponseModel {
  final String? token;
  final String? role;
  final Profile? profile;

  LoginResponseModel({this.token, this.role, this.profile});

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      LoginResponseModel(
        token: json['token'],
        role: json['role'],
        profile: json['profile'] == null
            ? null
            : Profile.fromJson(json['profile']),
      );

  Map<String, dynamic> toJson() => {
    'token': token,
    'role': role,
    'profile': profile?.toJson(),
  };
}

class Profile {
  final String? userId;
  final String? userName;
  final String? facultyName;
  final bool? isActive;
  final int? facultyId;
  final String? imageUrl;

  Profile({
    this.userId,
    this.userName,
    this.facultyName,
    this.isActive,
    this.facultyId,
    this.imageUrl,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
    userId: json['userId'],
    userName: json['userName'],
    facultyName: json['facultyName'],
    isActive: json['isActive'],
    facultyId: json['facultyId'],
    imageUrl: json['imageUrl'],
  );

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'userName': userName,
    'facultyName': facultyName,
    'isActive': isActive,
    'facultyId': facultyId,
    'imageUrl': imageUrl,
  };
}
