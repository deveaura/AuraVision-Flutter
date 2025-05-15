import 'dart:convert';
import 'dart:typed_data';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/tokens_model.dart';

class CreateViolationDatasource {
  Future<void> createViolation(
    int violationTypeId,
    List<String> studentIds,
    List<Uint8List> images, [
    String? notes,
  ]) async {
    await ApiService.post(
      url: ApiUrls.createViolation,
      authToken: getIt.get<TokensModel>().accessToken,
      data: {
        'violation_type_id': violationTypeId,
        'notes': notes,
        if (studentIds.isNotEmpty) 'students_info': studentIds,
        if (images.isNotEmpty)
          'images': List<String>.generate(
            images.length,
            (index) => 'data:image/jpeg;base64,${base64Encode(images[index])}',
          ),
      },
    );
  }
}
