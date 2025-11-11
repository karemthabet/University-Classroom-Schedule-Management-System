// // To parse this JSON data, do
// //
// //     final loginResponseModel = loginResponseModelFromJson(jsonString);

// import 'dart:convert';

// LoginResponseModel loginResponseModelFromJson(String str) => LoginResponseModel.fromJson(json.decode(str));

// String loginResponseModelToJson(LoginResponseModel data) => json.encode(data.toJson());

// class LoginResponseModel {
//     final String? token;
//     final String? role;
//     final Profile? profile;

//     LoginResponseModel({
//         this.token,
//         this.role,
//         this.profile,
//     });

//     factory LoginResponseModel.fromJson(Map<String, dynamic> json) => LoginResponseModel(
//         token: json['token'],
//         role: json['role'],
//         profile: json['profile'] == null ? null : Profile.fromJson(json['profile']),
//     );

//     Map<String, dynamic> toJson() => {
//         'token': token,
//         'role': role,
//         'profile': profile?.toJson(),
//     };
// }

// class Profile {
//     final String? userId;
//     final String? userName;
//     final String? facultyName;
//     final bool? isActive;

//     Profile({
//         this.userId,
//         this.userName,
//         this.facultyName,
//         this.isActive,
//     });

//     factory Profile.fromJson(Map<String, dynamic> json) => Profile(
//         userId: json['userId'],
//         userName: json['userName'],
//         facultyName: json['facultyName'],
//         isActive: json['isActive'],
//     );

//     Map<String, dynamic> toJson() => {
//         'userId': userId,
//         'userName': userName,
//         'facultyName': facultyName,
//         'isActive': isActive,
//     };
// }
