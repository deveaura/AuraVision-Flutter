import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../models/processed_violations_model.dart';

class ProcessedViolationsDatasource {
  Future<ProcessedViolationsModel> getProcessedViolations([
    String? nextUrl,
    String? time,
    int? violationTypeId,
  ]) async {
    final response = await ApiService.get(
      url: nextUrl ?? ApiUrls.processedViolationsHistory,
      authToken: getIt.get<TokensModel>().accessToken,
      queryParameters: {
        if (time != null) 'time': time,
        if (violationTypeId != null) 'violation_type_id': violationTypeId,
      },
    );
    return ProcessedViolationsModel.fromMap(response.data['data']);
  }
}
