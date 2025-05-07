import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/channels_credentials_model.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../models/cameras_by_campus_model.dart';

class CamerasDatasource {
  Future<CamerasByCampusModel> getCamerasByCampus([
    String? nextUrl,
    String? search,
    int? floor,
  ]) async {
    final campusId = getIt.get<ChannelsCredentialsModel>().campusAreaId;
    final result = await ApiService.get(
      url: nextUrl ?? '${ApiUrls.camerasByCampus}/$campusId',
      authToken: getIt.get<TokensModel>().accessToken,
      queryParameters: {
        if (floor != null) "floor": floor,
        if (search != null) "search": search,
      },
    );
    return CamerasByCampusModel.fromMap(result.data['data']);
  }
}
