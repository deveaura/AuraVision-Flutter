import 'dart:convert';

import '../../../../shared/data/models/campus_area_model.dart';
import '../../../../shared/data/models/image_model.dart';

class ProfileModel {
  final int roleId;
  final String username;
  final Profile profile;
  final CampusAreaModel campusArea;

  ProfileModel({
    required this.roleId,
    required this.username,
    required this.profile,
    required this.campusArea,
  });

  ProfileModel copyWith({
    int? roleId,
    String? username,
    Profile? profile,
    CampusAreaModel? campusArea,
  }) => ProfileModel(
    roleId: roleId ?? this.roleId,
    username: username ?? this.username,
    profile: profile ?? this.profile,
    campusArea: campusArea ?? this.campusArea,
  );

  factory ProfileModel.fromJson(String str) =>
      ProfileModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ProfileModel.fromMap(Map<String, dynamic> json) => ProfileModel(
    roleId: json["role_id"],
    username: json["username"],
    profile: Profile.fromMap(json["profile"]),
    campusArea: CampusAreaModel.fromMap(json["campus_area"]),
  );

  Map<String, dynamic> toMap() => {
    "role_id": roleId,
    "username": username,
    "profile": profile.toMap(),
    "campus_area": campusArea.toMap(),
  };
}

class Profile {
  final int userId;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String address;
  final String jobTitle;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ImageModel image;

  Profile({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.address,
    required this.jobTitle,
    required this.createdAt,
    required this.updatedAt,
    required this.image,
  });

  Profile copyWith({
    int? userId,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? address,
    String? jobTitle,
    DateTime? createdAt,
    DateTime? updatedAt,
    ImageModel? image,
  }) => Profile(
    userId: userId ?? this.userId,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    address: address ?? this.address,
    jobTitle: jobTitle ?? this.jobTitle,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    image: image ?? this.image,
  );

  factory Profile.fromJson(String str) => Profile.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Profile.fromMap(Map<String, dynamic> json) => Profile(
    userId: json["user_id"],
    firstName: json["first_name"],
    lastName: json["last_name"],
    phoneNumber: json["phone_number"],
    address: json["address"],
    jobTitle: json["job_title"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    image: ImageModel.fromMap(json["image"]),
  );

  Map<String, dynamic> toMap() => {
    "user_id": userId,
    "first_name": firstName,
    "last_name": lastName,
    "phone_number": phoneNumber,
    "address": address,
    "job_title": jobTitle,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "image": image.toMap(),
  };
}
