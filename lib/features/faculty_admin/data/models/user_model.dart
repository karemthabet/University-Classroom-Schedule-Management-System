class UserModel {
  final String userId;
  final String userName;
  final String facultyName;
  final bool isActive;

  UserModel({
    required this.userId,
    required this.userName,
    required this.facultyName,
    required this.isActive,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] as String? ?? '',
      userName: json['userName'] as String? ?? '',
      facultyName: json['facultyName'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'facultyName': facultyName,
      'isActive': isActive,
    };
  }

  UserModel copyWith({
    String? userId,
    String? userName,
    String? facultyName,
    bool? isActive,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      facultyName: facultyName ?? this.facultyName,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.userId == userId;
  }

  @override
  int get hashCode => userId.hashCode;
}
