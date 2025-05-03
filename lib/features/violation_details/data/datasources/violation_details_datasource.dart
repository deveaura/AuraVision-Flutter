import 'dart:convert';
import 'dart:typed_data';

import '../../../../core/constants/api_urls.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/utilities/globals.dart';
import '../../../../shared/data/models/tokens_model.dart';
import '../../../../shared/data/models/violation_model.dart';

class ViolationDetailsDatasource {
  Future<void> updateViolationStatus(
    bool isConfirmed,
    ViolationModel violation,
    String? notes,
    List<Uint8List> images,
  ) async {
    await ApiService.patch(
      url: '${ApiUrls.detectedViolations}/${violation.id}',
      authToken: getIt.get<TokensModel>().accessToken,
      data: {
        'status': (isConfirmed) ? 'confirmed' : 'disclaimed',
        if (notes != null) 'notes': notes,
        'students_info': violation.studentsInfo,
        if (images.isNotEmpty)
          'images': List<String>.generate(
            images.length,
            (index) => 'data:image/jpeg;base64,${base64Encode(images[index])}',
          ),
      },
    );
  }
}
