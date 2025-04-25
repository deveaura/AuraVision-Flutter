import 'dart:convert';

class UserModel {
  final int userId;
  final String role;
  final int campusAreaId;
  final String platform;

  UserModel({
    required this.userId,
    required this.role,
    required this.campusAreaId,
    required this.platform,
  });

  UserModel copyWith({
    int? userId,
    String? role,
    int? campusAreaId,
    String? platform,
  }) => UserModel(
    userId: userId ?? this.userId,
    role: role ?? this.role,
    campusAreaId: campusAreaId ?? this.campusAreaId,
    platform: platform ?? this.platform,
  );

  factory UserModel.fromJson(String str) => UserModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory UserModel.fromMap(Map<String, dynamic> json) => UserModel(
    userId: json["user_id"],
    role: json["role"],
    campusAreaId: json["campus_area_id"],
    platform: json["platform"],
  );

  Map<String, dynamic> toMap() => {
    "user_id": userId,
    "role": role,
    "campus_area_id": campusAreaId,
    "platform": platform,
  };
}
