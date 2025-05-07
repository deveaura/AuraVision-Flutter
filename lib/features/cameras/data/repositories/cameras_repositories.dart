import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/cameras_datasource.dart';
import '../models/cameras_by_campus_model.dart';

class CamerasRepository {
  final _datasource = CamerasDatasource();

  TaskEither<Failure, CamerasByCampusModel> getCamerasByCampus({
    String? nextUrl,
    String? search,
    int? floor,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getCamerasByCampus(nextUrl, search, floor);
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
