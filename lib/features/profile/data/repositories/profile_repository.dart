import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/profile_datasource.dart';
import '../models/profile_model.dart';

class ProfileRepository {
  final _datasource = ProfileDatasource();

  TaskEither<Failure, ProfileModel> getUserProfile() {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getUserProfile();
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
