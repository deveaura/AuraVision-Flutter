import 'dart:convert';

import '../../../../shared/data/models/violation_model.dart';

class ProcessedViolationsModel {
  final List<ViolationModel> violations;
  final String? nextPageUrl;

  ProcessedViolationsModel({
    required this.violations,
    required this.nextPageUrl,
  });

  ProcessedViolationsModel copyWith({
    int? currentPage,
    List<ViolationModel>? violations,
    String? nextPageUrl,
    int? perPage,
    dynamic prevPageUrl,
    int? total,
  }) => ProcessedViolationsModel(
    violations: violations ?? this.violations,
    nextPageUrl: nextPageUrl ?? this.nextPageUrl,
  );

  factory ProcessedViolationsModel.fromJson(String str) =>
      ProcessedViolationsModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory ProcessedViolationsModel.fromMap(Map<String, dynamic> json) =>
      ProcessedViolationsModel(
        violations: List<ViolationModel>.from(
          json["data"].map((x) => ViolationModel.fromMap(x)),
        ),
        nextPageUrl: json["next_page_url"],
      );

  Map<String, dynamic> toMap() => {
    "violations": List<dynamic>.from(violations.map((x) => x.toMap())),
    "next_page_url": nextPageUrl,
  };
}
