import 'dart:convert';

class ProfileModel {
  final int id;
  final int roleId;
  final int campusAreaId;
  final String username;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Profile profile;

  ProfileModel({
    required this.id,
    required this.roleId,
    required this.campusAreaId,
    required this.username,
    required this.createdAt,
    required this.updatedAt,
    required this.profile,
  });

  ProfileModel copyWith({
    int? id,
    int? roleId,
    int? campusAreaId,
    String? username,
    DateTime? createdAt,
    DateTime? updatedAt,
    Profile? profile,
  }) => ProfileModel(
    id: id ?? this.id,
    roleId: roleId ?? this.roleId,
    campusAreaId: campusAreaId ?? this.campusAreaId,
    username: username ?? this.username,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    profile: profile ?? this.profile,
  );

  factory ProfileModel.fromJson(String str) =>
      ProfileModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ProfileModel.fromMap(Map<String, dynamic> json) => ProfileModel(
    id: json["id"],
    roleId: json["role_id"],
    campusAreaId: json["campus_area_id"],
    username: json["username"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    profile: Profile.fromMap(json["profile"]),
  );

  Map<String, dynamic> toMap() => {
    "id": id,
    "role_id": roleId,
    "campus_area_id": campusAreaId,
    "username": username,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "profile": profile.toMap(),
  };
}

class Profile {
  final int id;
  final int userId;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String address;
  final String jobTitle;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Image image;

  Profile({
    required this.id,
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
    int? id,
    int? userId,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? address,
    String? jobTitle,
    DateTime? createdAt,
    DateTime? updatedAt,
    Image? image,
  }) => Profile(
    id: id ?? this.id,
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
    id: json["id"],
    userId: json["user_id"],
    firstName: json["first_name"],
    lastName: json["last_name"],
    phoneNumber: json["phone_number"],
    address: json["address"],
    jobTitle: json["job_title"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    image: Image.fromMap(json["image"]),
  );

  Map<String, dynamic> toMap() => {
    "id": id,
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

class Image {
  final String url;

  Image({required this.url});

  Image copyWith({String? url}) => Image(url: url ?? this.url);

  factory Image.fromJson(String str) => Image.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory Image.fromMap(Map<String, dynamic> json) => Image(url: json["url"]);

  Map<String, dynamic> toMap() => {"url": url};
}
