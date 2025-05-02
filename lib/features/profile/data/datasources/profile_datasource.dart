import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../models/profile_model.dart';

class ProfileDatasource {
  Future<ProfileModel> getUserProfile() async {
    final result = await ApiService.get(
      url: ApiUrls.userProfile,
      authToken: getIt.get<TokensModel>().accessToken,
    );
    return ProfileModel.fromMap(result.data['data']);
  }
}
