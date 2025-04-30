import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/violations_datasource.dart';
import '../models/detected_violations_model.dart';

class ViolationsRepository {
  final _datasource = ViolationsDatasource();

  TaskEither<Failure, DetectedViolationsModel> getDetectedViolations() {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getDetectedViolations();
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
