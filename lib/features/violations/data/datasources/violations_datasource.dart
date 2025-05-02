import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../models/detected_violations_model.dart';

class ViolationsDatasource {
  Future<DetectedViolationsModel> getDetectedViolations() async {
    final result = await ApiService.get(
      url: ApiUrls.detectedViolations,
      authToken: getIt.get<TokensModel>().accessToken,
    );
    return DetectedViolationsModel.fromMap(result.data);
  }
}
