import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/create_violation_datasource.dart';

class CreateViolationRepository {
  final _datasource = CreateViolationDatasource();

  TaskEither<Failure, void> createViolation({
    required int violationTypeId,
    required String notes,
    required List<String> studentIds,
    required List<Uint8List> images,
  }) {
    return TaskEither.tryCatch(
      () async => await _datasource.createViolation(
        violationTypeId,
        notes,
        studentIds,
        images,
      ),
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }
}
