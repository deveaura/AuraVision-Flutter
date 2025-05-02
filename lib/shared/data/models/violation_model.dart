import 'dart:convert';

import '../../../core/constants/app_assets.dart';
import 'camera_model.dart';
import 'image_model.dart';
import '../../../features/violations/data/models/violation_type_model.dart';

enum ViolationTypes {
  fighting(id: 1, asset: ScalableAsset.fighting),
  knife(id: 2, asset: ScalableAsset.knife),
  weapon(id: 3, asset: ScalableAsset.weapon),
  smoking(id: 4, asset: ScalableAsset.smoking),
  vaping(id: 5, asset: ScalableAsset.vaping),
  alcohol(id: 6, asset: ScalableAsset.alcohol),
  theft(id: 7, asset: ScalableAsset.theft),
  sexualBehavior(id: 8, asset: ScalableAsset.sexualBehavior),
  idViolation(id: 9, asset: ScalableAsset.idCard),
  inappropriateClothing(id: 10, asset: ScalableAsset.clothes),
  foodAndDrinks(id: 11, asset: ScalableAsset.foodAndDrinks),
  ignoringSecurityInstructions(id: 12, asset: ScalableAsset.securityGuard),
  securityReluctance(id: 13, asset: ScalableAsset.confused),
  unauthorizedAccess(id: 14, asset: ScalableAsset.banned),
  cheating(id: 15, asset: ScalableAsset.exam),
  other(id: 16, asset: ScalableAsset.other);

  const ViolationTypes({required this.id, required this.asset});

  final int id;
  final String asset;
}

class ViolationModel {
  final int id;
  final int? userId;
  final int campusAreaId;
  final int cameraId;
  final int violationTypeId;
  final String status;
  final String? notes;
  final List<String> studentsInfo;
  final String videoUrl;
  final String detectedBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final CameraModel camera;
  final ViolationTypeModel violationType;
  final List<ImageModel> images;

  ViolationModel({
    required this.id,
    required this.userId,
    required this.campusAreaId,
    required this.cameraId,
    required this.violationTypeId,
    required this.status,
    required this.notes,
    required this.studentsInfo,
    required this.videoUrl,
    required this.detectedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.camera,
    required this.violationType,
    required this.images,
  });

  ViolationModel copyWith({
    int? id,
    int? userId,
    int? campusAreaId,
    int? cameraId,
    int? violationTypeId,
    String? status,
    String? notes,
    List<String>? studentsInfo,
    String? videoUrl,
    String? detectedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    CameraModel? camera,
    ViolationTypeModel? violationType,
    List<ImageModel>? images,
  }) => ViolationModel(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    campusAreaId: campusAreaId ?? this.campusAreaId,
    cameraId: cameraId ?? this.cameraId,
    violationTypeId: violationTypeId ?? this.violationTypeId,
    status: status ?? this.status,
    notes: notes ?? this.notes,
    studentsInfo: studentsInfo ?? this.studentsInfo,
    videoUrl: videoUrl ?? this.videoUrl,
    detectedBy: detectedBy ?? this.detectedBy,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    camera: camera ?? this.camera,
    violationType: violationType ?? this.violationType,
    images: images ?? this.images,
  );

  factory ViolationModel.fromJson(String str) =>
      ViolationModel.fromMap(json.decode(str)['violation']);

  String toJson() => json.encode(toMap());

  factory ViolationModel.fromMap(Map<String, dynamic> json) => ViolationModel(
    id: json["id"],
    userId: json["user_id"],
    campusAreaId: json["campus_area_id"],
    cameraId: json["camera_id"],
    violationTypeId: json["violation_type_id"],
    status: json["status"],
    notes: json["notes"],
    studentsInfo:
        (json["students_info"] == null)
            ? []
            : List<String>.from(json["students_info"].map((x) => x)),
    videoUrl: json["video_url"],
    detectedBy: json["detected_by"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
    camera: CameraModel.fromMap(json["camera"]),
    violationType: ViolationTypeModel.fromMap(json["violation_type"]),
    images:
        (json["images"] == null)
            ? []
            : List<ImageModel>.from(
              json["images"].map((x) => ImageModel.fromMap(x)),
            ),
  );

  Map<String, dynamic> toMap() => {
    "id": id,
    "user_id": userId,
    "campus_area_id": campusAreaId,
    "camera_id": cameraId,
    "violation_type_id": violationTypeId,
    "status": status,
    "notes": notes,
    "students_info": List<dynamic>.from(studentsInfo.map((x) => x)),
    "video_url": videoUrl,
    "detected_by": detectedBy,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
    "camera": camera.toMap(),
    "violation_type": violationType.toMap(),
    "images": List<dynamic>.from(images.map((x) => x)),
  };
}
