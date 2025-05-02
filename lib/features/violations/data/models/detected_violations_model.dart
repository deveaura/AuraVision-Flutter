import 'dart:convert';

import '../../../../shared/data/models/violation_model.dart';

class DetectedViolationsModel {
  final bool success;
  final String message;
  final List<ViolationModel> violations;

  DetectedViolationsModel({
    required this.success,
    required this.message,
    required this.violations,
  });

  DetectedViolationsModel copyWith({
    bool? success,
    String? message,
    List<ViolationModel>? violations,
  }) => DetectedViolationsModel(
    success: success ?? this.success,
    message: message ?? this.message,
    violations: violations ?? this.violations,
  );

  factory DetectedViolationsModel.fromJson(String str) =>
      DetectedViolationsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory DetectedViolationsModel.fromMap(Map<String, dynamic> json) =>
      DetectedViolationsModel(
        success: json["success"],
        message: json["message"],
        violations: List<ViolationModel>.from(
          json["data"].map((x) => ViolationModel.fromMap(x)),
        ),
      );

  Map<String, dynamic> toMap() => {
    "success": success,
    "message": message,
    "violations": List<dynamic>.from(violations.map((x) => x.toMap())),
  };
}
