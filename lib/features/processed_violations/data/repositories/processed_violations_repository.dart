import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/processed_violations_datasource.dart';
import '../models/processed_violations_model.dart';

class ProcessedViolationsRepository {
  final _datasource = ProcessedViolationsDatasource();

  TaskEither<Failure, ProcessedViolationsModel> getProcessedViolations({
    String? nextUrl,
    String? time,
    int? violationTypeId,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getProcessedViolations(
          nextUrl,
          time,
          violationTypeId,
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
