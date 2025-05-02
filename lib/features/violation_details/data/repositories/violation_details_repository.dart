import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../../../../shared/data/models/violation_model.dart';
import '../datasources/violation_details_datasource.dart';

class ViolationDetailsRepository {
  final _datasource = ViolationDetailsDatasource();

  TaskEither<Failure, void> updateViolationStatus({
    required bool isConfirmed,
    required ViolationModel violation,
    required String? notes,
    required List<Uint8List> images,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.updateViolationStatus(
          isConfirmed,
          violation,
          notes,
          images,
        );
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }
}
