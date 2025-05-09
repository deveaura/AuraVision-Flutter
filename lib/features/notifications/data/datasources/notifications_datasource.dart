import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../models/notifications_model.dart';

class NotificationsDatasource {
  Future<NotificationsModel> getPersonalNotification([String? nextUrl]) async {
    final result = await ApiService.get(
      url: nextUrl ?? ApiUrls.personalNotifications,
      authToken: getIt.get<TokensModel>().accessToken,
    );
    return NotificationsModel.fromMap(result.data['data']);
  }

  Future<NotificationsModel> getCampusNotification([String? nextUrl]) async {
    final result = await ApiService.get(
      url: nextUrl ?? ApiUrls.campusNotifications,
      authToken: getIt.get<TokensModel>().accessToken,
    );
    return NotificationsModel.fromMap(result.data['data']);
  }

  Future<NotificationModel> markPersonalNotificationAsRead(int id) async {
    final result = await ApiService.patch(
      url: ApiUrls.markNotificationAsRead(id),
      authToken: getIt.get<TokensModel>().accessToken,
    );
    return NotificationModel.fromMap(result.data['data']);
  }
}
