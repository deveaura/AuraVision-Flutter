import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/tokens_model.dart';

class SettingsDatasource {
  Future<void> logout() async {
    await ApiService.post(
      url: ApiUrls.logout,
      authToken: getIt.get<TokensModel>().accessToken,
    );
  }
}
