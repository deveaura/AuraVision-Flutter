import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utilities/failure.dart';
import '../datasources/notifications_datasource.dart';
import '../models/notifications_model.dart';

class NotificationsRepository {
  final _datasource = NotificationsDatasource();

  TaskEither<Failure, NotificationsModel> getPersonalNotification({
    String? nextUrl,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getPersonalNotification(nextUrl);
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, NotificationsModel> getCampusNotification({
    String? nextUrl,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.getCampusNotification(nextUrl);
      },
      (error, stackTrace) {
        if (error is! DioException) {
          debugPrint("Error: $error \n StackTrace: $stackTrace");
        }
        return Failure.handleError(error);
      },
    );
  }

  TaskEither<Failure, NotificationModel> markNotificationAsRead({
    required int id,
  }) {
    return TaskEither.tryCatch(
      () async {
        return await _datasource.markPersonalNotificationAsRead(id);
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
