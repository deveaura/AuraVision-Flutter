import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/channels_credentials_model.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../models/cameras_by_campus_model.dart';

class CamerasDatasource {
  Future<CamerasByCampusModel> getCamerasByCampus() async {
    final campusId = getIt.get<ChannelsCredentialsModel>().campusAreaId;
    final result = await ApiService.get(
      url: '${ApiUrls.camerasByCampus}/$campusId',
      authToken: getIt.get<TokensModel>().accessToken,
    );
    return CamerasByCampusModel.fromMap(result.data['data']);
  }
}
